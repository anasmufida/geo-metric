// Nama bulan yang dipendekkan.
const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

// Tulisan tanggal menurut jam HP, misalnya "28 Des 2026, 14.30".
String dateText(DateTime time) {
  final local = time.toLocal();
  String two(int value) => value.toString().padLeft(2, '0');
  return '${local.day} ${_months[local.month - 1]} ${local.year}, '
      '${two(local.hour)}.${two(local.minute)}';
}

// Tulisan tanggal beserta zona waktunya, misalnya "28 Des 2026, 14.30 WIB".
String zonedDateText(DateTime time) =>
    '${dateText(time)} ${_zoneText(time.toLocal().timeZoneOffset)}';

// Sebutan zona waktu Indonesia, atau selisihnya dari UTC di tempat lain.
String _zoneText(Duration offset) => switch (offset.inMinutes) {
  420 => 'WIB',
  480 => 'WITA',
  540 => 'WIT',
  0 => 'UTC',
  final minutes =>
    'UTC${minutes < 0 ? '-' : '+'}${minutes.abs() ~/ 60}'
        '${minutes % 60 == 0 ? '' : '.${minutes.abs() % 60}'}',
};
