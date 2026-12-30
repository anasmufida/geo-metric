import 'package:flutter/widgets.dart';

import '../../../../shared/widgets/sheets/name_sheet.dart';
import '../../domain/models/new_parcel.dart';
import '../../domain/models/parcel_failure.dart';
import '../parcel_text.dart';

// Meminta nama bidang, dipakai saat menyimpan dan mengubah nama.
// Hasilnya true hanya jika sudah tersimpan.
Future<bool> showParcelNameSheet(
  BuildContext context, {
  required String title,
  required String description,
  required String submitLabel,
  // Penyimpanan yang ditunggu. Gagal dengan ParcelFailure.
  required Future<void> Function(String name) onSubmit,
  String initialName = '',
}) => NameSheet.show(
  context,
  title: title,
  description: description,
  fieldLabel: 'Nama bidang',
  submitLabel: submitLabel,
  initialName: initialName,
  onSubmit: (name) async {
    try {
      await onSubmit(NewParcel.checkName(name));
      return null;
    } on ParcelFailure catch (failure) {
      return (
        message: parcelFailureText(failure),
        isInput: failure == ParcelFailure.emptyName,
      );
    }
  },
);
