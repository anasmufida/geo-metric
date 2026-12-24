import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/database_connection.dart';
import '../platform/camera/camera_source.dart';
import '../platform/camera/flutter_camera_source.dart';
import '../platform/location/geolocator_location_source.dart';
import '../platform/location/location_source.dart';
import '../platform/photo_image/canvas_photo_stamper.dart';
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

// Pencetak keterangan ke piksel foto.
final photoStamperProvider = Provider<PhotoStamper>(
  (ref) => const CanvasPhotoStamper(),
);

// Berkas foto di folder data yang sama dengan database.
final photoStorageProvider = Provider<PhotoStorage>(
  (ref) => FilePhotoStorage(locateDataFolder),
);
