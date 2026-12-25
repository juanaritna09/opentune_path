import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../services/metronome_engine.dart';
import '../services/i18n.dart';

class MetronomePage extends StatefulWidget {
  const MetronomePage({super.key});

  @override
  State<MetronomePage> createState() => _MetronomePageState();
}

class _MetronomePageState extends State<MetronomePage> {
  static const _birama = <String, int>{
    '2/4': 2,
    '3/4': 3,
    '4/4': 4,
    '5/4': 5,
    '6/8': 6,
    '7/8': 7,
  };

  final _mesin = MetronomeEngine();
  Timer? _layar;
  DateTime? _ketukTerakhir;

  int bpm = 90;
  String tanda = '4/4';
  List<Tekanan> pola = _polaAwal('4/4');
  bool jalan = false;
  int? aktif;

  static List<Tekanan> _polaAwal(String tanda) => [
        for (var i = 0; i < _birama[tanda]!; i++)
          i == 0 || (tanda == '6/8' && i == 3) ? Tekanan.aksen : Tekanan.biasa,
      ];

  @override
  void dispose() {
    _layar?.cancel();
    _mesin.berhenti();
    super.dispose();
  }

  void _terapkan() {
    if (jalan) _mesin.putar(bpm, pola);
  }

  void _aturBpm(int nilai) {
    setState(() => bpm = nilai.clamp(40, 240).toInt());
  }

  void _mulaiBerhenti() {
    setState(() {
      jalan = !jalan;
      aktif = null;
    });
    _layar?.cancel();

    if (!jalan) {
      _mesin.berhenti();
      return;
    }

    _terapkan();
    _layar = Timer.periodic(const Duration(milliseconds: 30), (_) {
      final sekarang = _mesin.ketukan;
      if (mounted && sekarang != aktif) setState(() => aktif = sekarang);
    });
  }

  // Ketuk beberapa kali sesuai tempo lagu.
  void _tapTempo() {
    final sekarang = DateTime.now();
    final lalu = _ketukTerakhir;
    _ketukTerakhir = sekarang;
    if (lalu == null) return;

    final jeda = sekarang.difference(lalu).inMilliseconds;
    if (jeda < 250 || jeda > 1500) return;

    _aturBpm((60000 / jeda).round());
    _terapkan();
  }

  @override
  Widget build(BuildContext context) {
    final warna = Theme.of(context).colorScheme.primary;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            '$bpm',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 88, fontWeight: FontWeight.w800),
          ),
          const Text('BPM', textAlign: TextAlign.center),
          Row(
            children: [
              IconButton.filledTonal(
                onPressed: () {
                  _aturBpm(bpm - 1);
                  _terapkan();
                },
                icon: const Icon(Icons.remove),
              ),
              Expanded(
                child: Slider(
                  min: 40,
                  max: 240,
                  value: bpm.toDouble(),
                  onChanged: (v) => _aturBpm(v.round()),
                  onChangeEnd: (_) => _terapkan(),
                ),
              ),
              IconButton.filledTonal(
                onPressed: () {
                  _aturBpm(bpm + 1);
                  _terapkan();
                },
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            children: [
              for (final nama in _birama.keys)
                ChoiceChip(
                  label: Text(nama),
                  selected: nama == tanda,
                  onSelected: (_) {
                    setState(() {
                      tanda = nama;
                      pola = _polaAwal(nama);
                    });
                    _terapkan();
                  },
                ),
            ],
          ),
          const SizedBox(height: 24),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            runSpacing: 10,
            children: [
              for (var i = 0; i < pola.length; i++)
                GestureDetector(
                  onTap: () {
                    setState(() {
                      pola[i] = Tekanan.values[(pola[i].index + 1) % 3];
                    });
                    _terapkan();
                  },
                  child: Container(
                    width: 42,
                    height: 42,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: aktif == i
                          ? Colors.white
                          : switch (pola[i]) {
                              Tekanan.aksen => warna,
                              Tekanan.biasa => const Color(0xFF3A4150),
                              Tekanan.diam => Colors.transparent,
                            },
                      border: Border.all(color: const Color(0xFF59606E)),
                    ),
                    child: Text(
                      '${i + 1}',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: aktif == i || pola[i] == Tekanan.aksen
                            ? Colors.black
                            : Colors.white,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            t('tapCircle'),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _mulaiBerhenti,
            icon: Icon(jalan ? Icons.stop : Icons.play_arrow),
            label: Text(jalan ? t('stop') : t('start')),
          ),
          const SizedBox(height: 8),
          OutlinedButton(onPressed: _tapTempo, child: Text(t('tapTempo'))),
        ],
      ),
    );
  }
}
