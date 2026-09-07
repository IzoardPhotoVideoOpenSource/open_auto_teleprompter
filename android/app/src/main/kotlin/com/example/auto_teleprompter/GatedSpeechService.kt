package com.example.auto_teleprompter

import android.media.AudioFormat
import android.media.AudioRecord
import android.media.MediaRecorder
import android.os.Process
import android.util.Log
import org.vosk.Recognizer
import kotlin.math.sqrt

/**
 * A minimal stand-in for org.vosk.android.SpeechService that adds a simple
 * adaptive noise gate: audio frames are only fed to the Vosk recognizer
 * when their energy is meaningfully above the recently-observed ambient
 * noise floor.
 *
 * Vosk's small acoustic models have no built-in silence/noise rejection --
 * fed continuous audio, they will happily "recognize" short words out of
 * room tone or mic hiss. `SpeechService` feeds it audio unconditionally,
 * which is what caused the teleprompter to keep advancing with nobody
 * speaking. Gating at the source -- never calling `acceptWaveForm` on
 * noise-only frames -- fixes that at the root instead of trying to filter
 * hallucinated text after the fact.
 *
 * Tuning knobs are in the companion object below. They're a reasonable
 * starting point, not something verified against real hardware or room
 * conditions -- if it's still creeping forward in silence, raise
 * MIN_ABSOLUTE_RMS or SPEECH_RMS_MULTIPLIER; if it's missing quiet speech,
 * lower them.
 *
 * This class owns the full lifecycle of both the AudioRecord it creates
 * AND the Recognizer passed into it -- both are only ever touched from the
 * single background capture thread it spawns, and both are torn down on
 * that same thread right after the capture loop exits. That matters:
 * stop() below is deliberately non-blocking (no Thread.join()) precisely
 * so callers on the UI thread never wait on this thread's teardown, and
 * the corollary is that nothing outside this class should call methods on
 * the Recognizer it was constructed with once startListening() has been
 * called -- it's not safe to touch from another thread concurrently.
 */
class GatedSpeechService(
    private val recognizer: Recognizer,
    private val sampleRate: Int
) {

    interface Listener {
        fun onPartial(hypothesis: String)
        fun onResult(hypothesis: String)
        fun onFinalResult(hypothesis: String)
        fun onError(e: Exception)
    }

    @Volatile private var running = false
    private var audioRecord: AudioRecord? = null
    private var thread: Thread? = null

    companion object {
        private const val TAG = "GatedSpeechSvc"
        private const val CHUNK_SAMPLES = 2048 // ~128ms at 16kHz

        // Starting noise-floor guess (16-bit PCM RMS units) before the
        // adaptive tracker has seen any real audio.
        private const val INITIAL_NOISE_FLOOR = 40.0

        // Only frames quieter than floor * this can pull the tracked floor.
        private const val FLOOR_TRACK_CEILING = 1.5

        // Exponential-smoothing weight for the noise-floor tracker --
        // higher = slower to adapt.
        private const val FLOOR_SMOOTHING = 0.98

        // A frame counts as speech once its RMS clears the tracked noise
        // floor by this multiple...
        private const val SPEECH_RMS_MULTIPLIER = 2.0

        // ...or this absolute RMS, whichever is higher. This hard floor
        // stops a noisy room's relative threshold from creeping so high
        // that normal speech never triggers it, and stops a silent room's
        // room-tone from triggering on its own. Raise it if this is still
        // triggering on silence for you; lower it if quiet speech is being
        // missed.
        private const val MIN_ABSOLUTE_RMS = 80.0

        // Extra chunks (~128ms each) to keep feeding audio after a frame
        // drops below threshold, so trailing consonants and short
        // in-sentence pauses aren't clipped out of a word.
        private const val HANGOVER_CHUNKS = 8

        // Don't push a partial-result update to the page more often than
        // this, even if the text is changing every chunk.
        private const val MIN_PARTIAL_INTERVAL_MS = 120L

        // If the microphone read() call fails this many times in a row
        // (each with a backoff sleep in between), give up and report an
        // error instead of retrying forever.
        private const val MAX_CONSECUTIVE_BAD_READS = 50

        // Log every N-th chunk to avoid flooding logcat.
        private const val LOG_INTERVAL = 50
    }

    fun startListening(listener: Listener) {
        val minBuf = AudioRecord.getMinBufferSize(
            sampleRate, AudioFormat.CHANNEL_IN_MONO, AudioFormat.ENCODING_PCM_16BIT
        )
        if (minBuf == AudioRecord.ERROR_BAD_VALUE || minBuf == AudioRecord.ERROR) {
            listener.onError(IllegalStateException("Unsupported sample rate for this device: $sampleRate"))
            return
        }

        val record = try {
            AudioRecord(
                MediaRecorder.AudioSource.VOICE_RECOGNITION,
                sampleRate,
                AudioFormat.CHANNEL_IN_MONO,
                AudioFormat.ENCODING_PCM_16BIT,
                minBuf * 4
            )
        } catch (e: SecurityException) {
            listener.onError(e)
            return
        }

        if (record.state != AudioRecord.STATE_INITIALIZED) {
            record.release()
            listener.onError(IllegalStateException("Failed to initialize the microphone"))
            return
        }

        audioRecord = record
        running = true
        record.startRecording()

        if (record.recordingState != AudioRecord.RECORDSTATE_RECORDING) {
            // startRecording() can fail silently (mic held by another app,
            // a hardware/driver hiccup, etc). Catching it here up front
            // avoids ever entering the capture loop with a record that will
            // just return an error code on every read() forever.
            record.release()
            audioRecord = null
            running = false
            listener.onError(IllegalStateException("Microphone did not start (in use by another app?)"))
            return
        }

        thread = Thread { runCaptureLoop(record, listener) }.apply {
            name = "GatedSpeechService"
            start()
        }
    }

    private fun runCaptureLoop(record: AudioRecord, listener: Listener) {
        // Deliberately NOT elevated (e.g. THREAD_PRIORITY_URGENT_AUDIO):
        // the expensive part of this loop is Vosk's decode work
        // (acceptWaveForm), not the raw capture, and we'd rather risk an
        // occasional dropped audio chunk under load than have decode work
        // compete with the UI thread at audio-grade priority.
        Process.setThreadPriority(Process.THREAD_PRIORITY_BACKGROUND)

        Log.i(TAG, "Capture loop started, sampleRate=$sampleRate chunkSamples=$CHUNK_SAMPLES")

        val chunk = ShortArray(CHUNK_SAMPLES)
        var noiseFloor = INITIAL_NOISE_FLOOR
        var hangover = 0
        var consecutiveBadReads = 0
        var lastDispatchedPartial: String? = null
        var lastPartialDispatchAt = 0L
        var frameCount = 0L

        while (running) {
            val read = record.read(chunk, 0, chunk.size)
            if (read <= 0) {
                consecutiveBadReads++
                Log.w(TAG, "Bad read #$consecutiveBadReads (code=$read)")
                if (consecutiveBadReads > MAX_CONSECUTIVE_BAD_READS) {
                    Log.e(TAG, "Too many bad reads, stopping")
                    listener.onError(
                        IllegalStateException("Microphone read failed repeatedly (code $read) -- stopping.")
                    )
                    break
                }
                // A bare `continue` here with no backoff is what would turn
                // a stuck/misbehaving AudioRecord into an unthrottled
                // busy-spin pegging a full CPU core -- which reads exactly
                // like "the whole UI is sluggish" from the outside, on any
                // device. Always sleep a beat before retrying.
                try {
                    Thread.sleep(20)
                } catch (_: InterruptedException) {
                }
                continue
            }
            consecutiveBadReads = 0

            val rms = rms(chunk, read)
            // Only let quiet frames pull the tracked floor -- otherwise a
            // loud sentence would drag the "noise" floor up mid-sentence
            // and the gate would slam shut on its own trailing words.
            if (rms < noiseFloor * FLOOR_TRACK_CEILING) {
                noiseFloor = noiseFloor * FLOOR_SMOOTHING + rms * (1 - FLOOR_SMOOTHING)
            }

            val isSpeech = rms > maxOf(noiseFloor * SPEECH_RMS_MULTIPLIER, MIN_ABSOLUTE_RMS)
            if (isSpeech) hangover = HANGOVER_CHUNKS
            val feed = isSpeech || hangover > 0
            if (!isSpeech && hangover > 0) hangover--

            if (++frameCount % LOG_INTERVAL == 0L) {
                Log.d(TAG, "frame=$frameCount rms=%.1f floor=%.1f isSpeech=%s feed=%s hangover=%d gateOpen=%s".format(rms, noiseFloor, isSpeech, feed, hangover, if (feed) "YES" else "NO"))
            }

            if (!feed) continue

            if (frameCount % LOG_INTERVAL == 1L) {
                Log.d(TAG, "FEEDING: frame=$frameCount rms=%.1f floor=%.1f hangover=%d".format(rms, noiseFloor, hangover))
            }

            val bytes = shortsToLittleEndianBytes(chunk, read)
            try {
                if (recognizer.acceptWaveForm(bytes, bytes.size)) {
                    val result = recognizer.result
                    Log.i(TAG, "Final result: $result")
                    lastDispatchedPartial = null
                    listener.onResult(result)
                } else {
                    val partial = recognizer.partialResult
                    val now = System.currentTimeMillis()
                    // Two things that made this flood the UI thread before:
                    // (1) dispatching every ~128ms chunk even when the
                    // recognizer's in-progress guess hadn't changed at all,
                    // and (2) no floor on how often evaluateJavascript (and
                    // everything it triggers in the page's own JS) could be
                    // invoked. Both are cheap to fix and don't cost any
                    // real responsiveness -- a partial transcript updating
                    // faster than ~8/sec isn't perceptible anyway.
                    if (partial != lastDispatchedPartial && now - lastPartialDispatchAt >= MIN_PARTIAL_INTERVAL_MS) {
                        if (partial != lastDispatchedPartial) {
                            Log.d(TAG, "Partial result: $partial")
                        }
                        lastDispatchedPartial = partial
                        lastPartialDispatchAt = now
                        listener.onPartial(partial)
                    }
                }
            } catch (e: Exception) {
                Log.e(TAG, "Vosk error: ${e.message}", e)
                listener.onError(e)
                break
            }
        }

        Log.i(TAG, "Capture loop exiting, frames=$frameCount")

        // Teardown: stop and release the mic, flush the recognizer.
        try { record.stop() } catch (_: Exception) {}
        record.release()
        try { listener.onFinalResult(recognizer.finalResult) } catch (_: Exception) {}
        try { recognizer.close() } catch (_: Exception) {}
    }

    /**
     * Signals the capture thread to stop and returns immediately. Does NOT
     * wait for that thread to actually finish tearing down the microphone
     * -- it will, within roughly one read-cycle (~128ms) -- because this is
     * routinely called from the UI thread (JS bridge stop/abort, and
     * defensively at the start of every new session) and blocking there
     * for however long a stuck read() takes to return was itself a real
     * source of UI unresponsiveness.
     */
    fun stop() {
        running = false
        audioRecord = null
        thread = null
    }

    fun shutdown() = stop()

    private fun rms(samples: ShortArray, len: Int): Double {
        var sum = 0.0
        for (i in 0 until len) {
            val s = samples[i].toDouble()
            sum += s * s
        }
        return sqrt(sum / len)
    }

    private fun shortsToLittleEndianBytes(samples: ShortArray, len: Int): ByteArray {
        val bytes = ByteArray(len * 2)
        for (i in 0 until len) {
            val s = samples[i].toInt()
            bytes[i * 2] = (s and 0xFF).toByte()
            bytes[i * 2 + 1] = ((s shr 8) and 0xFF).toByte()
        }
        return bytes
    }
}
