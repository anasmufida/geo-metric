package com.example.geo_metric

import android.content.Context
import android.hardware.GeomagneticField
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.os.SystemClock
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

// Mengirim orientasi gabungan Android ke Dart selama ada yang mendengarkan.
class OrientationFeed(context: Context) :
    SensorEventListener,
    EventChannel.StreamHandler,
    MethodChannel.MethodCallHandler {

    private val manager = context.getSystemService(Context.SENSOR_SERVICE) as SensorManager

    // Orientasi gabungan terhadap timur, utara magnetik, dan atas.
    private val attitude = manager.getDefaultSensor(Sensor.TYPE_ROTATION_VECTOR)

    // Kompas. Tanpa ini, orientasi gabungan tidak punya acuan utara.
    private val compass = manager.getDefaultSensor(Sensor.TYPE_MAGNETIC_FIELD)

    // Penerima di Dart. Kosong berarti sensor mati.
    private var sink: EventChannel.EventSink? = null

    // Mutu terakhir kedua sensor. Kosong jika belum pernah dilaporkan.
    private var attitudeStatus: Int? = null
    private var compassStatus: Int? = null

    // Menghubungkan kedua jalur ke Dart.
    fun attach(messenger: BinaryMessenger) {
        EventChannel(messenger, "geo_metric/orientation").setStreamHandler(this)
        MethodChannel(messenger, "geo_metric/orientation_info").setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "support" -> result.success(
                when {
                    compass == null -> "noCompass"
                    attitude == null -> "noOrientation"
                    else -> "ready"
                },
            )
            "declination" -> {
                val (latitude, longitude) = call.arguments<List<Double>>()!!
                // Pengaruh ketinggian di Indonesia jauh di bawah galat kompas.
                val field = GeomagneticField(
                    latitude.toFloat(),
                    longitude.toFloat(),
                    0f,
                    System.currentTimeMillis(),
                )
                result.success(field.declination.toDouble())
            }
            else -> result.notImplemented()
        }
    }

    // Menyalakan sensor. Pendengar lama dilepas supaya tidak pernah ganda.
    override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
        stop()
        sink = events
        val isRunning = attitude != null &&
            manager.registerListener(this, attitude, SensorManager.SENSOR_DELAY_GAME)
        if (!isRunning) {
            events.error("unavailable", null, null)
            return
        }
        // Kompas hanya didengarkan untuk mengetahui mutunya.
        compass?.let { manager.registerListener(this, it, SensorManager.SENSOR_DELAY_NORMAL) }
    }

    override fun onCancel(arguments: Any?) = stop()

    // Mematikan sensor dan melupakan keadaan lama.
    fun stop() {
        manager.unregisterListener(this)
        sink = null
        attitudeStatus = null
        compassStatus = null
    }

    override fun onSensorChanged(event: SensorEvent) {
        onAccuracyChanged(event.sensor, event.accuracy)
        if (event.sensor.type != Sensor.TYPE_ROTATION_VECTOR) return
        val quaternion = FloatArray(4)
        // Urutan hasil Android adalah w, x, y, z.
        SensorManager.getQuaternionFromVector(quaternion, event.values)
        val (w, x, y, z) = quaternion
        // HP tanpa kompas bisa mengirim nol di semua komponen. Android akan
        // melengkapinya menjadi w = 1, jadi keadaan ini dikirim apa adanya.
        val isEmpty = event.values.all { it == 0f }
        sink?.success(
            mapOf(
                "frame" to "eastNorthUp",
                "q" to if (isEmpty) List(4) { 0.0 }
                else listOf(x, y, z, w).map { it.toDouble() },
                "age" to (SystemClock.elapsedRealtimeNanos() - event.timestamp) / 1000,
                // Mutu yang paling buruk yang dipakai.
                "status" to listOfNotNull(attitudeStatus, compassStatus).minOrNull(),
                "error" to event.values.getOrNull(4)
                    ?.takeIf { it >= 0 }
                    ?.let { Math.toDegrees(it.toDouble()) },
            ),
        )
    }

    // Mencatat mutu terbaru setiap sensor.
    override fun onAccuracyChanged(sensor: Sensor, accuracy: Int) {
        when (sensor.type) {
            Sensor.TYPE_ROTATION_VECTOR -> attitudeStatus = accuracy
            Sensor.TYPE_MAGNETIC_FIELD -> compassStatus = accuracy
        }
    }
}
