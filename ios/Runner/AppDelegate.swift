import CoreLocation
import CoreMotion
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    // Hubungkan penyalin berkas ekspor milik aplikasi.
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "FileSaver") {
      FileSaver.register(with: registrar)
    }
    // Hubungkan pembaca arah HP. Sensornya mati sampai Dart memintanya.
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "OrientationFeed") {
      OrientationFeed.register(with: registrar)
    }
  }
}

// Menyalin berkas ekspor ke folder yang dipilih pengguna di aplikasi File.
class FileSaver: NSObject, FlutterPlugin, UIDocumentPickerDelegate {
  // Penerima hasil di Dart. Kosong jika tidak ada permintaan.
  private var pending: FlutterResult?

  // Pemberi layar tempat pemilih folder ditampilkan.
  private let registrar: FlutterPluginRegistrar

  init(registrar: FlutterPluginRegistrar) {
    self.registrar = registrar
  }

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "geo_metric/file_saver", binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(FileSaver(registrar: registrar), channel: channel)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard call.method == "save", let items = call.arguments as? [[String: String]] else {
      return result(FlutterMethodNotImplemented)
    }
    // Permintaan kedua ditolak sampai yang pertama selesai.
    guard pending == nil, var screen = registrar.viewController else {
      return result(FlutterError(code: "busy", message: nil, details: nil))
    }
    // Tampilkan di atas layar yang paling depan.
    while let front = screen.presentedViewController { screen = front }
    pending = result
    let picker = UIDocumentPickerViewController(
      forExporting: items.compactMap { $0["path"].map(URL.init(fileURLWithPath:)) },
      asCopy: true)
    picker.delegate = self
    screen.present(picker, animated: true)
  }

  func documentPicker(
    _ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]
  ) {
    finish(urls.count)
  }

  func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
    finish(0)
  }

  // Mengirim jumlah berkas tersimpan ke Dart.
  private func finish(_ count: Int) {
    pending?(count)
    pending = nil
  }
}

// Mengirim orientasi gabungan iOS ke Dart selama ada yang mendengarkan.
class OrientationFeed: NSObject, FlutterPlugin, FlutterStreamHandler, CLLocationManagerDelegate {
  private let motion = CMMotionManager()

  // Dibutuhkan untuk mutu kompas dan utara sebenarnya.
  private let location = CLLocationManager()

  // Penerima di Dart. Kosong berarti sensor mati.
  private var sink: FlutterEventSink?

  // Perkiraan galat arah terakhir dalam derajat. Kosong jika tidak sah.
  private var headingError: Double?

  static func register(with registrar: FlutterPluginRegistrar) {
    let feed = OrientationFeed()
    FlutterEventChannel(
      name: "geo_metric/orientation", binaryMessenger: registrar.messenger()
    ).setStreamHandler(feed)
    registrar.addMethodCallDelegate(
      feed,
      channel: FlutterMethodChannel(
        name: "geo_metric/orientation_info", binaryMessenger: registrar.messenger()))
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "support": result(support())
    case "declination": result(declination())
    default: result(FlutterMethodNotImplemented)
    }
  }

  // Memeriksa kompas dan kerangka acuan yang dipakai aplikasi.
  private func support() -> String {
    guard CLLocationManager.headingAvailable() else { return "noCompass" }
    let frames = CMMotionManager.availableAttitudeReferenceFrames()
    return motion.isDeviceMotionAvailable && frames.contains(.xMagneticNorthZVertical)
      ? "ready" : "noOrientation"
  }

  // Selisih dua arah milik iOS. Kosong jika salah satunya tidak sah.
  private func declination() -> Double? {
    guard let heading = location.heading,
      heading.trueHeading >= 0, heading.headingAccuracy >= 0
    else { return nil }
    let gap = heading.trueHeading - heading.magneticHeading
    return (gap + 540).truncatingRemainder(dividingBy: 360) - 180
  }

  // Menyalakan sensor. Pembacaan lama dihentikan supaya tidak pernah ganda.
  func onListen(withArguments arguments: Any?, eventSink: @escaping FlutterEventSink)
    -> FlutterError?
  {
    stop()
    guard support() == "ready" else {
      return FlutterError(code: "unavailable", message: nil, details: nil)
    }
    sink = eventSink
    location.delegate = self
    // Utara sebenarnya butuh lokasi yang ikut menyala. Izinnya tidak diminta
    // di sini, karena layar kamera sudah memintanya untuk GPS.
    location.startUpdatingLocation()
    location.startUpdatingHeading()
    motion.deviceMotionUpdateInterval = 0.02
    motion.startDeviceMotionUpdates(using: .xMagneticNorthZVertical, to: .main) {
      [weak self] data, error in
      guard let self, let sink = self.sink else { return }
      if let data {
        self.send(data, to: sink)
      } else if error != nil {
        sink(FlutterError(code: "unavailable", message: nil, details: nil))
      }
    }
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    stop()
    return nil
  }

  // Mematikan semua sensor dan melupakan keadaan lama.
  private func stop() {
    motion.stopDeviceMotionUpdates()
    location.stopUpdatingHeading()
    location.stopUpdatingLocation()
    location.delegate = nil
    sink = nil
    headingError = nil
  }

  // Menyusun satu bacaan dalam kerangka utara, barat, atas.
  private func send(_ data: CMDeviceMotion, to sink: FlutterEventSink) {
    let q = data.attitude.quaternion
    let age = ProcessInfo.processInfo.systemUptime - data.timestamp
    var event: [String: Any] = [
      "frame": "northWestUp",
      "q": [q.x, q.y, q.z, q.w],
      "age": Int((age * 1e6).rounded()),
      // Core Motion memakai -1 sampai 2, sedangkan Dart memakai 0 sampai 3.
      "status": Int(data.magneticField.accuracy.rawValue) + 1,
    ]
    if let headingError { event["error"] = headingError }
    sink(event)
  }

  // Galat arah dalam derajat hanya tersedia dari Core Location.
  func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
    headingError = newHeading.headingAccuracy >= 0 ? newHeading.headingAccuracy : nil
  }

  // Kegagalan lokasi ditangani jalur GPS, bukan di sini.
  func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {}

  // Izinkan iOS menampilkan ajakan kalibrasi.
  func locationManagerShouldDisplayHeadingCalibration(_ manager: CLLocationManager) -> Bool {
    true
  }
}
