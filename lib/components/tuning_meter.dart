import 'package:material_ui/material_ui.dart';
import '../services/i18n.dart';

const warnaPas = Color(0xFF3DDC84);
const warnaMeleset = Color(0xFFF2B84B);
const _redup = Color(0xFF8B93A3);

Color warnaStatus(double? cents) {
  if (cents == null) return _redup;
  return cents.abs() <= 5 ? warnaPas : warnaMeleset;
}

class TuningMeter extends StatelessWidget {
  final String? note;
  final double? frequency;
  final double? cents;
  final String pesan;

  const TuningMeter({
    super.key,
    required this.note,
    required this.frequency,
    required this.cents,
    required this.pesan,
  });

  @override
  Widget build(BuildContext context) {
    final warna = warnaStatus(cents);
    final nilai = cents;

    final String status;
    if (nilai == null) {
      status = pesan;
    } else if (nilai < -5) {
      status = t('tighten');
    } else if (nilai > 5) {
      status = t('loosen');
    } else {
      status = t('inTune');
    }

    const angka = TextStyle(
      fontSize: 15,
      color: _redup,
      fontFeatures: [FontFeature.tabularFigures()],
    );

    // Skala meter selalu kiri ke kanan, juga untuk bahasa Arab.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: warna.withValues(alpha: 0.45)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            note ?? '--',
            style: TextStyle(
              fontSize: 56,
              height: 1.1,
              fontWeight: FontWeight.w800,
              color: nilai == null ? _redup : Colors.white,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                frequency == null
                    ? '--.- Hz'
                    : '${frequency!.toStringAsFixed(1)} Hz',
                style: angka,
              ),
              Text(
                nilai == null
                    ? '-- cents'
                    : '${nilai >= 0 ? '+' : ''}${nilai.toStringAsFixed(0)} cents',
                style: angka,
              ),
            ],
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 56,
            width: double.infinity,
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: (nilai ?? 0).clamp(-50.0, 50.0).toDouble()),
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              builder: (context, posisi, _) => CustomPaint(
                painter: _MeterPainter(posisi, warna, nilai != null),
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('♭ ${t('low')}', style: const TextStyle(color: _redup)),
              const Text('0', style: TextStyle(color: _redup)),
              Text('${t('high')} ♯', style: const TextStyle(color: _redup)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            status,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.5,
              color: warna,
            ),
          ),
        ],
      ),
    ));
  }
}

class _MeterPainter extends CustomPainter {
  final double cents;
  final Color warna;
  final bool aktif;

  _MeterPainter(this.cents, this.warna, this.aktif);

  @override
  void paint(Canvas canvas, Size size) {
    double x(double c) => 6 + (c + 50) / 100 * (size.width - 12);
    final tengah = size.height / 2;

    // Zona toleransi ±5 cent.
    canvas.drawRRect(
      RRect.fromLTRBR(
          x(-5), 6, x(5), size.height - 6, const Radius.circular(6)),
      Paint()..color = warnaPas.withValues(alpha: 0.22),
    );

    for (var c = -50; c <= 50; c += 5) {
      final tinggi = c == 0 ? 20.0 : (c % 25 == 0 ? 14.0 : 7.0);
      canvas.drawLine(
        Offset(x(c.toDouble()), tengah - tinggi),
        Offset(x(c.toDouble()), tengah + tinggi),
        Paint()
          ..color = c == 0 ? warnaPas : const Color(0xFF4A5261)
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round,
      );
    }

    if (aktif) {
      canvas.drawLine(
        Offset(x(cents), 2),
        Offset(x(cents), size.height - 2),
        Paint()
          ..color = warna
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MeterPainter old) =>
      old.cents != cents || old.warna != warna || old.aktif != aktif;
}
