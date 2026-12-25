import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Frekuensi referensi A4, dipakai semua halaman.
final ValueNotifier<double> a4 = ValueNotifier(440);

/// Pilihan palet warna aplikasi.
class Palet {
  final String nama;
  final Color aksen;
  final Color latar;
  final Color kartu;

  const Palet(this.nama, this.aksen, this.latar, this.kartu);
}

const daftarPalet = [
  Palet('Amber', Color(0xFFF2B84B), Color(0xFF0E1116), Color(0xFF171B23)),
  Palet('Hijau OP', Color(0xFF8FD65F), Color(0xFF000000), Color(0xFF141A12)),
  Palet('Biru Laut', Color(0xFF5BC0EB), Color(0xFF0A131C), Color(0xFF132230)),
  Palet('Ungu', Color(0xFFB794F6), Color(0xFF120E1A), Color(0xFF1E1829)),
  Palet('Merah', Color(0xFFFF7A70), Color(0xFF160E0E), Color(0xFF241817)),
  Palet('Krem', Color(0xFFF7E9C3), Color(0xFF14120E), Color(0xFF211E17)),
];

final ValueNotifier<Palet> palet = ValueNotifier(daftarPalet.first);

const double a4Min = 400;
const double a4Max = 480;

Future<void> muatPengaturan() async {
  final prefs = await SharedPreferences.getInstance();
  a4.value = prefs.getDouble('a4') ?? 440;
  final nama = prefs.getString('palet');
  palet.value = daftarPalet.firstWhere(
    (p) => p.nama == nama,
    orElse: () => daftarPalet.first,
  );
}

Future<void> simpanA4(double nilai) async {
  a4.value = nilai.clamp(a4Min, a4Max).toDouble();
  final prefs = await SharedPreferences.getInstance();
  await prefs.setDouble('a4', a4.value);
}

Future<void> simpanPalet(Palet pilihan) async {
  palet.value = pilihan;
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('palet', pilihan.nama);
}
