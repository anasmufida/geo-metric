import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/constants/app_icons.dart';
import 'package:geo_metric/shared/widgets/sheets/app_bottom_sheet.dart';
import 'package:geo_metric/shared/widgets/buttons/app_button.dart';
import 'package:geo_metric/shared/widgets/icons/app_icon.dart';
import 'package:geo_metric/shared/widgets/inputs/app_text_field.dart';
import 'package:geo_metric/shared/widgets/navigation/floating_nav_bar.dart';

import '../widget_tester_helper.dart';

// Letak permukaan sheet yang terlihat.
Rect surface(WidgetTester tester) => tester.getRect(
  find
      .descendant(
        of: find.byType(AppBottomSheet),
        matching: find.byType(Container),
      )
      .first,
);

// Sheet contoh dengan dua tombol.
Widget sheet(BuildContext context, {Widget? child}) => AppBottomSheet(
  title: 'Simpan bidang',
  description: 'Luas 4.800 m²',
  primaryAction: AppButton(
    label: 'Simpan',
    onPressed: () => AppBottomSheet.close(context, 'disimpan'),
  ),
  secondaryAction: AppButton(
    label: 'Batal',
    variant: AppButtonVariant.text,
    onPressed: () => AppBottomSheet.close(context),
  ),
  child: child,
);

// Tempat semua tes dijalankan.
void main() {
  // Tes ukuran.
  testWidgets('letak dan tinggi sesuai rancangan', (tester) async {
    tester.setScreen(const Size(390, 844));
    await tester.openSheet(
      (context) => AppBottomSheet.show<void>(context: context, builder: sheet),
    );
    // Jarak 16 dari sisi kiri, kanan, dan bawah.
    final box = surface(tester);
    expect((box.left, box.right, box.bottom), (16, 374, 828));
    // Judul 23, penjelasan 21, tombol 54 dan 44, lalu semua jaraknya.
    expect(box.height, closeTo(20 + 23 + 16 + 21 + 16 + 54 + 4 + 44 + 10, 0.1));
    expect(tester.takeException(), isNull);
  });

  // Tes hasil sheet.
  testWidgets('mengembalikan hasil sesuai tipe', (tester) async {
    String? result;
    await tester.openSheet(
      (context) async => result = await AppBottomSheet.show<String>(
        context: context,
        builder: sheet,
      ),
    );
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(result, 'disimpan');
    expect(find.byType(AppBottomSheet), findsNothing);
  });

  // Tes semua cara menutup.
  testWidgets('area gelap, tarikan, dan tombol kembali menutup sheet', (
    tester,
  ) async {
    // Setiap cara dicoba dari sheet yang baru dibuka.
    final ways = <Future<void> Function()>[
      () => tester.tapAt(const Offset(200, 20)),
      () =>
          tester.fling(find.text('Simpan bidang'), const Offset(0, 300), 1500),
      () async => tester.binding.handlePopRoute(),
    ];
    for (final way in ways) {
      var result = 'belum';
      await tester.openSheet(
        (context) async => result =
            await AppBottomSheet.show<String>(
              context: context,
              builder: sheet,
            ) ??
            'kosong',
      );
      await way();
      await tester.pumpAndSettle();
      expect(find.byType(AppBottomSheet), findsNothing);
      expect(result, 'kosong');
    }
  });

  // Tes sheet yang dikunci.
  testWidgets('sheet terkunci hanya tertutup lewat tombolnya', (tester) async {
    await tester.openSheet(
      (context) => AppBottomSheet.show<void>(
        context: context,
        isDismissible: false,
        builder: sheet,
      ),
    );
    await tester.tapAt(const Offset(200, 20));
    await tester.fling(find.text('Simpan bidang'), const Offset(0, 300), 1500);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(AppBottomSheet), findsOneWidget);
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(find.byType(AppBottomSheet), findsNothing);
  });

  // Tes tekanan ganda.
  testWidgets('menutup dua kali tidak menutup halaman di bawahnya', (
    tester,
  ) async {
    await tester.openSheet(
      (context) => AppBottomSheet.show<void>(context: context, builder: sheet),
    );
    final context = tester.element(find.text('Batal'));
    AppBottomSheet.close(context);
    AppBottomSheet.close(context);
    await tester.pumpAndSettle();
    expect(find.text('Buka'), findsOneWidget);
  });

  // Tes isi panjang.
  testWidgets('isi panjang digulir dan tombol tetap terlihat', (tester) async {
    tester.setScreen(const Size(390, 844));
    await tester.openSheet(
      (context) => AppBottomSheet.show<void>(
        context: context,
        builder: (context) => sheet(
          context,
          child: Column(
            children: [
              for (var i = 0; i < 40; i++)
                SizedBox(height: 40, child: Text('Baris $i')),
            ],
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    // Sheet tidak melewati atas layar.
    expect(surface(tester).top, greaterThanOrEqualTo(16));
    expect(find.text('Simpan').hitTestable(), findsOneWidget);
    // Gulir sampai baris terakhir terlihat.
    final button = tester.getRect(find.text('Simpan'));
    await tester.scrollUntilVisible(
      find.text('Baris 39'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Baris 39').hitTestable(), findsOneWidget);
    expect(tester.getRect(find.text('Simpan')), button);
  });

  // Tes keyboard di layar kecil.
  testWidgets('keyboard tidak menutupi kolom dan tombol', (tester) async {
    tester.setScreen(const Size(320, 568));
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.openSheet(
      (context) => AppBottomSheet.show<void>(
        context: context,
        builder: (context) => sheet(
          context,
          child: AppTextField(
            controller: controller,
            label: 'Nama bidang',
            icon: AppIcons.penLinear,
          ),
        ),
      ),
    );
    await tester.tap(find.byType(TextField));
    // Tiru keyboard setinggi 260.
    tester.view.viewInsets = const FakeViewPadding(bottom: 260);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    const keyboardTop = 568.0 - 260;
    expect(surface(tester).bottom, keyboardTop - 16);
    expect(find.byType(TextField).hitTestable(), findsOneWidget);
    expect(tester.getRect(find.text('Batal')).bottom, lessThan(keyboardTop));
    // Isi yang diketik tetap masuk.
    await tester.enterText(find.byType(TextField), 'Kebun');
    expect(controller.text, 'Kebun');
  });

  // Tes ruang yang sangat pendek.
  testWidgets('layar mendatar dengan keyboard tidak meluber', (tester) async {
    tester.setScreen(const Size(667, 375));
    tester.view.viewInsets = const FakeViewPadding(bottom: 200);
    await tester.openSheet(
      (context) => AppBottomSheet.show<void>(
        context: context,
        builder: (context) =>
            sheet(context, child: const SizedBox(height: 100)),
      ),
    );
    expect(tester.takeException(), isNull);
    // Tombol dicapai dengan menggulir.
    await tester.ensureVisible(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(find.text('Batal').hitTestable(), findsOneWidget);
  });

  // Tes ruang aman HP.
  testWidgets('jarak bawah mengikuti ruang aman HP', (tester) async {
    tester.setScreen(const Size(390, 844));
    tester.view.padding = const FakeViewPadding(top: 59, bottom: 34);
    tester.view.viewPadding = const FakeViewPadding(top: 59, bottom: 34);
    await tester.openSheet(
      (context) => AppBottomSheet.show<void>(
        context: context,
        builder: (context) =>
            sheet(context, child: const SizedBox(height: 2000)),
      ),
    );
    final box = surface(tester);
    expect(box.bottom, 844 - 34);
    expect(box.top, greaterThanOrEqualTo(59));
  });

  // Tes gerakan.
  testWidgets('sheet naik halus, atau langsung tampil jika dikurangi', (
    tester,
  ) async {
    tester.setScreen(const Size(390, 844));
    void open(BuildContext context) =>
        AppBottomSheet.show<void>(context: context, builder: sheet);
    await tester.openSheet(open);
    final rest = surface(tester).top;
    // Tutup, lalu buka lagi untuk melihat tengah gerakan.
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buka'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));
    expect(surface(tester).top, greaterThan(rest));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    // Reduce Motion iOS membuat sheet langsung berada di tempatnya.
    tester.enableIosReduceMotion();
    await tester.tap(find.text('Buka'));
    await tester.pump();
    await tester.pump();
    expect(surface(tester).top, rest);
  });

  // Tes pembaca layar dan huruf besar.
  testWidgets('judul dikenali dan huruf besar tidak meluber', (tester) async {
    tester.setScreen(const Size(320, 568));
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final semantics = tester.ensureSemantics();
    await tester.openSheet(
      (context) => AppBottomSheet.show<void>(context: context, builder: sheet),
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getSemantics(find.text('Simpan bidang')),
      isSemantics(isHeader: true),
    );
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    semantics.dispose();
  });

  // Tes sheet yang dibuka dari dalam tab.
  testWidgets('sheet dari tab menutupi navigasi bawah', (tester) async {
    tester.setScreen(const Size(390, 844));
    final tabs = <int>[];
    // Letak tab Peta di layar.
    late Offset mapTab;
    // Setiap cara menutup beserta hasilnya.
    final ways = <(Future<void> Function(), String?)>[
      (() => tester.tap(find.text('Simpan')), 'disimpan'),
      (() => tester.tap(find.text('Batal')), null),
      (() => tester.tapAt(const Offset(200, 20)), null),
      (
        () => tester.fling(
          find.text('Simpan bidang'),
          const Offset(0, 300),
          1500,
        ),
        null,
      ),
      (() async => tester.binding.handlePopRoute(), null),
    ];
    for (final (close, expected) in ways) {
      String? result = 'belum';
      await tester.openSheetInTab(
        (context) async => result = await AppBottomSheet.show<String>(
          context: context,
          builder: sheet,
        ),
        onTabChanged: tabs.add,
      );
      mapTab = tester.getCenter(find.byType(AppIcon).last);
      // Sheet berada di dasar layar, bukan di atas navigasi.
      expect(surface(tester).bottom, 828);
      // Area gelap menutupi seluruh layar.
      expect(
        tester.getRect(find.byType(ModalBarrier).last),
        const Rect.fromLTWH(0, 0, 390, 844),
      );
      // Navigasi tidak bisa ditekan.
      expect(find.byType(FloatingNavBar).hitTestable(), findsNothing);
      await close();
      await tester.pumpAndSettle();
      expect(find.byType(AppBottomSheet), findsNothing);
      expect(result, expected);
      // Halaman di dalam tab tidak ikut tertutup.
      expect(find.text('Buka'), findsOneWidget);
    }
    expect(tabs, isEmpty);
    // Setelah sheet tertutup, navigasi berfungsi lagi.
    await tester.tapAt(mapTab);
    expect(tabs, [1]);
  });

  // Kelompok tes menutup sheet setelah proses yang ditunggu.
  group('menutup setelah proses async', () {
    // Hasil yang diterima pembuka sheet.
    late List<String?> results;
    // Context milik setiap sheet yang pernah dibuka.
    late List<BuildContext> sheets;
    setUp(() {
      results = [];
      sheets = [];
    });

    // Membuka sheet dan mencatat hasilnya.
    Future<void> open(BuildContext context) async {
      final result = await AppBottomSheet.show<String>(
        context: context,
        builder: (context) {
          if (!sheets.contains(context)) sheets.add(context);
          return sheet(context);
        },
      );
      results.add(result);
    }

    // Menunggu proses, lalu menutup sheet dengan hasilnya.
    Future<void> closeAfter(Completer<String> work, BuildContext context) =>
        // Context sengaja dipakai setelah menunggu untuk menguji penjaganya.
        work.future.then((value) {
          AppBottomSheet.close(context, value);
        });

    // Sheet masih terbuka saat proses selesai.
    testWidgets('mengirim hasil jika sheet masih terbuka', (tester) async {
      await tester.openSheet(open);
      final work = Completer<String>();
      final closing = closeAfter(work, sheets.single);
      await tester.pump(const Duration(seconds: 1));
      expect(results, isEmpty);
      work.complete('selesai');
      await closing;
      await tester.pumpAndSettle();
      expect(results, ['selesai']);
      expect(find.text('Buka'), findsOneWidget);
    });

    // Pengguna menutup sheet lebih dulu.
    testWidgets('diabaikan jika pengguna sudah menutup sheet', (tester) async {
      // Proses selesai saat sheet masih turun, lalu setelah sheet hilang.
      for (final isGone in [false, true]) {
        await tester.openSheet(open);
        final work = Completer<String>();
        final closing = closeAfter(work, sheets.last);
        await tester.tapAt(const Offset(200, 20));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
        if (isGone) await tester.pumpAndSettle();
        expect(sheets.last.mounted, !isGone);
        work.complete('terlambat');
        await closing;
        await tester.pumpAndSettle();
        expect(results.last, isNull);
        expect(find.text('Buka'), findsOneWidget);
      }
    });

    // Sheet lama tidak boleh menutup sheet baru.
    testWidgets('tidak menutup sheet lain yang dibuka sesudahnya', (
      tester,
    ) async {
      await tester.openSheet(open);
      final work = Completer<String>();
      final closing = closeAfter(work, sheets.single);
      await tester.tap(find.text('Batal'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      // Buka sheet kedua saat sheet pertama masih turun.
      open(tester.element(find.text('Buka')));
      await tester.pump();
      expect(sheets.first.mounted, isTrue);
      work.complete('lama');
      await closing;
      await tester.pumpAndSettle();
      expect(find.byType(AppBottomSheet), findsOneWidget);
      expect(results, [null]);
    });

    // Dialog di atas sheet tetap terbuka.
    testWidgets('menutup sheet yang tepat walau ada dialog di atasnya', (
      tester,
    ) async {
      await tester.openSheet(open);
      showDialog<void>(
        context: sheets.single,
        builder: (context) => const Center(child: Text('Dialog')),
      );
      await tester.pumpAndSettle();
      AppBottomSheet.close(sheets.single, 'selesai');
      // Panggilan kedua tidak mengubah apa pun.
      AppBottomSheet.close(sheets.single, 'ganda');
      await tester.pumpAndSettle();
      expect(find.byType(AppBottomSheet), findsNothing);
      expect(find.text('Dialog'), findsOneWidget);
      expect(results, ['selesai']);
      // Halaman di bawahnya tetap ada setelah dialog ditutup.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Dialog'), findsNothing);
      expect(find.text('Buka'), findsOneWidget);
    });

    // Context halaman bukan milik sheet.
    testWidgets('tidak menutup halaman biasa', (tester) async {
      await tester.show(const Text('Awal'));
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      navigator.push(
        MaterialPageRoute<void>(builder: (_) => const Text('Rincian')),
      );
      await tester.pumpAndSettle();
      AppBottomSheet.close(tester.element(find.text('Rincian')));
      await tester.pumpAndSettle();
      expect(find.text('Rincian'), findsOneWidget);
    });
  });
}
