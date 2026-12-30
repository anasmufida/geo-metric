package com.example.geo_metric

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.provider.DocumentsContract
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.IOException
import kotlin.concurrent.thread

// Menyalin berkas ekspor ke tempat yang dipilih pengguna.
// Pemilihnya milik sistem, jadi tidak butuh izin penyimpanan.
class FileSaver(private val activity: Activity) : MethodChannel.MethodCallHandler {
    companion object {
        // Nama jalur yang sama dengan kode Dart.
        const val CHANNEL = "geo_metric/file_saver"

        // Nomor permintaan ke pemilih berkas.
        private const val REQUEST = 7010
    }

    // Satu berkas yang menunggu tempat simpan.
    private class Item(val file: File, val mimeType: String)

    // Berkas yang belum ditanyakan. Android hanya bisa menanyakan satu per satu.
    private val queue = ArrayDeque<Item>()

    // Berkas yang sedang ditanyakan.
    private var current: Item? = null

    // Jumlah berkas yang sudah tersalin utuh.
    private var saved = 0

    // Penerima hasil di Dart. Null jika tidak ada permintaan.
    private var pending: MethodChannel.Result? = null

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method != "save") return result.notImplemented()
        // Permintaan kedua ditolak sampai yang pertama selesai.
        if (pending != null) return result.error("busy", null, null)
        val items = call.arguments<List<Map<String, String>>>().orEmpty().map {
            Item(File(it.getValue("path")), it.getValue("mimeType"))
        }
        // Hanya berkas ekspor milik aplikasi yang boleh disalin keluar.
        val folder = File(activity.cacheDir, "exports").canonicalFile
        if (items.any { !it.file.canonicalFile.startsWith(folder) }) {
            return result.error("invalid", null, null)
        }
        queue.clear()
        queue.addAll(items)
        saved = 0
        pending = result
        askNext()
    }

    // Menanyakan tempat untuk berkas berikutnya, atau menyelesaikan.
    private fun askNext() {
        val item = queue.removeFirstOrNull() ?: return finish()
        current = item
        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType(item.mimeType)
            .putExtra(Intent.EXTRA_TITLE, item.file.name)
        try {
            activity.startActivityForResult(intent, REQUEST)
        } catch (_: ActivityNotFoundException) {
            fail()
        }
    }

    // Menerima jawaban pemilih. True jika jawabannya milik kelas ini.
    fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != REQUEST) return false
        val item = current ?: return true
        val target = data?.data
        if (resultCode != Activity.RESULT_OK || target == null) {
            // Membatalkan satu berkas menghentikan sisanya.
            finish()
            return true
        }
        // Penyalinan bisa lama, jadi tidak di utas tampilan.
        thread {
            val isCopied = copy(item.file, target)
            activity.runOnUiThread {
                if (isCopied) {
                    saved++
                    askNext()
                } else {
                    fail()
                }
            }
        }
        return true
    }

    // Menyalin satu berkas. Berkas setengah jadi dihapus lagi.
    private fun copy(file: File, target: Uri): Boolean {
        val resolver = activity.contentResolver
        try {
            val output = resolver.openOutputStream(target) ?: throw IOException()
            output.use { file.inputStream().use { input -> input.copyTo(it) } }
            return true
        } catch (_: Exception) {
            try {
                DocumentsContract.deleteDocument(resolver, target)
            } catch (_: Exception) {
                // Penyedia berkas tertentu tidak mendukung penghapusan.
            }
            return false
        }
    }

    // Mengirim jumlah berkas tersimpan ke Dart.
    private fun finish() {
        val result = pending
        pending = null
        current = null
        queue.clear()
        result?.success(saved)
    }

    // Berkas yang sudah tersalin tetap dilaporkan sebagai hasil sebagian.
    private fun fail() {
        if (saved > 0) return finish()
        val result = pending
        pending = null
        current = null
        queue.clear()
        result?.error("failed", null, null)
    }
}
