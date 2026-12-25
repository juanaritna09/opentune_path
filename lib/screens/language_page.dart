import 'package:material_ui/material_ui.dart';

import '../services/i18n.dart';

class LanguagePage extends StatelessWidget {
  const LanguagePage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ValueListenableBuilder<String>(
        valueListenable: bahasa,
        builder: (context, aktif, _) => ListView(
          children: [
            for (final e in daftarBahasa.entries)
              ListTile(
                title: Text(e.value),
                selected: e.key == aktif,
                trailing: e.key == aktif ? const Icon(Icons.check) : null,
                onTap: () => simpanBahasa(e.key),
              ),
          ],
        ),
      ),
    );
  }
}
