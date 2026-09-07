package com.example.auto_teleprompter

import android.Manifest
import android.content.pm.PackageManager
import android.os.Handler
import android.os.Looper
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import org.json.JSONObject
import org.vosk.LibVosk
import org.vosk.LogLevel
import org.vosk.Model
import org.vosk.Recognizer

class MainActivity : FlutterActivity() {

    companion object {
        private const val METHOD_CHANNEL = "auto_teleprompter/native"
        private const val EVENT_CHANNEL = "auto_teleprompter/speech_events"
        private const val MIC_PERMISSION_REQUEST = 1001
        private const val SAMPLE_RATE = 16000.0f
    }

    private val mainHandler = Handler(Looper.getMainLooper())

    private var eventSink: EventChannel.EventSink? = null

    private var currentModel: Model? = null
    private var currentModelId: String? = null
    private var recognizer: Recognizer? = null
    private var speechService: GatedSpeechService? = null

    private var pendingLanguage: String? = null
    private var pendingStartResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        LibVosk.setLogLevel(LogLevel.WARNINGS)

        EventChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            EVENT_CHANNEL
        ).setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(
                arguments: Any?,
                events: EventChannel.EventSink?
            ) {
                eventSink = events
            }

            override fun onCancel(arguments: Any?) {
                eventSink = null
            }
        })

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            METHOD_CHANNEL
        ).setMethodCallHandler { call, result ->

            val language =
                call.argument<String>("language") ?: "en-GB"

            when (call.method) {

                "ping" -> {
                    result.success("Hello from Kotlin")
                }

                "isModelDownloaded" -> {
                    val model = VoskModels.forLanguage(language)

                    if (model == null) {
                        result.error(
                            "UNKNOWN_LANGUAGE",
                            "No Vosk model for $language",
                            null
                        )
                    } else {
                        result.success(
                            ModelManager.isDownloaded(this, model.modelId)
                        )
                    }
                }

                "downloadModel" -> {
                    downloadModel(language, result)
                }

                "startRecognition" -> {
                    startRecognition(language, result)
                }

                "stopRecognition" -> {
                    stopRecognition()
                    result.success(null)
                }

                else -> result.notImplemented()
            }
        }
    }

    private fun downloadModel(
        language: String,
        result: MethodChannel.Result
    ) {
        val model = VoskModels.forLanguage(language)

        if (model == null) {
            result.error(
                "UNKNOWN_LANGUAGE",
                "No Vosk model for $language",
                null
            )
            return
        }

        if (ModelManager.isDownloaded(this, model.modelId)) {
            result.success(true)
            return
        }

        ModelManager.download(
            this,
            model,
            onProgress = { downloaded, total ->
                emitEvent(
                    mapOf(
                        "type" to "downloadProgress",
                        "downloaded" to downloaded,
                        "total" to total
                    )
                )
            },
            onComplete = { downloadResult ->
                downloadResult
                    .onSuccess {
                        result.success(true)
                    }
                    .onFailure { error ->
                        result.error(
                            "DOWNLOAD_FAILED",
                            error.message,
                            null
                        )
                    }
            }
        )
    }

    private fun startRecognition(
        language: String,
        result: MethodChannel.Result
    ) {
        if (
            ContextCompat.checkSelfPermission(
                this,
                Manifest.permission.RECORD_AUDIO
            ) != PackageManager.PERMISSION_GRANTED
        ) {
            pendingLanguage = language
            pendingStartResult = result

            requestPermissions(
                arrayOf(Manifest.permission.RECORD_AUDIO),
                MIC_PERMISSION_REQUEST
            )

            return
        }

        loadModelAndStart(language, result)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(
            requestCode,
            permissions,
            grantResults
        )

        if (requestCode != MIC_PERMISSION_REQUEST) return

        val language = pendingLanguage
        val result = pendingStartResult

        pendingLanguage = null
        pendingStartResult = null

        if (result == null || language == null) return

        if (
            grantResults.isNotEmpty() &&
            grantResults[0] == PackageManager.PERMISSION_GRANTED
        ) {
            loadModelAndStart(language, result)
        } else {
            result.error(
                "MIC_PERMISSION_DENIED",
                "Microphone permission was denied",
                null
            )
        }
    }

    private fun loadModelAndStart(
        language: String,
        result: MethodChannel.Result
    ) {
        val languageModel = VoskModels.forLanguage(language)

        if (languageModel == null) {
            result.error(
                "UNKNOWN_LANGUAGE",
                "No Vosk model for $language",
                null
            )
            return
        }

        if (
            !ModelManager.isDownloaded(
                this,
                languageModel.modelId
            )
        ) {
            result.error(
                "MODEL_NOT_DOWNLOADED",
                "${languageModel.displayName} model is not downloaded",
                null
            )
            return
        }

        if (
            currentModel != null &&
            currentModelId == languageModel.modelId
        ) {
            startVoskSession(result)
            return
        }

        Thread {
            try {
                val directory =
                    ModelManager.localDir(
                        this,
                        languageModel.modelId
                    )

                val model = Model(directory.absolutePath)

                mainHandler.post {
                    currentModel = model
                    currentModelId = languageModel.modelId

                    startVoskSession(result)
                }

            } catch (e: Exception) {
                mainHandler.post {
                    result.error(
                        "MODEL_LOAD_FAILED",
                        e.message,
                        null
                    )
                }
            }
        }.start()
    }

    private fun startVoskSession(
        result: MethodChannel.Result
    ) {
        if (speechService != null) {
            result.success(null)
            return
        }

        val model = currentModel

        if (model == null) {
            result.error(
                "NO_MODEL",
                "No speech model is loaded",
                null
            )
            return
        }

        try {
            val rec = Recognizer(model, SAMPLE_RATE)

            recognizer = rec

            val service =
                GatedSpeechService(
                    rec,
                    SAMPLE_RATE.toInt()
                )

            speechService = service

            service.startListening(voskListener)

            emitEvent(
                mapOf("type" to "started")
            )

            result.success(null)

        } catch (e: Exception) {
            recognizer = null
            speechService = null

            result.error(
                "START_FAILED",
                e.message,
                null
            )
        }
    }

    private fun stopRecognition() {
        speechService?.stop()

        speechService = null
        recognizer = null

        emitEvent(
            mapOf("type" to "stopped")
        )
    }

    private val voskListener =
        object : GatedSpeechService.Listener {

            override fun onPartial(
                hypothesis: String
            ) {
                val text =
                    extractField(
                        hypothesis,
                        "partial"
                    )

                if (!text.isNullOrBlank()) {
                    emitEvent(
                        mapOf(
                            "type" to "result",
                            "text" to text,
                            "isFinal" to false
                        )
                    )
                }
            }

            override fun onResult(
                hypothesis: String
            ) {
                val text =
                    extractField(
                        hypothesis,
                        "text"
                    )

                if (!text.isNullOrBlank()) {
                    emitEvent(
                        mapOf(
                            "type" to "result",
                            "text" to text,
                            "isFinal" to true
                        )
                    )
                }
            }

            override fun onFinalResult(
                hypothesis: String
            ) {
                val text =
                    extractField(
                        hypothesis,
                        "text"
                    )

                if (!text.isNullOrBlank()) {
                    emitEvent(
                        mapOf(
                            "type" to "result",
                            "text" to text,
                            "isFinal" to true
                        )
                    )
                }
            }

            override fun onError(e: Exception) {
                emitEvent(
                    mapOf(
                        "type" to "error",
                        "message" to (e.message ?: "Unknown speech error")
                    )
                )
            }
        }

    private fun extractField(
        json: String?,
        field: String
    ): String? {
        if (json.isNullOrBlank()) return null

        return try {
            JSONObject(json).optString(field, "")
        } catch (_: Exception) {
            null
        }
    }

    private fun emitEvent(
        event: Map<String, Any?>
    ) {
        mainHandler.post {
            eventSink?.success(event)
        }
    }

    override fun onDestroy() {
        stopRecognition()

        // GatedSpeechService owns and closes the Recognizer.
        // Avoid closing the Model while its capture thread might
        // still be completing teardown.
        currentModel = null

        super.onDestroy()
    }
}