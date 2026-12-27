// Bentuk satu pekerjaan awal: fungsi async tanpa hasil.
typedef StartupStep = Future<void> Function();

// Daftar pekerjaan di balik splash, dijalankan berurutan dari atas.
// Masih kosong. Database dibuka sendiri saat pertama kali dibaca halaman.
const List<StartupStep> startupSteps = [];
