// Jarak antar elemen. Angka di nama sama dengan nilainya.
abstract final class AppSpacing {
  // Jarak judul ke keterangan di bawahnya.
  static const s4 = 4.0;
  // Jarak ikon ke teks.
  static const s8 = 8.0;
  // Jarak antar isi di dalam kartu.
  static const s12 = 12.0;
  // Jarak isi ke tepi layar, kartu, dan sheet.
  static const s16 = 16.0;
  // Jarak atas isi sheet.
  static const s20 = 20.0;
  // Jarak atas halaman.
  static const s24 = 24.0;
  // Jarak antar bagian halaman.
  static const s32 = 32.0;
  // Jarak paling longgar.
  static const s40 = 40.0;
}

// Kelengkungan sudut, dinamai menurut pemakaiannya.
abstract final class AppRadius {
  // Foto kecil dan kotak ikon.
  static const thumbnail = 12.0;
  // Kartu kecil, misalnya kartu informasi dan pesan status.
  static const cardSmall = 20.0;
  // Kartu biasa.
  static const card = 24.0;
  // Sheet yang mengambang di bawah layar.
  static const sheet = 28.0;
  // Bingkai peta.
  static const map = 36.0;
  // Peta selebar layar di halaman Peta.
  static const mapPage = 28.0;
  // Panel di bawah peta.
  static const panel = 36.0;
  // Bentuk kapsul untuk tombol, input, chip, dan tab.
  static const pill = 100.0;
}

// Ukuran komponen yang dipakai berulang.
abstract final class AppSizes {
  // Ukuran terlihat tombol teks dan tombol bulat.
  // Area sentuhnya dilebarkan menjadi 48 oleh Flutter.
  static const touchTarget = 44.0;
  // Tinggi kolom input dan tab.
  static const field = 48.0;
  // Tinggi tombol utama.
  static const button = 54.0;
  // Tinggi chip.
  static const chip = 36.0;
  // Tinggi navigasi bawah.
  static const navBar = 58.0;
  // Garis tengah satu tab di navigasi bawah.
  static const navTab = 54.0;
  // Sisi foto kecil di daftar.
  static const thumbnail = 52.0;
  // Ikon di dalam input dan baris.
  static const iconSmall = 16.0;
  // Ikon di dalam tombol.
  static const iconMedium = 20.0;
  // Ikon di dalam tombol bulat.
  static const iconButton = 22.0;
  // Ikon navigasi.
  static const iconLarge = 24.0;
  // Ikon dua tingkat kepekatan di kartu.
  static const iconFeature = 32.0;
}
