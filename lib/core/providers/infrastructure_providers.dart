import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/database_connection.dart';
import '../platform/camera/camera_source.dart';
import '../platform/camera/flutter_camera_source.dart';
import '../platform/export_storage/export_storage.dart';
import '../platform/export_storage/file_export_storage.dart';
import '../platform/file_handoff/file_handoff.dart';
import '../platform/file_handoff/native_file_handoff.dart';
import '../platform/location/geolocator_location_source.dart';
import '../platform/location/location_source.dart';
import '../platform/orientation/orientation_source.dart';
import '../platform/orientation/platform_orientation_source.dart';
import '../platform/photo_image/canvas_photo_stamper.dart';
import '../platform/photo_image/engine_photo_resizer.dart';
import '../platform/photo_image/photo_resizer.dart';
import '../platform/photo_image/photo_stamper.dart';
import '../platform/photo_storage/file_photo_storage.dart';
import '../platform/photo_storage/photo_storage.dart';

// Pengambil lokasi untuk seluruh aplikasi. Diganti tiruan saat tes.
final locationSourceProvider = Provider<LocationSource>(
  (ref) => const GeolocatorLocationSource(),
);

// Kamera belakang. Tidak menyala sampai layar kamera memintanya.
final cameraSourceProvider = Provider<CameraSource>(
  (ref) => const FlutterCameraSource(),
);

// Pembaca arah HP. Sensornya hanya menyala selama aliran didengarkan.
final orientationSourceProvider = Provider<OrientationSource>(
  (ref) => const PlatformOrientationSource(),
);

// Pencetak keterangan ke piksel foto.
final photoStamperProvider = Provider<PhotoStamper>(
  (ref) => const CanvasPhotoStamper(),
);

// Pembuat salinan kecil foto untuk laporan.
final photoResizerProvider = Provider<PhotoResizer>(
  (ref) => const EnginePhotoResizer(),
);

// Berkas ekspor di folder cache.
final exportStorageProvider = Provider<ExportStorage>(
  (ref) => FileExportStorage(locateExportRoot),
);

// Lembar berbagi dan pemilih folder milik sistem.
final fileHandoffProvider = Provider<FileHandoff>(
  (ref) => const NativeFileHandoff(),
);

// Berkas foto di folder data yang sama dengan database.
final photoStorageProvider = Provider<PhotoStorage>(
  (ref) => FilePhotoStorage(locateDataFolder),
);
