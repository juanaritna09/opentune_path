import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../components/chord_diagram.dart';
import '../models/chords.dart';
import '../models/tuning.dart';
import '../services/audio_service.dart';
import '../services/chord_detector.dart';
import '../services/settings.dart';
import '../services/i18n.dart';

const _hijau = Color(0xFF3DDC84);
const _kuning = Color(0xFFF2B84B);

class ChordDetectPage extends StatefulWidget {
  const ChordDetectPage({super.key});

  @override
  State<ChordDetectPage> createState() => _ChordDetectPageState();
}

class _ChordDetectPageState extends State<ChordDetectPage> {
  final _audio = AudioService();
  StreamSubscription<Uint8List>? _langganan;

  final List<double> _buffer = [];
  final List<List<double>> _riwayat = [];

  Chroma? _chroma;
  bool cek = false;
  String pesan = 'strum';

  final List<Chord> _semua = [for (final l in daftarChord.values) ...l];
  late Chord _target = _semua.first;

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

    while (_buffer.length >= jendelaChord) {
      final potongan = _buffer.sublist(0, jendelaChord);
      _buffer.removeRange(0, jendelaChord ~/ 2);

      // Saat hening, hasil terakhir tetap ditampilkan.
      final rms = sqrt(
        potongan.fold<double>(0, (t, v) => t + v * v) / potongan.length,
      );
      if (rms < 0.01) {
        _riwayat.clear();
        continue;
      }

      final baru = hitungChroma(potongan, sampleRate, a4.value);
      _riwayat.add(baru.nada);
      if (_riwayat.length > 3) _riwayat.removeAt(0);

      final rata = [
        for (var i = 0; i < 12; i++)
          _riwayat.fold<double>(0, (t, r) => t + r[i]) / _riwayat.length,
      ];

      if (!mounted) return;
      setState(() => _chroma = Chroma(rata, baru.bass));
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

  String _nadaTerdengar(Chroma c) => [
        for (var i = 0; i < 12; i++)
          if (c.nada[i] > 0.5) namaNada[i],
      ].join('  ');

  Widget _besar(String teks, Color warna) => FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          teks,
          style: TextStyle(
            fontSize: 72,
            fontWeight: FontWeight.w800,
            color: warna,
          ),
        ),
      );

  List<Widget> _bebas() {
    final c = _chroma;
    if (c == null) {
      return [_besar('--', Colors.white), Center(child: Text(t(pesan)))];
    }

    final jumlah = c.nada.where((v) => v > 0.5).length;
    final tebakan = tebakChord(c);
    final dikenali = jumlah >= 2 && tebakan.first.skor >= 0.8;

    return [
      _besar(
        jumlah < 2
            ? t('singleNote')
            : (dikenali ? tebakan.first.nama : t('unknown')),
        dikenali ? _hijau : _kuning,
      ),
      Text(
        t('heard', _nadaTerdengar(c)),
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 18),
      ),
      if (dikenali) ...[
        const SizedBox(height: 20),
        Text(t('others'), textAlign: TextAlign.center),
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          children: [
            for (final t in tebakan.skip(1).take(2)) Chip(label: Text(t.nama)),
          ],
        ),
      ],
    ];
  }

  List<Widget> _cekChord() {
    const buka = [40, 45, 50, 55, 59, 64];
    final harus = <int>{
      for (var i = 0; i < 6; i++)
        if (_target.fret[i] >= 0) (buka[i] + _target.fret[i]) % 12,
    };
    final c = _chroma;

    bool ada(int n) => c != null && c.nada[n] > 0.3;

    final asing = [
      for (var i = 0; i < 12; i++)
        if (c != null && !harus.contains(i) && c.nada[i] > 0.7) namaNada[i],
    ];
    final benar = c != null && harus.every(ada) && asing.isEmpty;

    return [
      DropdownButton<Chord>(
        isExpanded: true,
        value: _target,
        items: [
          for (final chord in _semua)
            DropdownMenuItem(value: chord, child: Text(chord.nama)),
        ],
        onChanged: (v) => setState(() {
          _target = v!;
          _chroma = null;
          _riwayat.clear();
          _buffer.clear();
        }),
      ),
      Center(child: SizedBox(height: 220, child: ChordDiagram(_target))),
      _besar(
        c == null ? '--' : (benar ? t('correct') : t('notYet')),
        c == null ? Colors.white : (benar ? _hijau : _kuning),
      ),
      Wrap(
        alignment: WrapAlignment.center,
        spacing: 8,
        children: [
          for (final n in harus)
            Chip(
              avatar: Icon(
                ada(n) ? Icons.check_circle : Icons.circle_outlined,
                color: ada(n) ? _hijau : Colors.grey,
              ),
              label: Text(namaNada[n]),
            ),
        ],
      ),
      if (asing.isNotEmpty)
        Text(
          t('outside', asing.join(', ')),
          textAlign: TextAlign.center,
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(value: false, label: Text(t('freeDetect'))),
              ButtonSegment(value: true, label: Text(t('checkChord'))),
            ],
            selected: {cek},
            onSelectionChanged: (s) => setState(() => cek = s.first),
          ),
          const SizedBox(height: 24),
          ...(cek ? _cekChord() : _bebas()),
        ],
      ),
    );
  }
}
