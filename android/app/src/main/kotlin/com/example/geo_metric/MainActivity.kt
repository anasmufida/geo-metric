package com.example.geo_metric

import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

// Layar Android tempat Flutter ditampilkan.
class MainActivity : FlutterActivity() {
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
}
