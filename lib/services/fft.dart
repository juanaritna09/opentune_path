import 'dart:math';
import 'dart:typed_data';

/// Magnitudo spektrum (jendela Hann + FFT radix-2).
/// Panjang [samples] harus pangkat dua. Hasilnya setengah panjang itu.
Float64List spektrum(List<double> samples) {
  final n = samples.length;
  final re = Float64List(n);
  final im = Float64List(n);

  for (var i = 0; i < n; i++) {
    re[i] = samples[i] * (0.5 - 0.5 * cos(2 * pi * i / (n - 1)));
  }

  // Urutan bit terbalik.
  for (var i = 1, j = 0; i < n; i++) {
    var bit = n >> 1;
    for (; j & bit != 0; bit >>= 1) {
      j ^= bit;
    }
    j ^= bit;
    if (i < j) {
      final t = re[i];
      re[i] = re[j];
      re[j] = t;
    }
  }

  for (var len = 2; len <= n; len <<= 1) {
    final sudut = -2 * pi / len;
    for (var i = 0; i < n; i += len) {
      for (var k = 0; k < len ~/ 2; k++) {
        final wr = cos(sudut * k), wi = sin(sudut * k);
        final a = i + k, b = a + len ~/ 2;
        final vr = re[b] * wr - im[b] * wi;
        final vi = re[b] * wi + im[b] * wr;
        re[b] = re[a] - vr;
        im[b] = im[a] - vi;
        re[a] += vr;
        im[a] += vi;
      }
    }
  }

  // Dinormalkan: sinus beramplitudo 1 menghasilkan kira-kira 1.
  return Float64List.fromList([
    for (var i = 0; i < n ~/ 2; i++)
      sqrt(re[i] * re[i] + im[i] * im[i]) * 4 / n,
  ]);
}

/// Frekuensi puncak dominan, null kalau terlalu pelan.
double? puncak(Float64List mag, double hzPerBin) {
  var terbesar = 0;
  for (var i = max(1, (50 / hzPerBin).floor()); i < mag.length - 1; i++) {
    if (i * hzPerBin > 5000) break;
    if (mag[i] > mag[terbesar]) terbesar = i;
  }
  if (terbesar == 0 || mag[terbesar] < 0.005) return null;

  // Interpolasi parabola supaya lebih teliti dari lebar satu bin.
  final a = mag[terbesar - 1], b = mag[terbesar], c = mag[terbesar + 1];
  final pembagi = a - 2 * b + c;
  final geser = pembagi == 0 ? 0.0 : 0.5 * (a - c) / pembagi;
  return (terbesar + geser) * hzPerBin;
}

/// Kekuatan harmonik ke-1 sampai ke-8 dari [dasar].
List<double> harmonik(Float64List mag, double hzPerBin, double dasar) {
  return [
    for (var k = 1; k <= 8; k++)
      [
        for (var d = -2; d <= 2; d++)
          mag[((k * dasar / hzPerBin).round() + d).clamp(0, mag.length - 1)],
      ].reduce(max),
  ];
}
