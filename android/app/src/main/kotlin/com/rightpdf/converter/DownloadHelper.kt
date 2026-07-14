package com.rightpdf.converter

import android.app.DownloadManager
import android.content.Context
import android.net.Uri
import android.os.Environment
import androidx.core.content.FileProvider
import java.io.File

/**
 * Native download helper backing the "com.rightpdf.converter/downloads"
 * MethodChannel registered in MainActivity.
 *
 * Handles:
 *  - Enqueuing http(s)/blob-resolved downloads through Android's system
 *    DownloadManager (shows a system download notification automatically).
 *  - Saving files directly into the public Downloads folder for content
 *    already produced on-device (e.g. merged/split/compressed PDFs).
 *  - Opening a downloaded file with the system's default viewer via
 *    FileProvider, once the download completes.
 *
 * Blob URLs (blob:https://...) cannot be resolved by native Android code
 * directly -- they only exist inside a WebView's JS context. For blob
 * downloads, the WebView-side JS should convert the blob to a base64 data
 * URL (FileReader.readAsDataURL) and hand the bytes to
 * [saveBase64ToDownloads], or upload/re-fetch the same resource over a
 * regular https URL and pass it to [enqueueDownload].
 */
object DownloadHelper {

    /** Enqueues a regular http/https URL through the system DownloadManager. */
    fun enqueueDownload(
        context: Context,
        url: String,
        fileName: String,
        mimeType: String?
    ): Long {
        val request = DownloadManager.Request(Uri.parse(url))
            .setTitle(fileName)
            .setDescription("Downloading $fileName")
            .setNotificationVisibility(DownloadManager.Request.VISIBILITY_VISIBLE_NOTIFY_COMPLETED)
            .setDestinationInExternalPublicDir(Environment.DIRECTORY_DOWNLOADS, fileName)
            .setAllowedOverMetered(true)
            .setAllowedOverRoaming(true)

        if (!mimeType.isNullOrBlank()) {
            request.setMimeType(mimeType)
        }

        val manager = context.getSystemService(Context.DOWNLOAD_SERVICE) as DownloadManager
        return manager.enqueue(request)
    }

    /** Writes raw base64 bytes (e.g. resolved from a blob: URL in a WebView) straight to Downloads. */
    fun saveBase64ToDownloads(context: Context, base64Data: String, fileName: String): String {
        val cleaned = if (base64Data.contains(",")) base64Data.substringAfter(",") else base64Data
        val bytes = android.util.Base64.decode(cleaned, android.util.Base64.DEFAULT)

        val downloadsDir = Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS)
        if (!downloadsDir.exists()) downloadsDir.mkdirs()
        val outFile = File(downloadsDir, fileName)
        outFile.writeBytes(bytes)

        notifyMediaScanner(context, outFile)
        return outFile.absolutePath
    }

    /** Copies a file already produced by the app (e.g. app cache dir) into the public Downloads folder. */
    fun copyToDownloads(context: Context, sourcePath: String, fileName: String): String {
        val sourceFile = File(sourcePath)
        val downloadsDir = Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS)
        if (!downloadsDir.exists()) downloadsDir.mkdirs()
        val outFile = File(downloadsDir, fileName)
        sourceFile.copyTo(outFile, overwrite = true)

        notifyMediaScanner(context, outFile)
        return outFile.absolutePath
    }

    /** Opens a downloaded file with the system's default viewer using FileProvider. */
    fun openFile(context: Context, filePath: String, mimeType: String?): Boolean {
        val file = File(filePath)
        if (!file.exists()) return false

        val uri: Uri = FileProvider.getUriForFile(
            context,
            "${context.packageName}.fileprovider",
            file
        )

        val intent = android.content.Intent(android.content.Intent.ACTION_VIEW).apply {
            setDataAndType(uri, mimeType ?: guessMimeType(file.name))
            addFlags(android.content.Intent.FLAG_GRANT_READ_URI_PERMISSION)
            addFlags(android.content.Intent.FLAG_ACTIVITY_NEW_TASK)
        }

        return try {
            context.startActivity(intent)
            true
        } catch (e: android.content.ActivityNotFoundException) {
            false
        }
    }

    private fun notifyMediaScanner(context: Context, file: File) {
        android.media.MediaScannerConnection.scanFile(
            context,
            arrayOf(file.absolutePath),
            null,
            null
        )
    }

    private fun guessMimeType(fileName: String): String {
        val ext = fileName.substringAfterLast('.', "")
        return android.webkit.MimeTypeMap.getSingleton()
            .getMimeTypeFromExtension(ext) ?: "application/octet-stream"
    }
}
