import 'package:material_ui/material_ui.dart';

class HeadstockWidget extends StatelessWidget {
  /// Indeks 0 = senar 6 (paling tebal), 5 = senar 1. Null = belum ada.
  final int? activeString;

  /// Nama nada target tiap senar, urutan senar 6 ke 1.
  final List<String> labels;

  /// Warna sorotan senar yang terdeteksi.
  final Color activeColor;

  /// Dipanggil saat peg diketuk.
  final ValueChanged<int> onTapString;

  const HeadstockWidget({
    super.key,
    required this.activeString,
    required this.labels,
    required this.activeColor,
    required this.onTapString,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AspectRatio(
        aspectRatio: 1,
        child: LayoutBuilder(
          builder: (context, c) => GestureDetector(
            onTapUp: (d) {
              final p = d.localPosition * (300 / c.maxWidth);
              const y = [175.0, 120.0, 65.0, 65.0, 120.0, 175.0];
              for (var i = 0; i < 6; i++) {
                final tombol = Offset(i < 3 ? 42 : 258, y[i]);
                if ((p - tombol).distance <= 27) onTapString(i);
              }
            },
            child: CustomPaint(
              size: Size.infinite,
              painter: HeadstockPainter(activeString, labels, activeColor),
            ),
          ),
        ),
      ),
    );
  }
}

class HeadstockPainter extends CustomPainter {
  final int? activeString;
  final List<String> labels;
  final Color activeColor;

  HeadstockPainter(this.activeString, this.labels, this.activeColor);

  // Susunan 3+3 seperti gitar asli: E rendah di kiri bawah.
  static const _posts = [
    Offset(108, 175),
    Offset(108, 120),
    Offset(108, 65),
    Offset(192, 65),
    Offset(192, 120),
    Offset(192, 175),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 300, size.height / 300);

    final neck = Path()
      ..moveTo(115, 225)
      ..lineTo(185, 225)
      ..lineTo(189, 300)
      ..lineTo(111, 300)
      ..close();
    canvas.drawPath(neck, Paint()..color = const Color(0xFF2A1C14));

    final fret = Paint()
      ..color = const Color(0xFF8C8F96)
      ..strokeWidth = 2.5;
    canvas.drawLine(const Offset(113, 268), const Offset(187, 268), fret);

    final head = Path()
      ..moveTo(116, 240)
      ..cubicTo(112, 215, 86, 200, 86, 165)
      ..lineTo(82, 45)
      ..cubicTo(82, 18, 118, 8, 150, 24)
      ..cubicTo(182, 8, 218, 18, 218, 45)
      ..lineTo(214, 165)
      ..cubicTo(214, 200, 188, 215, 184, 240)
      ..close();

    canvas.drawShadow(head, Colors.black, 10, false);
    canvas.drawPath(
      head,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF8A5A36), Color(0xFF4A2C1B)],
        ).createShader(const Rect.fromLTWH(82, 8, 136, 232)),
    );
    canvas.drawPath(
      head,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = const Color(0xFFC89A6A),
    );

    // Nut.
    canvas.drawRRect(
      RRect.fromLTRBR(114, 235, 186, 243, const Radius.circular(3)),
      Paint()..color = const Color(0xFFEDE6D6),
    );

    for (var i = 0; i < 6; i++) {
      final active = activeString == i;
      final post = _posts[i];
      final startX = 122.0 + i * 11.2;
      final string = Paint()
        ..color = active ? activeColor : const Color(0xFFC9CED8)
        ..strokeWidth = 3.4 - i * 0.44;

      canvas.drawLine(Offset(startX, 300), Offset(startX, 239), string);
      canvas.drawLine(Offset(startX, 239), post, string);

      final left = i < 3;
      final button = Offset(left ? 42 : 258, post.dy);

      // Batang mesin tuning.
      canvas.drawLine(
        post,
        button,
        Paint()
          ..color = const Color(0xFF9AA0AA)
          ..strokeWidth = 5,
      );

      // Tiang senar.
      canvas.drawCircle(post, 8, Paint()..color = const Color(0xFFD5D9E0));
      canvas.drawCircle(post, 3, Paint()..color = const Color(0xFF3A3F48));

      // Tombol peg berisi nama nada.
      if (active) {
        canvas.drawCircle(
          button,
          32,
          Paint()..color = activeColor.withValues(alpha: 0.25),
        );
      }
      canvas.drawCircle(
        button,
        23,
        Paint()..color = active ? activeColor : const Color(0xFF232833),
      );
      canvas.drawCircle(
        button,
        23,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = active ? Colors.white : const Color(0xFF59606E),
      );

      final text = TextPainter(
        text: TextSpan(
          text: i < labels.length ? labels[i] : '',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: active ? const Color(0xFF0E1116) : Colors.white,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(canvas, button - Offset(text.width / 2, text.height / 2));
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant HeadstockPainter old) =>
      old.activeString != activeString ||
      old.activeColor != activeColor ||
      old.labels.join() != labels.join();
}
