import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/theme/app_colors.dart';

// Penanda bernomor untuk satu sudut. Bisa ditekan dan diseret.
class VertexPin extends StatefulWidget {
  // Data yang bisa dikirim saat widget dipakai.
  const VertexPin({
    super.key,
    required this.number,
    required this.point,
    required this.isSelected,
    this.onTap,
    this.onDragStart,
    this.onDragMove,
    this.onDragEnd,
  });

  // Nomor urut yang tampil, dimulai dari 1.
  final int number;

  // Letak sudut sekarang.
  final LatLng point;

  // Tanda sudut sedang diubah.
  final bool isSelected;

  // Aksi saat ditekan. Null jika sudut tidak bisa dipilih.
  final VoidCallback? onTap;

  // Aksi saat mulai diseret. Null jika sudut tidak bisa diseret.
  final VoidCallback? onDragStart;

  // Aksi setiap sudut berpindah.
  final ValueChanged<LatLng>? onDragMove;

  // Aksi saat jari diangkat.
  final VoidCallback? onDragEnd;

  // Area sentuh, lebih besar dari lingkarannya.
  static const touchSize = 48.0;

  // Garis tengah lingkaran.
  static const _size = 24.0;

  // Membuat tempat menyimpan titik awal seretan.
  @override
  State<VertexPin> createState() => _VertexPinState();
}

class _VertexPinState extends State<VertexPin> {
  // Selisih letak pin dan jari saat mulai diseret. Null jika tidak diseret.
  Offset? _grab;

  // Catat selisihnya supaya pin tidak melompat ke tengah jari.
  void _start(DragStartDetails details) {
    final position = MapCamera.of(context).latLngToScreenOffset(widget.point);
    _grab = position - details.globalPosition;
    widget.onDragStart!();
  }

  // Ubah letak jari menjadi koordinat peta.
  void _move(DragUpdateDetails details) {
    final grab = _grab;
    if (grab == null) return;
    final camera = MapCamera.of(context);
    final position = details.globalPosition + grab;
    // Berhenti di tepi peta, karena penanda di luar peta akan dibuang.
    if (!(Offset.zero & camera.nonRotatedSize).contains(position)) return;
    widget.onDragMove?.call(camera.screenOffsetToLatLng(position));
  }

  // Akhiri seretan, termasuk saat dihentikan sistem.
  void _end() {
    if (_grab == null) return;
    _grab = null;
    widget.onDragEnd?.call();
  }

  // Peta mengenali geseran dua kali lebih cepat daripada seretan biasa.
  // Paruh jaraknya, supaya seretan pada pin tidak direbut peta.
  MediaQueryData _dragFirst(BuildContext context) {
    final media = MediaQuery.of(context);
    final slop = media.gestureSettings.touchSlop ?? kTouchSlop;
    return media.copyWith(
      gestureSettings: DeviceGestureSettings(touchSlop: slop / 2),
    );
  }

  // Menyusun lingkaran bernomor.
  @override
  Widget build(BuildContext context) {
    final canDrag = widget.onDragStart != null;
    return Semantics(
      container: true,
      label: 'Titik ${widget.number}',
      button: widget.onTap != null,
      selected: widget.isSelected,
      onTapHint: widget.onTap == null ? null : 'ubah posisi',
      child: MediaQuery(
        data: _dragFirst(context),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          // Hitung seretan dari tempat jari pertama menyentuh.
          dragStartBehavior: DragStartBehavior.down,
          onTap: widget.onTap,
          onPanStart: canDrag ? _start : null,
          onPanUpdate: canDrag ? _move : null,
          onPanEnd: canDrag ? (_) => _end() : null,
          onPanCancel: canDrag ? _end : null,
          child: Center(
            child: Container(
              width: VertexPin._size,
              height: VertexPin._size,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: widget.isSelected ? AppColors.accent : AppColors.gps,
                border: Border.all(color: AppColors.paper, width: 1.5),
                shape: BoxShape.circle,
              ),
              // Nomor mengikuti ukuran lingkaran, bukan ukuran huruf HP.
              child: ExcludeSemantics(
                child: Text(
                  '${widget.number}',
                  textScaler: TextScaler.noScaling,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.paper,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
