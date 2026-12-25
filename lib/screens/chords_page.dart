import 'package:material_ui/material_ui.dart';

import '../components/chord_diagram.dart';
import '../models/chords.dart';
import '../services/i18n.dart';

class ChordsPage extends StatelessWidget {
  const ChordsPage({super.key});

  // Nada yang berbunyi pada tuning standar, senar 6 → 1.
  String _nada(Chord c) {
    const buka = [40, 45, 50, 55, 59, 64];
    const nama = [
      'C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B',
    ];
    return [
      for (var i = 0; i < 6; i++)
        if (c.fret[i] >= 0) nama[(buka[i] + c.fret[i]) % 12],
    ].join('  ');
  }

  void _perbesar(BuildContext context, Chord c) {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(c.nama, textAlign: TextAlign.center),
        content: SizedBox(
          width: 280,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ChordDiagram(c),
                const SizedBox(height: 12),
                Text(t('notes', _nada(c)), textAlign: TextAlign.center),
                const SizedBox(height: 8),
                Text(
                  '${t('fingers')}\n${t('legend')}',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: daftarChord.length,
      child: Column(
        children: [
          TabBar(
            tabs: [
              for (final k in daftarChord.keys)
                Tab(
                  text: t(switch (k) {
                    'Terbuka' => 'catOpen',
                    'Gantung' => 'catBarre',
                    _ => 'catColor',
                  }),
                ),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                for (final list in daftarChord.values)
                  GridView.extent(
                    maxCrossAxisExtent: 200,
                    childAspectRatio: 0.72,
                    padding: const EdgeInsets.all(12),
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    children: [
                      for (final c in list)
                        Card(
                          child: InkWell(
                            onTap: () => _perbesar(context, c),
                            child: Column(
                              children: [
                                const SizedBox(height: 8),
                                Text(
                                  c.nama,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Expanded(child: Center(child: ChordDiagram(c))),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
