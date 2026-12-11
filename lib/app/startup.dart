// Bentuk satu pekerjaan awal: fungsi async tanpa hasil.
typedef StartupStep = Future<void> Function();

// Daftar pekerjaan di balik splash, dijalankan berurutan dari atas.
// Masih kosong. Nanti diisi: buka database, baca data, baca status izin.
const List<StartupStep> startupSteps = [];
