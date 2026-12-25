import 'dart:math';

import 'fft.dart';

const namaNada = [
  'C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B',
];

/// Jumlah sampel per analisis (±0,37 detik pada 44,1 kHz).
const jendelaChord = 16384;

class Chroma {
  /// Kekuatan 12 nada (C..B), yang terkuat = 1.
  final List<double> nada;

  /// Nada paling rendah yang cukup kuat.
  final int? bass;

  const Chroma(this.nada, this.bass);
}

class Tebakan {
  final String nama;
  final double skor;

  const Tebakan(this.nama, this.skor);
}

/// Bobot tiap interval (dalam semiton dari nada dasar).
const _pola = <String, Map<int, double>>{
  '': {0: 1, 4: 1, 7: 0.8},
  'm': {0: 1, 3: 1, 7: 0.8},
  '7': {0: 1, 4: 1, 7: 0.6, 10: 0.9},
  'maj7': {0: 1, 4: 1, 7: 0.6, 11: 0.9},
  'm7': {0: 1, 3: 1, 7: 0.6, 10: 0.9},
  'sus2': {0: 1, 2: 1, 7: 0.8},
  'sus4': {0: 1, 5: 1, 7: 0.8},
  '6': {0: 1, 4: 1, 7: 0.6, 9: 0.9},
  'm6': {0: 1, 3: 1, 7: 0.6, 9: 0.9},
  'add9': {0: 1, 2: 0.8, 4: 1, 7: 0.6},
  'dim': {0: 1, 3: 1, 6: 1},
  'aug': {0: 1, 4: 1, 8: 1},
  '5': {0: 1, 7: 1},
};

const _jarang = {'dim', 'aug', '6', 'm6', 'add9', '5'};

/// Mengubah potongan audio (panjang [jendelaChord]) menjadi 12 nada.
Chroma hitungChroma(List<double> samples, int sampleRate, double a4) {
  final mag = spektrum(samples);
  final hzPerBin = sampleRate / samples.length;
  final dari = 70 ~/ hzPerBin;
  final sampai = 2000 ~/ hzPerBin;

  var teratas = 0.0;
  for (var i = dari; i < sampai; i++) {
    teratas = max(teratas, mag[i]);
  }

  // Cari puncak spektrum: [frekuensi, kekuatan].
  final puncakList = <List<double>>[];
  for (var i = dari; i < sampai; i++) {
    if (mag[i] > mag[i - 1] &&
        mag[i] >= mag[i + 1] &&
        mag[i] > teratas * 0.1) {
      final a = mag[i - 1], b = mag[i], c = mag[i + 1];
      final d = a - 2 * b + c;
      final geser = d == 0 ? 0.0 : 0.5 * (a - c) / d;
      puncakList.add([(i + geser) * hzPerBin, b]);
    }
  }

  // Kurangi harmonik supaya tidak dianggap nada tersendiri.
  for (var i = 0; i < puncakList.length; i++) {
    final f = puncakList[i][0];
    for (var j = i + 1; j < puncakList.length; j++) {
      final q = puncakList[j];
      final k = (q[0] / f).round();
      if (k >= 2 && k <= 8 && (q[0] / (f * k) - 1).abs() < 0.015) {
        q[1] = max(0.0, q[1] - puncakList[i][1] * 0.9 * 2 / k);
      }
    }
  }

  final nada = List<double>.filled(12, 0);
  int? bass;

  for (final p in puncakList) {
    final f = p[0], kuat = p[1];
    if (kuat <= 0) continue;

    final midi = 69 + 12 * log(f / a4) / ln2;
    final n = midi.round();
    if ((midi - n).abs() > 0.4) continue;

    nada[n % 12] += pow(kuat, 0.35).toDouble() * (f < 500 ? 1 : 0.6);
    if (bass == null && kuat > teratas * 0.3) bass = n % 12;
  }

  final maks = nada.reduce(max);
  if (maks > 0) {
    for (var i = 0; i < 12; i++) {
      nada[i] /= maks;
    }
  }
  return Chroma(nada, bass);
}

/// Semua kemungkinan chord, diurutkan dari yang paling cocok.
List<Tebakan> tebakChord(Chroma c) {
  final hasil = <Tebakan>[];
  final panjangNada = sqrt(c.nada.fold<double>(0, (t, v) => t + v * v));

  for (var dasar = 0; dasar < 12; dasar++) {
    for (final e in _pola.entries) {
      var kali = 0.0, panjangPola = 0.0;
      for (final i in e.value.entries) {
        kali += i.value * c.nada[(dasar + i.key) % 12];
        panjangPola += i.value * i.value;
      }

      var skor = kali / (sqrt(panjangPola) * panjangNada + 1e-9);
      if (c.bass == dasar) skor += 0.15;
      if (e.value.length > 3) skor -= 0.02;
      if (_jarang.contains(e.key)) skor -= 0.05;

      hasil.add(Tebakan('${namaNada[dasar]}${e.key}', skor));
    }
  }

  hasil.sort((a, b) => b.skor.compareTo(a.skor));
  return hasil;
}
