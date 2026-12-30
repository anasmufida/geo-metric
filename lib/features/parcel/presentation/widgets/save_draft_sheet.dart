import 'package:flutter/widgets.dart';

import '../../domain/models/draft_check.dart';
import '../../domain/models/new_parcel.dart';
import '../../domain/models/parcel_method.dart';
import '../../domain/models/polygon_draft.dart';
import '../../domain/repositories/parcel_repository.dart';
import '../draft_text.dart';
import 'parcel_name_sheet.dart';

// Meminta nama, lalu menyimpan draf yang sedang ditinjau.
// Hasilnya true hanya jika database sudah selesai menyimpan.
Future<bool> showSaveDraftSheet(
  BuildContext context, {
  required ParcelRepository repository,
  // Tetap sama saat penyimpanan diulang, supaya bidang tidak ganda.
  required String parcelId,
  required ParcelMethod method,
  required PolygonDraft draft,
  required DraftMeasured measured,
  // Identitas foto dokumentasi yang dipilih pengguna.
  required Set<String> documentation,
}) => showParcelNameSheet(
  context,
  title: 'Simpan bidang',
  description:
      'Luas ${areaText(measured.area)} (${hectareText(measured.area)}), '
      'keliling ${lengthText(measured.perimeter)}.',
  submitLabel: 'Simpan bidang',
  onSubmit: (name) => repository.save(
    NewParcel(
      id: parcelId,
      name: name,
      method: method,
      corners: draft.corners,
      documentation: documentation,
    ),
  ),
);
