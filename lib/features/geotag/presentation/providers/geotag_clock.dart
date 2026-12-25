import 'package:flutter_riverpod/flutter_riverpod.dart';

// Pembaca waktu untuk sesi kamera. Diganti jam tiruan saat tes.
final geotagClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);
