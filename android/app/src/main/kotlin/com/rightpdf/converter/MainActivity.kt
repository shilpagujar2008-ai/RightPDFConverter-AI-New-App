package com.rightpdf.converter

import android.app.DownloadManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// FlutterFragmentActivity is required for biometric authentication (local_auth plugin)
class MainActivity : FlutterFragmentActivity() {

    private val downloadChannelName = "com.rightpdf.converter/downloads"
    private var methodChannel: MethodChannel? = null
    private var downloadReceiver: BroadcastReceiver? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        methodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, downloadChannelName)
        methodChannel?.setMethodCallHandler { call, result ->
            when (call.method) {
                "enqueueDownload" -> {
                    val url = call.argument<String>("url")
                    val fileName = call.argument<String>("fileName")
                    val mimeType = call.argument<String>("mimeType")
                    if (url == null || fileName == null) {
                        result.error("INVALID_ARGS", "url and fileName are required", null)
                        return@setMethodCallHandler
                    }
                    val id = DownloadHelper.enqueueDownload(applicationContext, url, fileName, mimeType)
                    result.success(id)
                }
                "saveBase64ToDownloads" -> {
                    val base64Data = call.argument<String>("base64Data")
                    val fileName = call.argument<String>("fileName")
                    if (base64Data == null || fileName == null) {
                        result.error("INVALID_ARGS", "base64Data and fileName are required", null)
                        return@setMethodCallHandler
                    }
                    val path = DownloadHelper.saveBase64ToDownloads(applicationContext, base64Data, fileName)
                    result.success(path)
                }
                "copyToDownloads" -> {
                    val sourcePath = call.argument<String>("sourcePath")
                    val fileName = call.argument<String>("fileName")
                    if (sourcePath == null || fileName == null) {
                        result.error("INVALID_ARGS", "sourcePath and fileName are required", null)
                        return@setMethodCallHandler
                    }
                    val path = DownloadHelper.copyToDownloads(applicationContext, sourcePath, fileName)
                    result.success(path)
                }
                "openFile" -> {
                    val filePath = call.argument<String>("filePath")
                    val mimeType = call.argument<String>("mimeType")
                    if (filePath == null) {
                        result.error("INVALID_ARGS", "filePath is required", null)
                        return@setMethodCallHandler
                    }
                    result.success(DownloadHelper.openFile(applicationContext, filePath, mimeType))
                }
                else -> result.notImplemented()
            }
        }

        // Notify Dart + auto-open the file once a system DownloadManager download completes.
        downloadReceiver = object : BroadcastReceiver() {
            override fun onReceive(context: Context, intent: Intent) {
                val downloadId = intent.getLongExtra(DownloadManager.EXTRA_DOWNLOAD_ID, -1L)
                methodChannel?.invokeMethod("onDownloadComplete", mapOf("downloadId" to downloadId))
            }
        }
        androidx.core.content.ContextCompat.registerReceiver(
            this,
            downloadReceiver,
            IntentFilter(DownloadManager.ACTION_DOWNLOAD_COMPLETE),
            androidx.core.content.ContextCompat.RECEIVER_EXPORTED
        )
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        downloadReceiver?.let {
            try {
                unregisterReceiver(it)
            } catch (e: IllegalArgumentException) {
                // already unregistered
            }
        }
        downloadReceiver = null
        methodChannel = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
