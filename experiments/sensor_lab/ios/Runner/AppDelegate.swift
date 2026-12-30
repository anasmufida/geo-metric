import CoreLocation
import CoreMotion
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "SensorFeed") {
      SensorFeed.register(with: registrar)
    }
  }
}

// Mengirim data Core Motion dan Core Location ke Dart.
class SensorFeed: NSObject, FlutterPlugin, FlutterStreamHandler, CLLocationManagerDelegate {
  private let motion = CMMotionManager()
  private let location = CLLocationManager()

  // Penerima di Dart. Kosong berarti sensor mati.
  private var sink: FlutterEventSink?

  // Percepatan gravitasi baku. Core Motion memakai satuan g.
  private let g = 9.80665

  static func register(with registrar: FlutterPluginRegistrar) {
    let feed = SensorFeed()
    FlutterEventChannel(name: "sensor_lab/events", binaryMessenger: registrar.messenger())
      .setStreamHandler(feed)
    registrar.addMethodCallDelegate(
      feed,
      channel: FlutterMethodChannel(
        name: "sensor_lab/info", binaryMessenger: registrar.messenger()))
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "device":
      result(describe())
    case "clock":
      // Dasar waktunya sama dengan CMLogItem: detik sejak HP menyala.
      result(nanos(ProcessInfo.processInfo.systemUptime))
    case "declination":
      result(declination())
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  // Model HP dan sensor yang dimilikinya.
  private func describe() -> [String: Any] {
    var info = utsname()
    uname(&info)
    let model = withUnsafePointer(to: &info.machine) {
      $0.withMemoryRebound(to: CChar.self, capacity: 1) { String(cString: $0) }
    }
    let magnetic = CMMotionManager.availableAttitudeReferenceFrames()
      .contains(.xMagneticNorthZVertical)
    return [
      "model": model,
      "os": "iOS \(UIDevice.current.systemVersion)",
      "frame": "utara magnetik, barat, atas",
      "sensors": [
        "device motion: \(motion.isDeviceMotionAvailable ? "ada" : "tidak ada")",
        "acuan utara magnetik: \(magnetic ? "ada" : "tidak ada")",
        "gyro: \(motion.isGyroAvailable ? "ada" : "tidak ada")",
        "magnetometer: \(motion.isMagnetometerAvailable ? "ada" : "tidak ada")",
        "heading: \(CLLocationManager.headingAvailable() ? "ada" : "tidak ada")",
      ],
    ]
  }

  // Selisih dua arah milik iOS. Kosong jika salah satunya tidak sah.
  private func declination() -> Double? {
    guard let heading = location.heading,
      heading.trueHeading >= 0, heading.headingAccuracy >= 0
    else { return nil }
    let gap = heading.trueHeading - heading.magneticHeading
    return (gap + 540).truncatingRemainder(dividingBy: 360) - 180
  }

  func onListen(withArguments arguments: Any?, eventSink: @escaping FlutterEventSink)
    -> FlutterError?
  {
    sink = eventSink
    location.delegate = self
    // Arah sebenarnya butuh lokasi yang ikut menyala.
    location.startUpdatingLocation()
    location.startUpdatingHeading()
    guard motion.isDeviceMotionAvailable,
      CMMotionManager.availableAttitudeReferenceFrames().contains(.xMagneticNorthZVertical)
    else {
      eventSink(["kind": "missing", "name": "attitude"])
      return nil
    }
    motion.deviceMotionUpdateInterval = 0.02
    motion.startDeviceMotionUpdates(using: .xMagneticNorthZVertical, to: .main) {
      [weak self] data, error in
      guard let self, let sink = self.sink else { return }
      guard let data else {
        sink(["kind": "missing", "name": "attitude"])
        return
      }
      self.send(data, to: sink)
    }
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    motion.stopDeviceMotionUpdates()
    location.stopUpdatingHeading()
    location.stopUpdatingLocation()
    sink = nil
    return nil
  }

  // Pecah satu paket Core Motion menjadi empat bacaan.
  private func send(_ data: CMDeviceMotion, to sink: FlutterEventSink) {
    let time = nanos(data.timestamp)
    let status = Int(data.magneticField.accuracy.rawValue)
    let q = data.attitude.quaternion
    let a = data.gravity
    let u = data.userAcceleration
    let w = data.rotationRate
    let m = data.magneticField.field
    sink(["kind": "attitude", "t": time, "v": [q.x, q.y, q.z, q.w], "status": status])
    // Tanda dibalik supaya sama dengan Android: layar ke atas berarti +9,8.
    let force = [-(a.x + u.x) * g, -(a.y + u.y) * g, -(a.z + u.z) * g]
    sink(["kind": "accel", "t": time, "v": force, "status": status])
    sink(["kind": "gyro", "t": time, "v": [w.x, w.y, w.z], "status": status])
    sink(["kind": "mag", "t": time, "v": [m.x, m.y, m.z], "status": status])
  }

  // Akurasi arah dalam derajat hanya tersedia dari Core Location.
  func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
    sink?(["kind": "heading", "v": [newHeading.headingAccuracy]])
  }

  // Izinkan iOS menampilkan ajakan kalibrasi.
  func locationManagerShouldDisplayHeadingCalibration(_ manager: CLLocationManager) -> Bool {
    true
  }

  private func nanos(_ seconds: TimeInterval) -> Int64 { Int64((seconds * 1e9).rounded()) }
}
