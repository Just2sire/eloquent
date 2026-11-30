package com.just2sire.eloquent

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            DOWNLOADS_CHANNEL,
        ).setMethodCallHandler(::handleDownloadCall)
    }

    /// Pilote le service qui maintient les téléchargements en arrière-plan.
    private fun handleDownloadCall(call: MethodCall, result: MethodChannel.Result) {
        try {
            when (call.method) {
                "start" -> ModelDownloadService.start(
                    context = this,
                    title = call.stringArgument("title"),
                    body = call.stringArgument("body"),
                    channelName = call.stringArgument("channelName"),
                    channelDescription = call.stringArgument("channelDescription"),
                )
                "progress" -> ModelDownloadService.progress(
                    context = this,
                    title = call.stringArgument("title"),
                    body = call.stringArgument("body"),
                    percent = call.argument<Int>("percent") ?: 0,
                )
                "stop" -> ModelDownloadService.stop(this)
                else -> {
                    result.notImplemented()
                    return
                }
            }
            result.success(null)
        } catch (error: Exception) {
            result.error("download_service_failed", error.message, null)
        }
    }

    private fun MethodCall.stringArgument(key: String): String =
        argument<String>(key) ?: ""

    companion object {
        private const val DOWNLOADS_CHANNEL = "eloquent/downloads"
    }
}
