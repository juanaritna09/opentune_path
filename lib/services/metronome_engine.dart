import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_soloud/flutter_soloud.dart';

enum Tekanan { aksen, biasa, diam }

/// Membuat satu birama sebagai WAV lalu memutarnya berulang.
/// Jarak antar ketukan presisi sampai tingkat sampel.
class MetronomeEngine {
  static const _rate = 44100;

  AudioSource? _sumber;
  SoundHandle? _suara;
  int _nomor = 0;
  Future<void> _antrian = Future.value();

  Duration _lamaKetuk = Duration.zero;

  /// Ketukan yang sedang berbunyi (mulai 0), null kalau berhenti.
  int? get ketukan {
    final suara = _suara;
    if (suara == null || _lamaKetuk == Duration.zero) return null;
    final posisi = SoLoud.instance.getPosition(suara);
    return posisi.inMicroseconds ~/ _lamaKetuk.inMicroseconds;
  }

  Future<void> putar(int bpm, List<Tekanan> pola) {
    final salinan = List<Tekanan>.of(pola);
    return _antre(() async {
      await _lepas();
      if (!SoLoud.instance.isInitialized) await SoLoud.instance.init();
      _lamaKetuk = Duration(microseconds: 60000000 ~/ bpm);
      _sumber = await SoLoud.instance.loadMem(
        'birama_${_nomor++}.wav',
        _wav(bpm, salinan),
      );
      _suara = SoLoud.instance.play(_sumber!, looping: true);
    });
  }

  Future<void> berhenti() => _antre(_lepas);

  // Perintah dijalankan bergiliran supaya tidak saling tabrak.
  Future<void> _antre(Future<void> Function() kerja) {
    _antrian = _antrian.then((_) => kerja()).catchError((Object _) {});
    return _antrian;
  }

  Future<void> _lepas() async {
    final suara = _suara;
    final sumber = _sumber;
    _suara = null;
    _sumber = null;
    if (suara != null) await SoLoud.instance.stop(suara);
    if (sumber != null) await SoLoud.instance.disposeSource(sumber);
  }

  Uint8List _wav(int bpm, List<Tekanan> pola) {
    final perKetuk = (_rate * 60 / bpm).round();
    final total = perKetuk * pola.length;
    final data = ByteData(44 + total * 2);

    void teks(int di, String s) {
      for (var i = 0; i < s.length; i++) {
        data.setUint8(di + i, s.codeUnitAt(i));
      }
    }

    teks(0, 'RIFF');
    data.setUint32(4, 36 + total * 2, Endian.little);
    teks(8, 'WAVE');
    teks(12, 'fmt ');
    data.setUint32(16, 16, Endian.little);
    data.setUint16(20, 1, Endian.little);
    data.setUint16(22, 1, Endian.little);
    data.setUint32(24, _rate, Endian.little);
    data.setUint32(28, _rate * 2, Endian.little);
    data.setUint16(32, 2, Endian.little);
    data.setUint16(34, 16, Endian.little);
    teks(36, 'data');
    data.setUint32(40, total * 2, Endian.little);

    final panjangKlik = (_rate * 0.04).round();
    for (var k = 0; k < pola.length; k++) {
      if (pola[k] == Tekanan.diam) continue;
      final aksen = pola[k] == Tekanan.aksen;
      final hz = aksen ? 1600.0 : 1000.0;
      final keras = aksen ? 0.95 : 0.55;

      for (var i = 0; i < panjangKlik && i < perKetuk; i++) {
        final nilai = sin(2 * pi * hz * i / _rate) * exp(-i / 300) * keras;
        data.setInt16(
          44 + (k * perKetuk + i) * 2,
          (nilai * 32767).round(),
          Endian.little,
        );
      }
    }
    return data.buffer.asUint8List();
  }
}
