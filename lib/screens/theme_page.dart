import 'package:material_ui/material_ui.dart';

import '../services/settings.dart';
import '../services/i18n.dart';

class ThemePage extends StatelessWidget {
  const ThemePage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ValueListenableBuilder<Palet>(
        valueListenable: palet,
        builder: (context, aktif, _) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (final p in daftarPalet)
              Card(
                color: p.kartu,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: p == aktif ? p.aksen : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: ListTile(
                  leading: CircleAvatar(backgroundColor: p.aksen),
                  title: Text(t(switch (p.nama) {
                    'Hijau OP' => 'green',
                    'Biru Laut' => 'blue',
                    'Ungu' => 'purple',
                    'Merah' => 'red',
                    'Krem' => 'cream',
                    _ => p.nama,
                  })),
                  trailing: p == aktif
                      ? Icon(Icons.check_circle, color: p.aksen)
                      : null,
                  onTap: () => simpanPalet(p),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
