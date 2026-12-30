package com.example.sensor_lab

import android.hardware.GeomagneticField
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.os.Build
import android.os.SystemClock
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

// Mengirim data sensor Android ke Dart apa adanya.
class MainActivity : FlutterActivity(), SensorEventListener, EventChannel.StreamHandler {
    // Sensor yang dibaca beserta nama pendeknya di Dart.
    private val kinds = mapOf(
        Sensor.TYPE_ROTATION_VECTOR to "attitude",
        Sensor.TYPE_ACCELEROMETER to "accel",
        Sensor.TYPE_GYROSCOPE to "gyro",
        Sensor.TYPE_MAGNETIC_FIELD to "mag",
    )

    // Sensor pembanding yang hanya diperiksa keberadaannya.
    private val others = mapOf(
        Sensor.TYPE_GAME_ROTATION_VECTOR to "game rotation",
        Sensor.TYPE_GEOMAGNETIC_ROTATION_VECTOR to "geomagnetic rotation",
    )

    private val manager by lazy { getSystemService(SENSOR_SERVICE) as SensorManager }

    // Penerima di Dart. Kosong berarti sensor mati.
    private var sink: EventChannel.EventSink? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        EventChannel(messenger, "sensor_lab/events").setStreamHandler(this)
        MethodChannel(messenger, "sensor_lab/info").setMethodCallHandler { call, result ->
            when (call.method) {
                "device" -> result.success(describe())
                // Jam yang sama dengan waktu pada SensorEvent.
                "clock" -> result.success(SystemClock.elapsedRealtimeNanos())
                "declination" -> {
                    val at = call.arguments as List<*>
                    result.success(
                        GeomagneticField(
                            (at[0] as Double).toFloat(),
                            (at[1] as Double).toFloat(),
                            (at[2] as Double).toFloat(),
                            System.currentTimeMillis(),
                        ).declination.toDouble(),
                    )
                }
                else -> result.notImplemented()
            }
        }
    }

    // Model HP dan sensor yang dimilikinya.
    private fun describe(): Map<String, Any> = mapOf(
        "model" to "${Build.MANUFACTURER} ${Build.MODEL}",
        "os" to "Android ${Build.VERSION.RELEASE} (API ${Build.VERSION.SDK_INT})",
        "frame" to "timur, utara magnetik, atas",
        "sensors" to (kinds + others).map { (type, name) ->
            val sensor = manager.getDefaultSensor(type)
            if (sensor == null) "$name: tidak ada"
            else "$name: ${sensor.name}, ${sensor.vendor}, min ${sensor.minDelay} us"
        },
    )

    // Nyalakan semua sensor sekaligus.
    override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
        sink = events
        for ((type, name) in kinds) {
            val sensor = manager.getDefaultSensor(type)
            if (sensor == null) {
                events.success(mapOf("kind" to "missing", "name" to name))
            } else {
                manager.registerListener(this, sensor, SensorManager.SENSOR_DELAY_GAME)
            }
        }
    }

    override fun onCancel(arguments: Any?) {
        manager.unregisterListener(this)
        sink = null
    }

    override fun onDestroy() {
        manager.unregisterListener(this)
        super.onDestroy()
    }

    override fun onSensorChanged(event: SensorEvent) {
        sink?.success(
            mapOf(
                "kind" to kinds[event.sensor.type],
                "t" to event.timestamp,
                "v" to event.values.map { it.toDouble() },
                "status" to event.accuracy,
            ),
        )
    }

    // Status terbaru sudah ikut di setiap SensorEvent.
    override fun onAccuracyChanged(sensor: Sensor, accuracy: Int) = Unit
}
