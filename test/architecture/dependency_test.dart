import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// Awalan import untuk berkas aplikasi sendiri.
const _self = 'package:geo_metric/';

// Satu-satunya berkas yang boleh menggambar SVG.
const _iconWidget = 'lib/shared/widgets/icons/app_icon.dart';

// Satu-satunya berkas yang boleh menulis lokasi ikon.
const _iconRegistry = 'lib/core/constants/app_icons.dart';

// Widget pendukung yang tidak boleh dipakai langsung oleh fitur.
const _internalWidgets = {
  'lib/shared/widgets/buttons/press_scale.dart',
  'lib/shared/widgets/feedback/state_message.dart',
};

// Library Dart yang tidak menyentuh perangkat atau berkas.
const _pureDart = {'dart:async', 'dart:collection', 'dart:math', 'dart:ui'};

// Satu baris import, export, atau part.
typedef Directive = ({String keyword, String target});

// Membaca semua berkas Dart di folder lib beserta isinya.
Map<String, String> readSources(Directory root) {
  final base = root.absolute.uri;
  return {
    for (final file in Directory.fromUri(
      base.resolve('lib/'),
    ).listSync(recursive: true).whereType<File>())
      if (file.path.endsWith('.dart'))
        // Simpan lokasi dari akar proyek, misalnya lib/main.dart.
        Uri.decodeFull(file.absolute.uri.path.substring(base.path.length)): file
            .readAsStringSync(),
  };
}

// Mengambil import, export, dan part di awal berkas.
List<Directive> directivesOf(String path, String source) {
  // Spasi dan komentar dilewati, lalu dibaca sampai titik koma.
  final pattern = RegExp(
    r'(?:\s|//[^\n]*(?:\n|$)|/\*[\s\S]*?\*/)*'
    r'(library|import|export|part)\b([^;]*);',
  );
  final result = <Directive>[];
  // Berhenti di kode pertama, karena Dart hanya mengizinkannya di awal.
  for (
    var match = pattern.matchAsPrefix(source);
    match != null;
    match = pattern.matchAsPrefix(source, match.end)
  ) {
    final keyword = match[1]!;
    final body = match[2]!;
    // Berkas bagian sudah tercatat dari berkas induknya.
    if (keyword == 'library' || body.trimLeft().startsWith('of ')) continue;
    // Import bersyarat bisa menyebut lebih dari satu berkas.
    for (final uri in RegExp('[\'"]([^\'"]+)[\'"]').allMatches(body)) {
      // Lewati nilai pembanding di dalam syarat.
      if (body.substring(0, uri.start).trimRight().endsWith('==')) continue;
      result.add((keyword: keyword, target: normalize(path, uri[1]!)));
    }
  }
  return result;
}

// Mengubah import relatif dan import package menjadi lokasi yang sama.
String normalize(String from, String uri) {
  if (uri.startsWith(_self)) return 'lib/${uri.substring(_self.length)}';
  if (uri.startsWith('dart:') || uri.startsWith('package:')) return uri;
  return Uri.parse(from).resolve(uri).path;
}

// Memeriksa semua aturan. Hasil kosong berarti tidak ada pelanggaran.
List<String> findViolations(Map<String, String> sources) {
  final graph = {
    for (final MapEntry(key: path, value: source) in sources.entries)
      path: directivesOf(path, source),
  };
  final violations = <String>[];
  for (final MapEntry(key: path, value: directives) in graph.entries) {
    final isToken =
        path.startsWith('lib/core/theme/') ||
        path.startsWith('lib/core/constants/');
    final isShared = path.startsWith('lib/shared/');
    final isScreen =
        path.startsWith('lib/features/') || path.startsWith('lib/app/');
    for (final (:keyword, :target) in directives) {
      // Kode aplikasi tidak boleh memakai berkas di luar lib, misalnya showcase.
      if (!target.startsWith('lib/') &&
          !target.startsWith('dart:') &&
          !target.startsWith('package:')) {
        violations.add('luar: $path -> $target');
      }
      // Token hanya boleh memakai Flutter dan sesama token.
      if (isToken && !_isFoundation(target)) {
        violations.add('token: $path -> $target');
      }
      // Bagian core lain, misalnya peta, tidak boleh mengenal layar.
      if (path.startsWith('lib/core/') &&
          !isToken &&
          target.startsWith('lib/') &&
          !target.startsWith('lib/core/')) {
        violations.add('core: $path -> $target');
      }
      // Widget bersama hanya boleh memakai token dan sesamanya.
      if (isShared &&
          !_isFoundation(target) &&
          !target.startsWith('lib/shared/') &&
          !target.startsWith('package:flutter_svg/')) {
        violations.add('shared: $path -> $target');
      }
      // Penggambar SVG tidak boleh dipakai atau diteruskan berkas lain.
      if (target.startsWith('package:flutter_svg/') &&
          (path != _iconWidget || keyword == 'export')) {
        violations.add('svg: $path -> $target');
      }
      // Fitur tidak boleh memakai widget pendukung, termasuk lewat export.
      if (isScreen) {
        for (final used in _visibleFrom(target, graph)) {
          if (_internalWidgets.contains(used)) {
            violations.add('internal: $path -> $used');
          }
        }
      }
    }
    // Lokasi ikon hanya boleh ditulis di daftar ikon.
    if (path != _iconRegistry &&
        RegExp(
          '[\'"][^\'"\n]*assets/icons/',
        ).hasMatch(_withoutLineComments(sources[path]!))) {
      violations.add('asset: $path');
    }
  }
  return violations..addAll(_findCycles(graph));
}

// Memeriksa apakah tujuan termasuk Flutter, Dart murni, atau token.
bool _isFoundation(String target) =>
    _pureDart.contains(target) ||
    target.startsWith('package:flutter/') ||
    target.startsWith('lib/core/theme/') ||
    target.startsWith('lib/core/constants/');

// Membuang baris yang seluruhnya komentar.
String _withoutLineComments(String source) =>
    source.replaceAll(RegExp(r'^\s*//.*$', multiLine: true), '');

// Mengumpulkan berkas tujuan dan semua yang diteruskannya lewat export.
Set<String> _visibleFrom(String target, Map<String, List<Directive>> graph) {
  final seen = <String>{};
  void visit(String path) {
    if (!seen.add(path)) return;
    for (final (:keyword, :target) in graph[path] ?? const <Directive>[]) {
      if (keyword == 'export') visit(target);
    }
  }

  visit(target);
  return seen;
}

// Mencari berkas yang saling mengimpor sampai kembali ke awal.
List<String> _findCycles(Map<String, List<Directive>> graph) {
  final cycles = <String>[];
  final done = <String>{};
  void visit(String path, List<String> trail) {
    final start = trail.indexOf(path);
    if (start >= 0) {
      cycles.add('cycle: ${[...trail.skip(start), path].join(' -> ')}');
      return;
    }
    if (done.contains(path)) return;
    for (final (keyword: _, :target) in graph[path] ?? const <Directive>[]) {
      if (graph.containsKey(target)) visit(target, [...trail, path]);
    }
    done.add(path);
  }

  for (final path in graph.keys) {
    visit(path, const []);
  }
  return cycles;
}

// Tempat semua tes dijalankan.
void main() {
  // Tes kode aplikasi yang sebenarnya.
  test('kode aplikasi mengikuti aturan dependensi', () {
    final sources = readSources(Directory.current);
    // Pastikan berkasnya benar-benar terbaca.
    expect(sources.keys, containsAll([_iconWidget, _iconRegistry]));
    expect(sources.keys, containsAll(_internalWidgets));
    // Pastikan import relatif berhasil dikenali.
    expect(directivesOf(_iconWidget, sources[_iconWidget]!), hasLength(2));
    expect(
      directivesOf(
        'lib/shared/widgets/buttons/app_button.dart',
        sources['lib/shared/widgets/buttons/app_button.dart']!,
      ),
      contains((
        keyword: 'import',
        target: 'lib/shared/widgets/buttons/press_scale.dart',
      )),
    );
    expect(findViolations(sources), isEmpty);
  });

  // Kelompok tes yang membuktikan pelanggaran benar-benar tertangkap.
  group('pemeriksa menangkap pelanggaran', () {
    // Folder contoh di luar proyek, dihapus setelah setiap tes.
    late Directory root;
    setUp(() => root = Directory.systemTemp.createTempSync('geo_metric_'));
    tearDown(() => root.deleteSync(recursive: true));

    // Menulis berkas contoh, lalu memeriksanya.
    List<String> check(Map<String, String> files) {
      for (final MapEntry(key: path, value: source) in files.entries) {
        File.fromUri(root.absolute.uri.resolve(path))
          ..createSync(recursive: true)
          ..writeAsStringSync(source);
      }
      return findViolations(readSources(root));
    }

    // Setiap nama tes berpasangan dengan berkas contoh dan awal pesannya.
    final cases = <String, (Map<String, String>, String)>{
      'aplikasi memakai showcase': (
        {'lib/main.dart': "import '../showcase/showcase_app.dart';"},
        'luar: lib/main.dart -> showcase/showcase_app.dart',
      ),
      'token memakai widget bersama': (
        {'lib/core/theme/a.dart': "import '../../shared/widgets/b.dart';"},
        'token: lib/core/theme/a.dart -> lib/shared/widgets/b.dart',
      ),
      'token meneruskan fitur': (
        {
          'lib/core/constants/a.dart':
              "export 'package:geo_metric/features/b.dart';",
        },
        'token: lib/core/constants/a.dart -> lib/features/b.dart',
      ),
      'pengaturan peta memakai fitur': (
        {'lib/core/map/a.dart': "import '../../features/home/b.dart';"},
        'core: lib/core/map/a.dart -> lib/features/home/b.dart',
      ),
      'widget bersama memakai fitur lewat import relatif': (
        {'lib/shared/widgets/a.dart': "import '../../features/map/b.dart';"},
        'shared: lib/shared/widgets/a.dart -> lib/features/map/b.dart',
      ),
      'widget bersama memakai fitur lewat import package': (
        {
          'lib/shared/widgets/a.dart':
              'import "package:geo_metric/features/map/b.dart" as b;',
        },
        'shared: lib/shared/widgets/a.dart -> lib/features/map/b.dart',
      ),
      'widget bersama memakai database': (
        {
          'lib/shared/widgets/a.dart':
              "// Komentar.\nimport 'package:sqflite/sqflite.dart';",
        },
        'shared: lib/shared/widgets/a.dart -> package:sqflite/sqflite.dart',
      ),
      'widget bersama memakai Riverpod': (
        {
          'lib/shared/widgets/a.dart':
              "import 'package:flutter_riverpod/flutter_riverpod.dart';",
        },
        'shared: lib/shared/widgets/a.dart -> '
            'package:flutter_riverpod/flutter_riverpod.dart',
      ),
      'widget bersama memakai lapisan perangkat': (
        {'lib/shared/widgets/a.dart': "import '../../core/platform/gps.dart';"},
        'shared: lib/shared/widgets/a.dart -> lib/core/platform/gps.dart',
      ),
      'import bersyarat membuka berkas perangkat': (
        {
          'lib/shared/widgets/a.dart':
              "import 'b.dart'\n    if (dart.library.io) 'dart:io';",
        },
        'shared: lib/shared/widgets/a.dart -> dart:io',
      ),
      'fitur menggambar SVG sendiri': (
        {
          'lib/features/home/a.dart':
              "import 'package:flutter_svg/flutter_svg.dart';",
        },
        'svg: lib/features/home/a.dart -> package:flutter_svg/flutter_svg.dart',
      ),
      'AppIcon meneruskan penggambar SVG': (
        {_iconWidget: "export 'package:flutter_svg/flutter_svg.dart';"},
        'svg: $_iconWidget -> package:flutter_svg/flutter_svg.dart',
      ),
      'fitur menulis lokasi ikon': (
        {
          'lib/features/home/a.dart':
              "const icon = 'assets/icons/home-2-linear.svg';",
        },
        'asset: lib/features/home/a.dart',
      ),
      'fitur memakai widget pendukung': (
        {
          'lib/features/home/a.dart':
              "import '../../shared/widgets/buttons/press_scale.dart';",
        },
        'internal: lib/features/home/a.dart -> '
            'lib/shared/widgets/buttons/press_scale.dart',
      ),
      'fitur memakai widget pendukung lewat export': (
        {
          'lib/features/home/a.dart': "import '../../shared/all.dart';",
          'lib/shared/all.dart':
              "export 'widgets/feedback/state_message.dart';",
        },
        'internal: lib/features/home/a.dart -> '
            'lib/shared/widgets/feedback/state_message.dart',
      ),
    };
    for (final MapEntry(key: name, value: (files, expected)) in cases.entries) {
      test(name, () => expect(check(files), [expected]));
    }

    // Tes import melingkar.
    test('berkas saling mengimpor', () {
      final violations = check({
        'lib/features/a.dart': "import 'b.dart';",
        'lib/features/b.dart': "import 'package:geo_metric/features/c.dart';",
        'lib/features/c.dart': "export './a.dart';",
      });
      expect(violations, hasLength(1));
      expect(violations.single, startsWith('cycle: '));
    });

    // Tes kode yang mirip pelanggaran tetapi sebenarnya benar.
    test('komentar dan teks biasa tidak dianggap pelanggaran', () {
      expect(
        check({
          'lib/shared/widgets/a.dart': '''
// import '../../features/map/b.dart';
/* import 'package:sqflite/sqflite.dart'; */
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

// Contoh lokasi: 'assets/icons/home-2-linear.svg'
const text = """
import '../../features/map/b.dart';
""";
''',
        }),
        isEmpty,
      );
    });
  });
}
