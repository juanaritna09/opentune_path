import 'package:material_ui/material_ui.dart';

import 'calibration_page.dart';
import 'chord_detect_page.dart';
import 'chords_page.dart';
import 'chromatic_lab_page.dart';
import 'fretboard_page.dart';
import 'language_page.dart';
import 'metronome_page.dart';
import 'theme_page.dart';
import 'tuner_page.dart';
import '../services/i18n.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _halaman = 0;

  static const _menu = <(String, IconData)>[
    ('tuner', Icons.tune),
    ('metronome', Icons.timer_outlined),
    ('chordGuide', Icons.library_music_outlined),
    ('chordDetect', Icons.hearing),
    ('fretboard', Icons.grid_on),
    ('lab', Icons.graphic_eq),
    ('calibration', Icons.settings_input_component),
    ('theme', Icons.palette_outlined),
    ('language', Icons.language),
  ];

  // Hanya halaman aktif yang dibuat, supaya mikrofon halaman lain dilepas.
  Widget _isi() => switch (_halaman) {
        0 => const TunerPage(),
        1 => const MetronomePage(),
        2 => const ChordsPage(),
        3 => const ChordDetectPage(),
        4 => const FretboardPage(),
        5 => const ChromaticLabPage(),
        6 => const CalibrationPage(),
        7 => const ThemePage(),
        _ => const LanguagePage(),
      };

  @override
  Widget build(BuildContext context) {
    // Judul dan menu ikut berubah saat bahasa diganti.
    return ValueListenableBuilder<String>(
      valueListenable: bahasa,
      builder: (context, _, _) => _bangun(context),
    );
  }

  Widget _bangun(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(t(_menu[_halaman].$1)),
        backgroundColor: Colors.transparent,
      ),
      drawer: Drawer(
        child: SafeArea(
          child: ListView(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Image.asset(
                  'assets/logo.png',
                  height: 120,
                  errorBuilder: (_, _, _) => const SizedBox(height: 16),
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 4, 20, 20),
                child: Text(
                  'OpenTune Path',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                ),
              ),
              for (var i = 0; i < _menu.length; i++)
                ListTile(
                  leading: Icon(_menu[i].$2),
                  title: Text(t(_menu[i].$1)),
                  selected: i == _halaman,
                  onTap: () {
                    Navigator.pop(context);
                    setState(() => _halaman = i);
                  },
                ),
            ],
          ),
        ),
      ),
      // Kunci baru saat bahasa berganti, supaya isi digambar ulang.
      body: KeyedSubtree(key: ValueKey(bahasa.value), child: _isi()),
    );
  }
}
