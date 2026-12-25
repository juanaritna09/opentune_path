import 'package:material_ui/material_ui.dart';

import 'screens/home_shell.dart';
import 'services/settings.dart';
import 'services/i18n.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await muatPengaturan();
  await muatBahasa();
  runApp(const OpenTuneApp());
}

class OpenTuneApp extends StatelessWidget {
  const OpenTuneApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([palet, bahasa]),
      builder: (context, _) {
        final p = palet.value;
        return MaterialApp(
        title: 'OpenTune Path',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: p.aksen,
            brightness: Brightness.dark,
          ).copyWith(
            primary: p.aksen,
            onPrimary: Colors.black,
            surface: p.latar,
            surfaceContainer: p.kartu,
          ),
          scaffoldBackgroundColor: p.latar,
          drawerTheme: DrawerThemeData(backgroundColor: p.kartu),
        ),
        // Bahasa Arab ditulis dari kanan ke kiri.
        builder: (context, child) => Directionality(
          textDirection:
              bahasa.value == 'ar' ? TextDirection.rtl : TextDirection.ltr,
          child: child!,
        ),
        home: const HomeShell(),
        );
      },
    );
  }
}
