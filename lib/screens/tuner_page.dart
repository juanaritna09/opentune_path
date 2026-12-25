
import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../models/tuning.dart';
import '../services/audio_service.dart';
import '../services/rust_tuner.dart';
import '../services/pitch_calculator.dart';
import '../services/settings.dart';
import '../components/headstock_widget.dart';
import '../components/tuning_meter.dart';
import '../services/i18n.dart';

class TunerPage extends StatefulWidget {
  const TunerPage({super.key});

  @override
  State<TunerPage> createState() => _TunerPageState();
}

class _TunerPageState extends State<TunerPage> {
  final AudioService _audio = AudioService();
  final RustTuner _rust =RustTuner();

  StreamSubscription<Uint8List>? _subscription;

  String tuningAktif = 'Standard';

  List<double> buffer = [];

  PitchResult? hasil;

  String pesan = 'pluck';

  bool merekam = false;
  bool sedangMemulai = false;

  double? _cents;
  Timer? _tahan;

  bool manual = false;
  int senarManual = 0;

  void _aturMode(bool nilai, [int? senar]) {
    setState(() {
      manual = nilai;
      if (senar != null) senarManual = senar;
      _kosongkan();
      pesan = 'pluck';
    });
  }

  @override
  void initState() {
    super.initState();
    mulai();
  }

  Future<void> mulai() async {
    if (merekam || sedangMemulai) return;

    sedangMemulai = true;

    try {
      final stream = await _audio.start();

      if (!mounted) {
        await _audio.stop();
        return;
      }

      if (stream == null) {
        setState(() {
          pesan = 'micPermission';
        });
        return;
      }

      setState(() {
        merekam = true;
        pesan = 'micActive';
      });

      _subscription = stream.listen(
        onData,
        onError: (error) {
          if (!mounted) return;

          setState(() {
            pesan = 'micFailed';
            merekam = false;
          });
        },
      );
    } catch (error) {
      if (!mounted) return;

      setState(() {
        pesan = 'micFailed';
        merekam = false;
      });
    } finally {
      sedangMemulai = false;
    }
  }

  void onData(Uint8List bytes) {
    final samples = _audio.decodePcm16(bytes);

    buffer.addAll(samples);

    while (buffer.length >= frameSize) {
      final frame = buffer.sublist(0, frameSize);

      buffer.removeRange(0, frameSize);

      proses(frame);
    }
  }

  void proses(List<double> frame) {
  final frekuensi = _rust.detectPitch(
    frame,
    sampleRate,
  );

  final semua = tunings[tuningAktif]!;

  final result = calculatePitch(
    frekuensi,
    manual ? [semua[senarManual]] : semua,
    maxCents: manual ? 1200 : 250,
  );

  if (!mounted) return;

  if (result == null) {
    // Tahan bacaan terakhir sebentar supaya layar tidak berkedip.
    _tahan ??= Timer(const Duration(milliseconds: 1500), () {
      if (!mounted) return;
      setState(() {
        _kosongkan();
        pesan = 'pluck';
      });
    });
    return;
  }

  _tahan?.cancel();
  _tahan = null;

  setState(() {
    final baru = result.cents.toDouble();
    final lama = _cents;
    final samaNada = hasil?.note == result.note;

    _cents = lama != null && samaNada && (baru - lama).abs() < 20
        ? lama * 0.6 + baru * 0.4
        : baru;
    hasil = result;
  });
}

  void _kosongkan() {
    _tahan?.cancel();
    _tahan = null;
    hasil = null;
    _cents = null;
  }

  double _midi(num n) => n.toDouble();

  String _namaNada(num n) {
    const nama = [
      'C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B',
    ];
    return nama[_midi(n).round() % 12];
  }

  int? get _senarAktif {
    if (manual) return senarManual;

    final h = hasil;
    if (h == null) return null;

    // Frekuensi target = frekuensi terdeteksi dikurangi selisih cent.
    final target = 69 + 12 * log(h.frequency / a4.value) / ln2 - h.cents / 100;
    final senar = tunings[tuningAktif]!;

    var terdekat = 0;
    for (var i = 1; i < senar.length; i++) {
      if ((_midi(senar[i]) - target).abs() <
          (_midi(senar[terdekat]) - target).abs()) {
        terdekat = i;
      }
    }
    return terdekat;
  }

  Future<void> berhenti() async {
    await _subscription?.cancel();
    _subscription = null;

    await _audio.stop();

    if (!mounted) return;

    setState(() {
      buffer.clear();
      _kosongkan();
      merekam = false;
      pesan = 'stopped';
    });
  }

  @override
  void dispose() {
    _tahan?.cancel();
    unawaited(_lepasAudio());
    super.dispose();
  }

  Future<void> _lepasAudio() async {
    await _subscription?.cancel();
    await _audio.stop();
    await _audio.dispose();
  }

  Widget _pilihTuning() {
    return OutlinedButton.icon(
      icon: const Icon(Icons.expand_more),
      label: Text(tuningAktif),
      onPressed: () => showModalBottomSheet(
        context: context,
        builder: (ctx) => ListView(
          children: [
            for (final e in tunings.entries)
              ListTile(
                title: Text(e.key),
                subtitle: Text(e.value.map(noteName).join('  ')),
                selected: e.key == tuningAktif,
                onTap: () {
                  setState(() {
                    tuningAktif = e.key;
                    _kosongkan();
                  });
                  Navigator.pop(ctx);
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _modeSwitch() {
    return SegmentedButton<bool>(
      segments: [
        ButtonSegment(value: false, label: Text(t('auto'))),
        ButtonSegment(value: true, label: Text(t('manual'))),
      ],
      selected: {manual},
      onSelectionChanged: (s) => _aturMode(s.first),
    );
  }

  Widget _headstock() {
    return HeadstockWidget(
      activeString: _senarAktif,
      labels: [for (final n in tunings[tuningAktif]!) _namaNada(n)],
      activeColor:
          manual && _cents == null ? warnaMeleset : warnaStatus(_cents),
      onTapString: (i) => _aturMode(true, i),
    );
  }

  Widget _meter() {
    return TuningMeter(
      note: hasil?.note,
      frequency: hasil?.frequency.toDouble(),
      cents: _cents,
      pesan: t(pesan),
    );
  }

  Widget _tombol() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton.icon(
        onPressed: sedangMemulai ? null : (merekam ? berhenti : mulai),
        icon: Icon(merekam ? Icons.stop : Icons.mic),
        label: Text(merekam ? t('stop') : t('startTuning')),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // AppBar dan sidebar ada di HomeShell.
    return SafeArea(
      child: OrientationBuilder(
          builder: (context, orientation) {
            if (orientation == Orientation.landscape) {
              return Row(
                children: [
                  Expanded(child: _headstock()),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(8, 0, 16, 8),
                      child: Column(
                        children: [
                          _pilihTuning(),
                          _modeSwitch(),
                          Expanded(
                            child: LayoutBuilder(
                              builder: (context, c) => FittedBox(
                                fit: BoxFit.scaleDown,
                                child: SizedBox(
                                  width: c.maxWidth,
                                  child: _meter(),
                                ),
                              ),
                            ),
                          ),
                          _tombol(),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            }

            return Column(
              children: [
                _pilihTuning(),
                _modeSwitch(),
                Expanded(child: _headstock()),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  child: Column(
                    children: [
                      _meter(),
                      const SizedBox(height: 14),
                      _tombol(),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
    );
  }
}
