package app.yoi.anime_watchlist_app

import android.net.Uri
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.text.TextRecognition
import com.google.mlkit.vision.text.chinese.ChineseTextRecognizerOptions
import com.google.mlkit.vision.text.japanese.JapaneseTextRecognizerOptions
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "yoi/poster")
            .setMethodCallHandler { call, result ->
                val path = call.arguments as? String
                if (call.method != "read" || path == null) {
                    result.notImplemented()
                } else {
                    Thread {
                        try {
                            val input = InputImage.fromFilePath(applicationContext, Uri.fromFile(File(path)))
                            runOnUiThread { recognize(input, result) }
                        } catch (_: Exception) {
                            runOnUiThread { result.error("image", null, null) }
                        }
                    }.start()
                }
            }
    }

    private fun recognize(image: InputImage, result: MethodChannel.Result) {
        // Run one bundled model at a time to limit peak memory on older phones.
        val lines = linkedSetOf<String>()
        fun read(japanese: Boolean, previousSuccess: Boolean) {
            val client = if (japanese) {
                TextRecognition.getClient(JapaneseTextRecognizerOptions.Builder().build())
            } else {
                TextRecognition.getClient(ChineseTextRecognizerOptions.Builder().build())
            }
            client.process(image).addOnCompleteListener { task ->
                client.close()
                if (task.isSuccessful) {
                    task.result.textBlocks.flatMap { it.lines }.forEach { lines.add(it.text) }
                }
                if (!japanese) read(true, task.isSuccessful)
                else if (task.isSuccessful || previousSuccess) result.success(lines.toList())
                else result.error("scan", null, null)
            }
        }
        read(false, false)
    }
}
