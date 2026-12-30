package com.example.geo_metric

import android.content.Intent
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// Layar Android tempat Flutter ditampilkan.
class MainActivity : FlutterActivity() {
    // Penyalin berkas ekspor ke folder pilihan pengguna.
    private val fileSaver by lazy { FileSaver(this) }

    // Pembaca arah HP. Sensornya mati sampai Dart memintanya.
    private val orientation by lazy { OrientationFeed(this) }

    // Dipanggil saat layar dibuat.
    override fun onCreate(savedInstanceState: Bundle?) {
        // Splash bawaan sistem hanya ada di Android 12 ke atas.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            // Lepas splash tanpa animasi, supaya logo tidak berkedip.
            splashScreen.setOnExitAnimationListener { view -> view.remove() }
        }
        // Lanjutkan persiapan bawaan Flutter.
        super.onCreate(savedInstanceState)
    }

    // Menghubungkan penyalin berkas dan pembaca arah ke Dart.
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, FileSaver.CHANNEL)
            .setMethodCallHandler(fileSaver)
        orientation.attach(flutterEngine.dartExecutor.binaryMessenger)
    }

    // Sensor tidak boleh tertinggal menyala setelah layar dibuang.
    override fun onDestroy() {
        orientation.stop()
        super.onDestroy()
    }

    // Meneruskan jawaban pemilih folder.
    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (!fileSaver.onActivityResult(requestCode, resultCode, data)) {
            super.onActivityResult(requestCode, resultCode, data)
        }
    }
}
