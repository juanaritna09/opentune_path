import 'dart:math';

import 'package:material_ui/material_ui.dart';

const _latar = Color(0xFF171B23);
const _redup = Color(0xFF8B93A3);

void _label(Canvas c, String s, Offset p) {
  final t = TextPainter(
    text: TextSpan(
      text: s,
      style: const TextStyle(fontSize: 10, color: _redup),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  t.paint(c, p);
}

class WaveformPainter extends CustomPainter {
  final List<double> samples;
  final Color warna;

  WaveformPainter(this.samples, this.warna);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = _latar);
    if (samples.isEmpty) return;

    final skala = max(0.05, samples.fold<double>(0, (m, v) => max(m, v.abs())));
    final cat = Paint()
      ..color = warna
      ..strokeWidth = 1;
    final lebar = size.width.floor();

    // Satu garis min-maks per piksel.
    for (var x = 0; x < lebar; x++) {
      final awal = x * samples.length ~/ lebar;
      final akhir = max(awal + 1, (x + 1) * samples.length ~/ lebar);
      var lo = samples[awal], hi = samples[awal];
      for (var i = awal; i < akhir && i < samples.length; i++) {
        lo = min(lo, samples[i]);
        hi = max(hi, samples[i]);
      }
      final t = size.height / 2;
      canvas.drawLine(
        Offset(x.toDouble(), t - hi / skala * t * 0.9),
        Offset(x.toDouble(), t - lo / skala * t * 0.9 + 1),
        cat,
      );
    }
  }

  @override
  bool shouldRepaint(covariant WaveformPainter old) => old.samples != samples;
}

class SpectrumPainter extends CustomPainter {
  final List<double> mag;
  final double hzPerBin;
  final Color warna;
  static const batasHz = 2000.0;

  SpectrumPainter(this.mag, this.hzPerBin, this.warna);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = _latar);
    final dasar = size.height - 14;

    for (var hz = 500; hz < batasHz; hz += 500) {
      final x = hz / batasHz * size.width;
      canvas.drawLine(
          Offset(x, 0), Offset(x, dasar), Paint()..color = _redup.withValues(alpha: 0.3));
      _label(canvas, '$hz Hz', Offset(x - 16, dasar + 1));
    }

    final cat = Paint()
      ..color = warna
      ..strokeWidth = 2;
    for (var i = 1; i < mag.length && i * hzPerBin <= batasHz; i++) {
      final db = 20 * log(mag[i] + 1e-9) / ln10;
      final tinggi = ((db + 80) / 80).clamp(0.0, 1.0) * dasar;
      final x = i * hzPerBin / batasHz * size.width;
      canvas.drawLine(Offset(x, dasar), Offset(x, dasar - tinggi), cat);
    }
  }

  @override
  bool shouldRepaint(covariant SpectrumPainter old) => old.mag != mag;
}

/// Riwayat pitch dalam satuan nomor MIDI. Null = tidak ada nada.
class HistoryPainter extends CustomPainter {
  final List<double?> nilai;
  final Color warna;
  final int kapasitas;

  HistoryPainter(this.nilai, this.warna, this.kapasitas);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = _latar);
    final ada = nilai.whereType<double>().toList();
    if (ada.isEmpty) return;

    final bawah = ada.reduce(min).floorToDouble() - 1;
    final atas = ada.reduce(max).ceilToDouble() + 1;
    double y(double m) => size.height - (m - bawah) / (atas - bawah) * size.height;

    const nama = [
      'C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B',
    ];
    final lompat = max(1, ((atas - bawah) / 8).ceil());
    for (var m = bawah.toInt() + 1; m < atas; m += lompat) {
      canvas.drawLine(Offset(0, y(m.toDouble())), Offset(size.width, y(m.toDouble())),
          Paint()..color = _redup.withValues(alpha: 0.25));
      _label(canvas, '${nama[m % 12]}${m ~/ 12 - 1}', Offset(2, y(m.toDouble()) - 12));
    }

    final titik = Paint()..color = warna;
    for (var i = 0; i < nilai.length; i++) {
      final v = nilai[i];
      if (v == null) continue;
      canvas.drawCircle(
          Offset(i / (kapasitas - 1) * size.width, y(v)), 2.5, titik);
    }
  }

  @override
  bool shouldRepaint(covariant HistoryPainter old) => true;
}
