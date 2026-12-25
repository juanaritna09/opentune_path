import 'package:material_ui/material_ui.dart';

import '../models/tuning.dart';
import '../services/pitch_calculator.dart';
import '../services/i18n.dart';

class FretboardPage extends StatefulWidget {
  const FretboardPage({super.key});

  @override
  State<FretboardPage> createState() => _FretboardPageState();
}

class _FretboardPageState extends State<FretboardPage> {
  static const _nama = [
    'C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B',
  ];
  static const _jumlahFret = 15;

  String tuning = 'Standard';
  int? pilihan; // 0..11, null = semua nada

  Widget _sel(int midi, int fret) {
    final kelas = midi % 12;
    final cocok = pilihan == null || pilihan == kelas;

    return Container(
      width: 46,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        border: Border(
          right: BorderSide(
            color: const Color(0xFF8C8F96),
            width: fret == 0 ? 5 : 1.5,
          ),
        ),
      ),
      child: Container(
        width: 32,
        height: 32,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: cocok && pilihan != null
              ? Theme.of(context).colorScheme.primary
              : const Color(0xFF232833),
        ),
        child: Text(
          cocok ? (pilihan == null ? _nama[kelas] : noteName(midi)) : '',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: pilihan == null ? Colors.white : Colors.black,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final senar = tunings[tuning]!;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          DropdownButton<String>(
            isExpanded: true,
            value: tuning,
            items: [
              for (final t in tunings.keys)
                DropdownMenuItem(value: t, child: Text(t)),
            ],
            onChanged: (v) => setState(() => tuning = v!),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              ChoiceChip(
                label: Text(t('all')),
                selected: pilihan == null,
                onSelected: (_) => setState(() => pilihan = null),
              ),
              for (var i = 0; i < 12; i++)
                ChoiceChip(
                  label: Text(_nama[i]),
                  selected: pilihan == i,
                  onSelected: (_) => setState(() => pilihan = i),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Directionality(
            textDirection: TextDirection.ltr,
            child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Column(
              children: [
                // Senar 1 di atas, seperti tablatur.
                for (var s = 5; s >= 0; s--)
                  Row(
                    children: [
                      for (var f = 0; f <= _jumlahFret; f++)
                        _sel(senar[s] + f, f),
                    ],
                  ),
                Row(
                  children: [
                    for (var f = 0; f <= _jumlahFret; f++)
                      SizedBox(
                        width: 46,
                        child: Text('$f', textAlign: TextAlign.center),
                      ),
                  ],
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }
}
