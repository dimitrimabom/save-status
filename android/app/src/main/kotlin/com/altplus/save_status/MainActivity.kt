package com.altplus.save_status

import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.media.MediaMetadataRetriever
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.provider.DocumentsContract
import android.provider.OpenableColumns
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream
import java.security.MessageDigest
import java.util.concurrent.Executors

/**
 * Native bridge for Save Status.
 *
 * - Storage Access Framework only: the user picks the `.Statuses` folder once and the
 *   permission is persisted. No MANAGE_EXTERNAL_STORAGE, no READ_EXTERNAL_STORAGE on API 30+.
 * - Everything stays on the device.
 */
class MainActivity : FlutterActivity() {
    private val channelName = "com.altplus.savestatus/platform"
    private val pickTreeRequest = 4711
    private val io = Executors.newFixedThreadPool(3)
    private val main = Handler(Looper.getMainLooper())
    private var pendingPick: MethodChannel.Result? = null
    private var channel: MethodChannel? = null

    /** A share was copied to the inbox and its screen has not been opened yet. Main thread only. */
    private var shareReady = false

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Android 12+ closes the splash by shrinking and sliding it. Keep the logo still instead:
        // the whole splash dissolves into the app, which is already drawn underneath.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            splashScreen.setOnExitAnimationListener { splash ->
                splash.animate().alpha(0f).setDuration(150).withEndAction { splash.remove() }
            }
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val ch = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
        channel = ch
        ch.setMethodCallHandler { call, result ->
            try {
                handle(call, result)
            } catch (e: Exception) {
                result.error("native_error", e.message, null)
            }
        }
        handleShareIntent(intent)
    }

    override fun onStart() {
        super.onStart()
        StatusScanWorker.appVisible = true
        StatusScanWorker.clearNotification(this)
    }

    override fun onStop() {
        StatusScanWorker.appVisible = false
        super.onStop()
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        handleShareIntent(intent)
    }

    private fun handle(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "isInstalled" -> result.success(isInstalled(call.argument<String>("package")!!))
            "launchApp" -> {
                val i = packageManager.getLaunchIntentForPackage(call.argument<String>("package")!!)
                if (i == null) result.success(false) else {
                    startActivity(i)
                    result.success(true)
                }
            }
            "pickTree" -> pickTree(call.argument<String>("initialPath"), result)
            "persistedTrees" -> result.success(
                contentResolver.persistedUriPermissions.filter { it.isReadPermission }
                    .map { it.uri.toString() }
            )
            "releaseTree" -> {
                val uri = Uri.parse(call.argument<String>("uri")!!)
                try {
                    contentResolver.releasePersistableUriPermission(
                        uri, Intent.FLAG_GRANT_READ_URI_PERMISSION
                    )
                } catch (_: Exception) {
                }
                result.success(true)
            }
            "listChildren" -> async(result) { StatusFolder.list(contentResolver, Uri.parse(call.argument<String>("treeUri")!!)) }
            "copyTo" -> async(result) {
                copyTo(Uri.parse(call.argument<String>("uri")!!), call.argument<String>("dest")!!)
            }
            "readBytes" -> async(result) {
                contentResolver.openInputStream(Uri.parse(call.argument<String>("uri")!!))
                    ?.use { it.readBytes() }
            }
            "thumbnail" -> async(result) {
                thumbnail(
                    Uri.parse(call.argument<String>("uri")!!),
                    call.argument<Boolean>("video") ?: false,
                    call.argument<String>("dest")!!,
                    call.argument<Int>("size") ?: 360
                )
            }
            "mediaInfo" -> async(result) {
                mediaInfo(
                    Uri.parse(call.argument<String>("uri")!!),
                    call.argument<Boolean>("video") ?: false
                )
            }
            "freeSpace" -> result.success(File(call.argument<String>("path")!!).usableSpace)
            "takeShare" -> {
                result.success(shareReady)
                shareReady = false
            }
            "setBackgroundScan" -> {
                StatusScanWorker.schedule(this, call.argument<Boolean>("enabled") ?: false)
                result.success(true)
            }
            else -> result.notImplemented()
        }
    }

    private fun <T> async(result: MethodChannel.Result, block: () -> T?) {
        io.execute {
            try {
                val v = block()
                main.post { result.success(v) }
            } catch (e: Exception) {
                main.post { result.error("native_error", e.message, null) }
            }
        }
    }

    private fun isInstalled(pkg: String): Boolean = try {
        packageManager.getPackageInfo(pkg, 0)
        true
    } catch (_: PackageManager.NameNotFoundException) {
        false
    }

    // ---- SAF -------------------------------------------------------------------------------

    private fun pickTree(initialPath: String?, result: MethodChannel.Result) {
        if (pendingPick != null) {
            result.error("busy", "A folder picker is already open", null)
            return
        }
        val i = Intent(Intent.ACTION_OPEN_DOCUMENT_TREE)
        i.addFlags(
            Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION
        )
        if (initialPath != null && Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            i.putExtra(
                DocumentsContract.EXTRA_INITIAL_URI,
                DocumentsContract.buildDocumentUri(
                    "com.android.externalstorage.documents", "primary:$initialPath"
                )
            )
        }
        pendingPick = result
        startActivityForResult(i, pickTreeRequest)
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != pickTreeRequest) return
        val r = pendingPick ?: return
        pendingPick = null
        val uri = data?.data
        if (resultCode != RESULT_OK || uri == null) {
            r.success(null)
            return
        }
        try {
            contentResolver.takePersistableUriPermission(uri, Intent.FLAG_GRANT_READ_URI_PERMISSION)
        } catch (_: Exception) {
        }
        r.success(uri.toString())
    }

    // ---- Files -----------------------------------------------------------------------------

    /** Stream-copies [uri] into [dest] and returns its SHA-1 + size. */
    private fun copyTo(uri: Uri, dest: String): Map<String, Any> {
        val md = MessageDigest.getInstance("SHA-1")
        val file = File(dest)
        file.parentFile?.mkdirs()
        var total = 0L
        contentResolver.openInputStream(uri)!!.use { input ->
            FileOutputStream(file).use { output ->
                val buf = ByteArray(64 * 1024)
                while (true) {
                    val n = input.read(buf)
                    if (n < 0) break
                    md.update(buf, 0, n)
                    output.write(buf, 0, n)
                    total += n
                }
            }
        }
        return mapOf("sha1" to md.digest().joinToString("") { "%02x".format(it) }, "size" to total)
    }

    private fun thumbnail(uri: Uri, video: Boolean, dest: String, size: Int): Boolean {
        val file = File(dest)
        if (file.exists() && file.length() > 0) return true
        file.parentFile?.mkdirs()
        var bmp: Bitmap? = null
        if (video) {
            val r = MediaMetadataRetriever()
            try {
                r.setDataSource(this, uri)
                bmp = r.getFrameAtTime(0)
            } finally {
                r.release()
            }
        } else {
            val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
            contentResolver.openInputStream(uri)?.use { BitmapFactory.decodeStream(it, null, bounds) }
            var sample = 1
            while (bounds.outWidth / (sample * 2) >= size) sample *= 2
            val opts = BitmapFactory.Options().apply { inSampleSize = sample }
            bmp = contentResolver.openInputStream(uri)?.use { BitmapFactory.decodeStream(it, null, opts) }
        }
        if (bmp == null) return false
        val scaled = if (bmp.width > size) {
            Bitmap.createScaledBitmap(bmp, size, (bmp.height * size.toFloat() / bmp.width).toInt().coerceAtLeast(1), true)
        } else bmp
        FileOutputStream(file).use { scaled.compress(Bitmap.CompressFormat.JPEG, 82, it) }
        return true
    }

    private fun mediaInfo(uri: Uri, video: Boolean): Map<String, Any?> {
        if (video) {
            val r = MediaMetadataRetriever()
            try {
                r.setDataSource(this, uri)
                return mapOf(
                    "durationMs" to r.extractMetadata(MediaMetadataRetriever.METADATA_KEY_DURATION)?.toLongOrNull(),
                    "width" to r.extractMetadata(MediaMetadataRetriever.METADATA_KEY_VIDEO_WIDTH)?.toIntOrNull(),
                    "height" to r.extractMetadata(MediaMetadataRetriever.METADATA_KEY_VIDEO_HEIGHT)?.toIntOrNull(),
                )
            } finally {
                r.release()
            }
        }
        val o = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        contentResolver.openInputStream(uri)?.use { BitmapFactory.decodeStream(it, null, o) }
        return mapOf("durationMs" to null, "width" to o.outWidth, "height" to o.outHeight)
    }

    // ---- Share-in (ACTION_SEND / SEND_MULTIPLE) -------------------------------------------------

    private fun handleShareIntent(i: Intent?) {
        if (i == null) return
        // Reopened from the recent apps list: Android sends the old share again.
        if (i.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0) return
        val uris = ArrayList<Uri>()
        when (i.action) {
            Intent.ACTION_SEND -> @Suppress("DEPRECATION") (i.getParcelableExtra<Uri>(Intent.EXTRA_STREAM))?.let { uris.add(it) }
            Intent.ACTION_SEND_MULTIPLE -> @Suppress("DEPRECATION") i.getParcelableArrayListExtra<Uri>(Intent.EXTRA_STREAM)?.let { uris.addAll(it) }
            else -> return
        }
        if (uris.isEmpty()) return
        // Consume so a rotation or resume does not import twice.
        i.action = Intent.ACTION_MAIN
        io.execute {
            val dir = File(filesDir, "inbox").apply { mkdirs() }
            var n = 0
            var copied = 0
            for (u in uris) {
                try {
                    var name = "shared_${System.currentTimeMillis()}_${n++}"
                    contentResolver.query(u, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)?.use {
                        if (it.moveToFirst() && !it.isNull(0)) name = it.getString(0)
                    }
                    val mime = contentResolver.getType(u) ?: ""
                    if (!name.contains('.')) {
                        name += if (mime.startsWith("video/")) ".mp4" else ".jpg"
                    }
                    val dest = File(dir, "${System.currentTimeMillis()}_$n" + "_" + name)
                    contentResolver.openInputStream(u)?.use { input ->
                        FileOutputStream(dest).use { input.copyTo(it) }
                        copied++
                    }
                } catch (_: Exception) {
                }
            }
            main.post {
                if (copied > 0) shareReady = true
                channel?.invokeMethod("inboxChanged", null)
            }
        }
    }
}
