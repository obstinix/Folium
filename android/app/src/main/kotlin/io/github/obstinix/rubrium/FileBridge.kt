package io.github.obstinix.rubrium

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.DocumentsContract
import android.provider.OpenableColumns
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.IOException
import java.io.InputStream
import java.io.OutputStream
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
    private val incoming = File(activity.cacheDir, "incoming")

    init {
        // Copies from an earlier run that nobody took. The worker does one thing
        // at a time, so this is over before anything new arrives.
        worker.execute { incoming.deleteRecursively() }
    }

    /** [state] is what [onSave] kept if Android closed the app and now brings it back. */
    fun onLaunch(intent: Intent?, state: Bundle?) {
        pendingSource = state?.getString(SAVING)?.let(::File)
        // Coming back, also from Recents, redelivers the old intent; that file is already in the library.
        if (state == null && intent != null && intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY == 0) launchUris = urisIn(intent)
    }

    fun onSave(state: Bundle) = state.putString(SAVING, pendingSource?.path)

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
        val chosen = if (resultCode == Activity.RESULT_OK) data else null
        val result = pending ?: return finishAfterRestart(request, chosen)
        pending = null
        when (request) {
            PICK -> copyIn(picked(chosen)) { result.success(it) }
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

    /** Android closed the app while a picker was open, so nobody waits for the answer any more. */
    private fun finishAfterRestart(request: Int, chosen: Intent?): Boolean {
        val source = pendingSource
        pendingSource = null
        val target = chosen?.data
        when (request) {
            PICK -> launchUris = picked(chosen)
            SAVE -> if (target != null) worker.execute { runCatching { writeTo(target, source ?: throw IOException("Nothing to save.")) } }
        }
        return true
    }

    private fun picked(chosen: Intent?): List<Uri> {
        val clip = chosen?.clipData ?: return listOfNotNull(chosen?.data)
        return (0 until clip.itemCount).mapNotNull { clip.getItemAt(it).uri }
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
            pendingSource = null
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

    /** Copies shared documents into the cache; unreadable ones are reported with an empty path, and whether the device is full. */
    private fun copyIn(uris: List<Uri>, done: (List<Map<String, String>>) -> Unit) {
        worker.execute {
            val copies = uris.map { uri ->
                val name = (displayName(uri) ?: uri.lastPathSegment?.substringAfterLast('/') ?: "Document").take(NAME_LIMIT)
                val file = File(incoming, UUID.randomUUID().toString())
                try {
                    incoming.mkdirs()
                    val input = activity.contentResolver.openInputStream(uri) ?: throw IOException("No content")
                    input.use { stream -> file.outputStream().use { receive(stream, it) } }
                    mapOf("path" to file.path, "name" to name)
                } catch (_: Exception) {
                    file.delete()
                    mapOf("path" to "", "name" to name, "full" to "${incoming.usableSpace < RESERVE}")
                }
            }
            activity.runOnUiThread { done(copies) }
        }
    }

    /** Copies what another app sends, but never until the device is full: it decides how much there is. */
    private fun receive(from: InputStream, to: OutputStream) {
        val buffer = ByteArray(BUFFER)
        while (true) {
            val read = from.read(buffer)
            if (read < 0) return
            if (incoming.usableSpace < RESERVE) throw IOException("Not enough space.")
            to.write(buffer, 0, read)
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
        const val SAVING = "rubrium.saving"
        const val BUFFER = 1 shl 18
        const val NAME_LIMIT = 255
        const val RESERVE = 200L shl 20
        const val FOLDER_GRANTS = Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION
        const val FOLDER_FLAGS = FOLDER_GRANTS or Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION
    }
}
