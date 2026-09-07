package com.example.auto_teleprompter

import android.content.Context
import android.os.Handler
import android.os.Looper
import java.io.File
import java.io.FileOutputStream
import java.io.IOException
import java.net.HttpURLConnection
import java.net.URL
import java.util.concurrent.Executors
import java.util.zip.ZipInputStream

/**
 * Downloads a Vosk model zip from alphacephei.com, extracts it into
 * app-private storage, and normalizes the result to a single directory
 * containing the model files directly (Vosk zips nest everything one level
 * deep under a folder matching the zip name -- this flattens that away so
 * callers can just pass the returned path straight to `Model(path)`).
 *
 * Everything here runs off the main thread; callers are responsible for
 * hopping back to the UI thread in their callbacks (this class always
 * delivers callbacks via a main-looper Handler, so callers don't have to).
 */
object ModelManager {

    private val executor = Executors.newSingleThreadExecutor()
    private val mainHandler = Handler(Looper.getMainLooper())

    private fun modelsRoot(context: Context) = File(context.filesDir, "vosk-models")

    fun localDir(context: Context, modelId: String): File = File(modelsRoot(context), modelId)

    /** True once a model has been fully downloaded, extracted, and verified. */
    fun isDownloaded(context: Context, modelId: String): Boolean =
        File(localDir(context, modelId), ".ready").exists()

    fun delete(context: Context, modelId: String) {
        localDir(context, modelId).deleteRecursively()
    }

    /**
     * @param onProgress (bytesDownloaded, totalBytes -- totalBytes is -1 if
     *   the server didn't send a Content-Length) called repeatedly on the
     *   main thread during download; extraction itself doesn't report
     *   progress (it's fast relative to the download for these model sizes).
     * @param onComplete called once, on the main thread, with either the
     *   final model directory path or a failure.
     */
    fun download(
        context: Context,
        model: VoskLanguageModel,
        onProgress: (downloaded: Long, total: Long) -> Unit,
        onComplete: (Result<String>) -> Unit
    ) {
        executor.execute {
            val dir = localDir(context, model.modelId)
            val zipFile = File(modelsRoot(context), "${model.modelId}.zip.part")
            try {
                dir.deleteRecursively()
                dir.mkdirs()
                modelsRoot(context).mkdirs()

                downloadToFile(model.url, zipFile) { downloaded, total ->
                    mainHandler.post { onProgress(downloaded, total) }
                }
                extractZip(zipFile, dir)
                normalizeModelRoot(dir)
                File(dir, ".ready").createNewFile()

                mainHandler.post { onComplete(Result.success(dir.absolutePath)) }
            } catch (e: Exception) {
                dir.deleteRecursively()
                mainHandler.post { onComplete(Result.failure(e)) }
            } finally {
                zipFile.delete()
            }
        }
    }

    private fun downloadToFile(url: String, dest: File, onProgress: (Long, Long) -> Unit) {
        var connection: HttpURLConnection? = null
        try {
            var currentUrl = url
            // Follow redirects manually -- HttpURLConnection doesn't follow
            // http->https or cross-host redirects automatically, and the
            // model host has redirected in the past.
            repeat(5) {
                val conn = URL(currentUrl).openConnection() as HttpURLConnection
                conn.connectTimeout = 15000
                conn.readTimeout = 15000
                conn.instanceFollowRedirects = true
                conn.connect()
                val code = conn.responseCode
                if (code in 300..399) {
                    val location = conn.getHeaderField("Location")
                    conn.disconnect()
                    if (location.isNullOrBlank()) throw IOException("Redirect with no Location header")
                    currentUrl = location
                    return@repeat
                }
                if (code != HttpURLConnection.HTTP_OK) {
                    throw IOException("Download failed: HTTP $code for $currentUrl")
                }
                connection = conn
                return@repeat
            }
            val conn = connection ?: throw IOException("Too many redirects downloading $url")
            val total = conn.contentLengthLong
            conn.inputStream.use { input ->
                FileOutputStream(dest).use { output ->
                    val buffer = ByteArray(65536)
                    var downloaded = 0L
                    var lastReportedAt = 0L
                    while (true) {
                        val read = input.read(buffer)
                        if (read == -1) break
                        output.write(buffer, 0, read)
                        downloaded += read
                        // Don't flood the main thread with a post per 64KB chunk.
                        if (downloaded - lastReportedAt > 262144) {
                            onProgress(downloaded, total)
                            lastReportedAt = downloaded
                        }
                    }
                    onProgress(downloaded, total)
                }
            }
        } finally {
            connection?.disconnect()
        }
    }

    private fun extractZip(zipFile: File, destDir: File) {
        val canonicalDest = destDir.canonicalPath
        ZipInputStream(zipFile.inputStream().buffered()).use { zis ->
            var entry = zis.nextEntry
            val buffer = ByteArray(65536)
            while (entry != null) {
                val outFile = File(destDir, entry.name)
                // Zip-slip guard: refuse any entry that would extract outside destDir.
                if (!outFile.canonicalPath.startsWith(canonicalDest + File.separator) &&
                    outFile.canonicalPath != canonicalDest
                ) {
                    throw IOException("Zip entry escapes destination: ${entry.name}")
                }
                if (entry.isDirectory) {
                    outFile.mkdirs()
                } else {
                    outFile.parentFile?.mkdirs()
                    FileOutputStream(outFile).use { out ->
                        while (true) {
                            val read = zis.read(buffer)
                            if (read == -1) break
                            out.write(buffer, 0, read)
                        }
                    }
                }
                zis.closeEntry()
                entry = zis.nextEntry
            }
        }
    }

    /**
     * Vosk zips extract as a single top-level folder (e.g.
     * "vosk-model-small-en-us-0.15/am/..."). Flatten that folder's contents
     * up into destDir itself so callers always get a directory containing
     * the model files directly, regardless of the zip's internal naming.
     */
    private fun normalizeModelRoot(destDir: File) {
        val children = destDir.listFiles() ?: return
        if (children.size == 1 && children[0].isDirectory) {
            val nested = children[0]
            nested.listFiles()?.forEach { file ->
                file.copyRecursively(File(destDir, file.name), overwrite = true)
            }
            nested.deleteRecursively()
        }
    }
}
