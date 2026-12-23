package io.github.obstinix.rubrium

import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var files: FileBridge? = null
    private var restored: Bundle? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        restored = savedInstanceState
        super.onCreate(savedInstanceState)
    }

    override fun onSaveInstanceState(outState: Bundle) {
        super.onSaveInstanceState(outState)
        files?.onSave(outState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        files = FileBridge(this, flutterEngine.dartExecutor.binaryMessenger).also { it.onLaunch(intent, restored) }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        files?.dispose()
        files = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        files?.onNewIntent(intent)
    }

    @Deprecated("FlutterActivity is not a ComponentActivity, so the result API is not available.")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (files?.onResult(requestCode, resultCode, data) != true) {
            @Suppress("DEPRECATION")
            super.onActivityResult(requestCode, resultCode, data)
        }
    }
}
