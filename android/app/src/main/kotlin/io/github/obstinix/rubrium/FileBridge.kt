package io.github.obstinix.rubrium

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.DocumentsContract
import android.provider.OpenableColumns
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.IOException
import java.util.UUID
import java.util.concurrent.Executors

/**
 * System pickers and hand-offs. Everything goes through the Storage Access
 * Framework, so the app declares no storage permission at all.
 */
class FileBridge(private val activity: Activity, messenger: BinaryMessenger) : MethodChannel.MethodCallHandler {
    private val channel = MethodChannel(messenger, "rubrium/files").also { it.setMethodCallHandler(this) }
    private val worker = Executors.newSingleThreadExecutor()
    private var pending: MethodChannel.Result? = null
    private var pendingSource: File? = null
    private var launchUris: List<Uri> = emptyList()

    fun onLaunch(intent: Intent?) {
        // Reopening from Recents redelivers the old intent; the file is already in the library.
        if (intent != null && intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY == 0) launchUris = urisIn(intent)
    }

    fun onNewIntent(intent: Intent) {
        val uris = urisIn(intent)
        if (uris.isNotEmpty()) copyIn(uris) { channel.invokeMethod("opened", it) }
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
        worker.shutdown()
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "takeLaunchFiles" -> {
                val uris = launchUris
                launchUris = emptyList()
                if (uris.isEmpty()) result.success(emptyList<Any>()) else copyIn(uris) { result.success(it) }
            }
            "pick" -> launch(PICK, result, Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                addCategory(Intent.CATEGORY_OPENABLE)
                // Many providers report ebooks as octet-stream, so any type is
                // allowed here and the file is identified from its contents.
                type = "*/*"
                putExtra(Intent.EXTRA_ALLOW_MULTIPLE, true)
            })
            "saveAs" -> {
                val name = call.argument<String>("name")!!
                pendingSource = File(call.argument<String>("path")!!)
                launch(SAVE, result, Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                    addCategory(Intent.CATEGORY_OPENABLE)
                    type = mimeOf(name)
                    putExtra(Intent.EXTRA_TITLE, name)
                })
            }
            "pickFolder" -> launch(FOLDER, result, Intent(Intent.ACTION_OPEN_DOCUMENT_TREE).addFlags(FOLDER_FLAGS))
            "saveToFolder" -> saveToFolder(File(call.argument<String>("path")!!), call.argument<String>("name")!!, Uri.parse(call.argument<String>("folder")!!), result)
            "define" -> result.success(define(call.argument<String>("text")!!))
            else -> result.notImplemented()
        }
    }

    fun onResult(request: Int, resultCode: Int, data: Intent?): Boolean {
        if (request !in PICK..FOLDER) return false
        val result = pending ?: return true
        pending = null
        val chosen = if (resultCode == Activity.RESULT_OK) data else null
        when (request) {
            PICK -> {
                val clip = chosen?.clipData
                val uris = if (clip != null) (0 until clip.itemCount).map { clip.getItemAt(it).uri } else listOfNotNull(chosen?.data)
                copyIn(uris) { result.success(it) }
            }
            SAVE -> {
                val source = pendingSource
                pendingSource = null
                val target = chosen?.data
                if (target == null || source == null) result.success(false) else background(result) {
                    writeTo(target, source)
                    true
                }
            }
            FOLDER -> {
                val tree = chosen?.data
                if (tree == null) result.success(null) else background(result) {
                    activity.contentResolver.takePersistableUriPermission(tree, FOLDER_FLAGS and FOLDER_GRANTS)
                    val folder = DocumentsContract.buildDocumentUriUsingTree(tree, DocumentsContract.getTreeDocumentId(tree))
                    mapOf("uri" to tree.toString(), "name" to (displayName(folder) ?: "Folder"))
                }
            }
        }
        return true
    }

    private fun launch(request: Int, result: MethodChannel.Result, intent: Intent) {
        if (pending != null) {
            result.error("busy", "Another picker is already open.", null)
            return
        }
        pending = result
        try {
            @Suppress("DEPRECATION")
            activity.startActivityForResult(intent, request)
        } catch (_: ActivityNotFoundException) {
            pending = null
            result.error("unavailable", "This device has no file picker.", null)
        }
    }

    private fun saveToFolder(source: File, name: String, tree: Uri, result: MethodChannel.Result) = background(result) {
        val folder = DocumentsContract.buildDocumentUriUsingTree(tree, DocumentsContract.getTreeDocumentId(tree))
        val target = DocumentsContract.createDocument(activity.contentResolver, folder, mimeOf(name), name) ?: throw IOException("Could not create the file.")
        writeTo(target, source)
        null
    }

    /** Copies [source] out, removing the target again if the copy does not finish. */
    private fun writeTo(target: Uri, source: File) {
        try {
            val out = activity.contentResolver.openOutputStream(target, "wt") ?: throw IOException("Could not open the destination.")
            out.use { stream -> source.inputStream().use { it.copyTo(stream, BUFFER) } }
        } catch (error: Exception) {
            runCatching { DocumentsContract.deleteDocument(activity.contentResolver, target) }
            throw error
        }
    }

    /** Copies shared documents into the cache; unreadable ones are reported with an empty path. */
    private fun copyIn(uris: List<Uri>, done: (List<Map<String, String>>) -> Unit) {
        worker.execute {
            val copies = uris.map { uri ->
                val name = displayName(uri) ?: uri.lastPathSegment?.substringAfterLast('/') ?: "Document"
                val file = File(activity.cacheDir, "incoming/${UUID.randomUUID()}")
                try {
                    file.parentFile?.mkdirs()
                    val input = activity.contentResolver.openInputStream(uri) ?: throw IOException("No content")
                    input.use { stream -> file.outputStream().use { stream.copyTo(it, BUFFER) } }
                    mapOf("path" to file.path, "name" to name)
                } catch (_: Exception) {
                    file.delete()
                    mapOf("path" to "", "name" to name)
                }
            }
            activity.runOnUiThread { done(copies) }
        }
    }

    private fun background(result: MethodChannel.Result, work: () -> Any?) {
        worker.execute {
            val outcome = runCatching(work)
            activity.runOnUiThread {
                outcome.fold({ result.success(it) }, { result.error("io", it.message, null) })
            }
        }
    }

    private fun define(text: String): Boolean {
        val define = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) Intent(Intent.ACTION_DEFINE).putExtra(Intent.EXTRA_TEXT, text) else null
        val process = Intent(Intent.ACTION_PROCESS_TEXT).setType("text/plain").putExtra(Intent.EXTRA_PROCESS_TEXT, text).putExtra(Intent.EXTRA_PROCESS_TEXT_READONLY, true)
        if (define != null && start(define)) return true
        if (activity.packageManager.queryIntentActivities(process, 0).isEmpty()) return false
        return start(Intent.createChooser(process, null))
    }

    /** Started as its own task, or it would wait underneath when Rubrium is left. */
    private fun start(intent: Intent): Boolean = try {
        activity.startActivity(intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
        true
    } catch (_: ActivityNotFoundException) {
        false
    }

    private fun displayName(uri: Uri): String? = runCatching {
        activity.contentResolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)?.use { if (it.moveToFirst()) it.getString(0) else null }
    }.getOrNull()

    private fun urisIn(intent: Intent): List<Uri> = when (intent.action) {
        Intent.ACTION_VIEW -> listOfNotNull(intent.data)
        Intent.ACTION_SEND, Intent.ACTION_SEND_MULTIPLE -> {
            val clip = intent.clipData
            if (clip == null) emptyList() else (0 until clip.itemCount).mapNotNull { clip.getItemAt(it).uri }
        }
        else -> emptyList()
    }.filter { it.scheme == "content" }

    private fun mimeOf(name: String) = when (name.substringAfterLast('.').lowercase()) {
        "pdf" -> "application/pdf"
        "epub" -> "application/epub+zip"
        "txt" -> "text/plain"
        "md" -> "text/markdown"
        else -> "application/octet-stream"
    }

    private companion object {
        const val PICK = 7101
        const val SAVE = 7102
        const val FOLDER = 7103
        const val BUFFER = 1 shl 18
        const val FOLDER_GRANTS = Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION
        const val FOLDER_FLAGS = FOLDER_GRANTS or Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION
    }
}
