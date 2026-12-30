import 'package:geo_metric/features/geotag/domain/models/device_fix.dart';
import 'package:geo_metric/features/geotag/domain/models/aim_reading.dart';
import 'package:geo_metric/features/geotag/domain/models/new_photo.dart';
import 'package:geo_metric/features/geotag/domain/models/offset_assessment.dart';

// Waktu contoh yang tetap.
final sampleTime = DateTime.utc(2026, 12, 29, 1, 12);

// Identitas 32 huruf dari satu angka.
String photoId(int number) => number.toRadixString(16).padLeft(32, '0');

// Posisi buatan, bukan hasil pengukuran.
DeviceFix deviceFix({
  double latitude = -7.700723123456,
  double longitude = 110.351088654321,
  double accuracy = 3.4,
  DateTime? at,
}) => DeviceFix.tryParse(
  latitude: latitude,
  longitude: longitude,
  accuracy: accuracy,
  measuredAt: at ?? sampleTime.subtract(const Duration(milliseconds: 800)),
  receivedAt: at ?? sampleTime,
  source: FixSource.stream,
)!;

// Foto contoh yang siap disimpan.
NewPhoto newPhoto(int number, {DeviceFix? fix}) => NewPhoto(
  id: photoId(number),
  fix: fix ?? deviceFix(),
  capturedAt: sampleTime.add(Duration(minutes: number)),
);

// Foto estimasi contoh: tinggi 1,5 m, sudut 30 derajat, arah timur.
NewPhoto newEstimate(int number, {DeviceFix? fix, double? headingError}) {
  final device = fix ?? deviceFix();
  final assessment = OffsetAssessment.of(
    fix: device,
    isApproximate: false,
    aim: AimReading(
      depression: 30,
      magneticHeading: 89.2,
      declination: 0.8,
      quality: CompassQuality.high,
      headingError: headingError,
      measuredAt: sampleTime,
      isStable: true,
    ),
    height: 1.5,
    isHeightChecked: true,
    now: sampleTime,
  );
  return NewPhoto(
    id: photoId(number),
    fix: device,
    capturedAt: sampleTime.add(Duration(minutes: number)),
    estimate: (target: assessment.target!, offset: assessment.offset!),
  );
}

// Gambar contoh. Isinya bukan JPEG karena tidak pernah dibaca.
const sampleImage = PhotoImage(bytes: [1, 2, 3], width: 1920, height: 2560);
