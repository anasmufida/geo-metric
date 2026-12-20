import 'package:flutter/widgets.dart';

// Bayangan komponen.
abstract final class AppShadows {
  // Bayangan lembut untuk tombol dan label di atas peta.
  static const floating = [
    // Turun 7, melebar 22, kepekatan 5%.
    BoxShadow(color: Color(0x0D273044), offset: Offset(0, 7), blurRadius: 22),
  ];

  // Bayangan tipis untuk tab yang sedang aktif.
  static const activeTab = [
    // Turun 2, melebar 8, kepekatan 10%.
    BoxShadow(color: Color(0x1A273044), offset: Offset(0, 2), blurRadius: 8),
  ];
}

// Peralihan warna untuk latar.
abstract final class AppGradients {
  // Latar kartu, dari abu sangat muda di atas ke putih di bawah.
  static const card = LinearGradient(
    // Mulai dari sisi atas.
    begin: Alignment.topCenter,
    // Berakhir di sisi bawah.
    end: Alignment.bottomCenter,
    // Dua warna yang dicampur.
    colors: [Color(0xFFFBFBFB), Color(0xFFFFFFFF)],
  );

  // Latar halaman, miring dari kanan atas ke kiri bawah.
  static const screen = LinearGradient(
    // Titik mulai sedikit di luar tepi kanan.
    begin: Alignment(1.325, -0.629),
    // Titik akhir sedikit di luar tepi kiri.
    end: Alignment(-1.379, 0.654),
    // Warna yang sama dengan sheet.
    colors: _softColors,
  );

  // Latar sheet, lebih tegak karena sheet lebih pendek dari halaman.
  static const sheet = LinearGradient(
    // Titik mulai sedikit di atas tepi atas.
    begin: Alignment(0.277, -1.1),
    // Titik akhir sedikit di bawah tepi bawah.
    end: Alignment(-0.289, 1.145),
    // Warna yang sama dengan halaman.
    colors: _softColors,
  );

  // Latar navigasi bawah, isi halaman memudar ke putih di belakangnya.
  static const navFade = LinearGradient(
    // Mulai bening di sisi atas.
    begin: Alignment.topCenter,
    // Berakhir putih penuh di sisi bawah.
    end: Alignment.bottomCenter,
    // Bening, hampir penuh, lalu penuh.
    colors: [Color(0x00FFFFFF), Color(0xE6FFFFFF), Color(0xFFFFFFFF)],
    // Letak setiap warna dari atas ke bawah.
    stops: [0, 0.55, 1],
  );

  // Oranye muda, putih hangat, abu muda, lalu ungu muda.
  static const _softColors = [
    Color(0xFFFFE7D8),
    Color(0xFFFAF8F7),
    Color(0xFFF6F7F9),
    Color(0xFFF1EEFF),
  ];
}

// Lama dan irama gerakan.
abstract final class AppMotion {
  // Lama tombol mengecil saat ditekan.
  static const press = Duration(milliseconds: 100);
  // Pegas saat tombol dilepas. Rasio di bawah 1 membuatnya memantul sedikit.
  static final release = SpringDescription.withDampingRatio(
    // Berat benda yang ditarik pegas.
    mass: 1,
    // Kekuatan tarikan. Makin besar, makin cepat kembali.
    stiffness: 600,
    // Besar peredam. Makin kecil, makin terasa pantulannya.
    ratio: 0.45,
  );
  // Lama perpindahan tab aktif.
  static const move = Duration(milliseconds: 260);
  // Lama pergantian isi panel.
  static const dissolve = Duration(milliseconds: 160);
  // Lama sheet muncul.
  static const sheetOpen = Duration(milliseconds: 340);
  // Lama sheet menutup.
  static const sheetClose = Duration(milliseconds: 240);

  // Memeriksa apakah pengguna meminta gerakan dikurangi.
  static bool isReduced(BuildContext context) {
    // Android memakai pengaturan ini.
    return MediaQuery.disableAnimationsOf(context) ||
        // iOS memakai pengaturan yang terpisah.
        View.of(context).platformDispatcher.accessibilityFeatures.reduceMotion;
  }

  // Lama perpindahan, atau nol jika gerakan dikurangi.
  static Duration moveOf(BuildContext context) =>
      isReduced(context) ? Duration.zero : move;

  // Lama pergantian isi, atau nol jika gerakan dikurangi.
  static Duration dissolveOf(BuildContext context) =>
      isReduced(context) ? Duration.zero : dissolve;

  // Kekuatan buram halaman di belakang sheet.
  static const sheetBlur = 3.0;

  // Irama muncul: cepat di awal, lalu berhenti pelan.
  static const enter = Cubic(0.05, 0.7, 0.1, 1);
  // Irama menutup: pelan di awal, lalu makin cepat.
  static const exit = Cubic(0.3, 0, 0.8, 0.15);
}
