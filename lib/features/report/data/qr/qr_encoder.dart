import 'package:qr/qr.dart';

import '../../domain/models/qr_matrix.dart';

// Menyusun kode QR di HP. Versinya dipilih yang terkecil yang masih muat.
// Tingkat koreksi M tetap terbaca saat sekitar 15 persen kodenya rusak.
QrMatrix encodeQr(String data) {
  try {
    final image = QrImage(
      QrCode.fromData(data: data, errorCorrectLevel: QrErrorCorrectLevel.M),
    );
    return QrMatrix(
      data: data,
      rows: [
        for (var row = 0; row < image.moduleCount; row++)
          [
            for (var column = 0; column < image.moduleCount; column++)
              image.isDark(row, column),
          ],
      ],
    );
  } on InputTooLongException {
    throw const QrTooLong();
  }
}
