import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../models/chords.dart';

class ChordDiagram extends StatelessWidget {
  final Chord chord;

  const ChordDiagram(this.chord, {super.key});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 0.85,
      child: CustomPaint(
        size: Size.infinite,
        painter: _ChordPainter(chord, Theme.of(context).colorScheme.primary),
      ),
    );
  }
}

class _ChordPainter extends CustomPainter {
  final Chord chord;
  final Color warna;

  _ChordPainter(this.chord, this.warna);

  void _tulis(Canvas c, String s, Offset tengah, double ukuran, Color w) {
    final t = TextPainter(
      text: TextSpan(
        text: s,
        style: TextStyle(
          fontSize: ukuran,
          color: w,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    t.paint(c, tengah - Offset(t.width / 2, t.height / 2));
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 170, size.height / 200);

    const kiri = 30.0, atas = 36.0, jarakSenar = 25.0, jarakFret = 34.0;
    final garis = Paint()
      ..color = const Color(0xFF8B93A3)
      ..strokeWidth = 1.5;

    final tertekan = chord.fret.where((f) => f > 0).toList();
    final awal = tertekan.isEmpty || tertekan.reduce(max) <= 4
        ? 1
        : tertekan.reduce(min);

    for (var i = 0; i < 6; i++) {
      final x = kiri + i * jarakSenar;
      canvas.drawLine(
          Offset(x, atas), Offset(x, atas + 4 * jarakFret), garis);
    }
    for (var i = 0; i <= 4; i++) {
      final y = atas + i * jarakFret;
      canvas.drawLine(Offset(kiri, y), Offset(kiri + 5 * jarakSenar, y),
          i == 0 && awal == 1 ? (Paint()
            ..color = Colors.white
            ..strokeWidth = 5) : garis);
    }
    if (awal > 1) {
      _tulis(canvas, '$awal', const Offset(12, atas + jarakFret / 2), 14,
          Colors.white);
    }

    Offset titik(int senar, int fret) => Offset(
          kiri + senar * jarakSenar,
          atas + (fret - awal + 0.5) * jarakFret,
        );

    // Palang jari telunjuk (chord gantung).
    final telunjuk = [
      for (var i = 0; i < 6; i++)
        if (chord.jari[i] == 1) i,
    ];
    if (telunjuk.length > 1) {
      final fret = chord.fret[telunjuk.first];
      canvas.drawLine(
        titik(telunjuk.first, fret),
        titik(telunjuk.last, fret),
        Paint()
          ..color = warna
          ..strokeWidth = 18
          ..strokeCap = StrokeCap.round,
      );
    }

    for (var i = 0; i < 6; i++) {
      final f = chord.fret[i];
      final x = kiri + i * jarakSenar;
      if (f < 0) {
        _tulis(canvas, '×', Offset(x, 18), 18, const Color(0xFF8B93A3));
      } else if (f == 0) {
        _tulis(canvas, '○', Offset(x, 18), 16, Colors.white);
      } else {
        canvas.drawCircle(titik(i, f), 10, Paint()..color = warna);
        if (chord.jari[i] > 0) {
          _tulis(canvas, '${chord.jari[i]}', titik(i, f), 13, Colors.black);
        }
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ChordPainter old) =>
      old.chord != chord || old.warna != warna;
}
