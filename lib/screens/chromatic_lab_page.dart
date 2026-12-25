import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../components/lab_painters.dart';
import '../components/tuning_meter.dart';
import '../models/tuning.dart';
import '../services/audio_service.dart';
import '../services/fft.dart';
import '../services/pitch_calculator.dart';
import '../services/rust_tuner.dart';
import '../services/settings.dart';
import '../services/i18n.dart';

class ChromaticLabPage extends StatefulWidget {
  const ChromaticLabPage({super.key});

  @override
  State<ChromaticLabPage> createState() => _ChromaticLabPageState();
}

class _ChromaticLabPageState extends State<ChromaticLabPage> {
  static const _panjangRiwayat = 150;
  static const _hzPerBin = sampleRate / frameSize;

  final _audio = AudioService();
  final _rust = RustTuner();
  StreamSubscription<Uint8List>? _langganan;

  final List<double> _buffer = [];
  final List<double?> _riwayat = [];

  List<double> _frame = const [];
  Float64List _mag = Float64List(0);
  double? _hz;
  double? _puncak;
  String pesan = 'playNote';

  @override
  void initState() {
    super.initState();
    _mulai();
  }

  Future<void> _mulai() async {
    try {
      final stream = await _audio.start();
      if (!mounted) {
        await _audio.stop();
        return;
      }
      if (stream == null) {
        setState(() => pesan = 'micPermission');
        return;
      }
      _langganan = stream.listen(_terima);
    } catch (_) {
      if (mounted) setState(() => pesan = 'micFailed');
    }
  }

  void _terima(Uint8List bytes) {
    _buffer.addAll(_audio.decodePcm16(bytes));

    while (_buffer.length >= frameSize) {
      final frame = _buffer.sublist(0, frameSize);
      _buffer.removeRange(0, frameSize);

      final hz = _rust.detectPitch(frame, sampleRate);
      final mag = spektrum(frame);
      if (!mounted) return;

      setState(() {
        _frame = frame;
        _mag = mag;
        _hz = hz > 0 ? hz : null;
        _puncak = puncak(mag, _hzPerBin);

        _riwayat.add(hz > 0 ? 69 + 12 * log(hz / a4.value) / ln2 : null);
        if (_riwayat.length > _panjangRiwayat) _riwayat.removeAt(0);
      });
    }
  }

  @override
  void dispose() {
    unawaited(_lepas());
    super.dispose();
  }

  Future<void> _lepas() async {
    await _langganan?.cancel();
    await _audio.stop();
    await _audio.dispose();
  }

  Widget _grafik(String judul, CustomPainter painter) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 6),
          child: Text(judul,
              style: const TextStyle(fontWeight: FontWeight.w700)),
        ),
        SizedBox(height: 180, child: CustomPaint(painter: painter)),
      ],
    );
  }

  String _angka(double? hz) =>
      hz == null ? '--' : '${hz.toStringAsFixed(2)} Hz';

  Widget _tuner() {
    final hz = _hz;
    int? midi;
    double? cents;
    if (hz != null) {
      midi = (69 + 12 * log(hz / a4.value) / ln2).round();
      cents = calculateCents(hz, midiToHz(midi));
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TuningMeter(
          note: midi == null ? null : noteName(midi),
          frequency: hz,
          cents: cents,
          pesan: t(pesan),
        ),
        const SizedBox(height: 16),
        Text(t('liveFreq', _angka(hz)), textAlign: TextAlign.center),
        Text('A4 = ${a4.value.toStringAsFixed(1)} Hz',
            textAlign: TextAlign.center),
      ],
    );
  }

  Widget _spektrum(Color warna) {
    final dasar = _hz;
    final kuat = dasar == null || _mag.isEmpty
        ? const <double>[]
        : harmonik(_mag, _hzPerBin, dasar);
    final maks = kuat.isEmpty ? 0.0 : kuat.reduce(max);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(t('peak', _angka(_puncak)),
            style: const TextStyle(fontSize: 18)),
        _grafik(t('spectrum'),
            SpectrumPainter(_mag, _hzPerBin, warna)),
        Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 6),
          child: Text(
            t('harmonics'),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        if (kuat.isEmpty) Text(t('noFundamental')),
        for (var i = 0; i < kuat.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              children: [
                SizedBox(
                  width: 110,
                  child: Text(
                      '${i + 1}× ${(dasar! * (i + 1)).toStringAsFixed(0)} Hz'),
                ),
                Expanded(
                  child: LinearProgressIndicator(
                    value: maks == 0 ? 0 : kuat[i] / maks,
                    minHeight: 10,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _riwayatPitch(Color warna) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _grafik(
          t('history'),
          HistoryPainter(_riwayat, warna, _panjangRiwayat),
        ),
        _grafik(t('waveform'), WaveformPainter(_frame, warna)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final warna = Theme.of(context).colorScheme.primary;

    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          TabBar(
            tabs: [
              Tab(text: t('tuner')),
              Tab(text: t('tabSpectrum')),
              Tab(text: t('tabHistory')),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [_tuner(), _spektrum(warna), _riwayatPitch(warna)],
            ),
          ),
        ],
      ),
    );
  }
}
