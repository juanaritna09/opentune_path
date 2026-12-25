class Chord {
  final String nama;

  /// Fret senar 6 → 1. -1 = tidak dibunyikan, 0 = senar lepas.
  final List<int> fret;

  /// Jari: 1 telunjuk, 2 tengah, 3 manis, 4 kelingking, 0 tanpa jari.
  final List<int> jari;

  const Chord(this.nama, this.fret, this.jari);
}

const Map<String, List<Chord>> daftarChord = {
  'Terbuka': [
    Chord('C', [-1, 3, 2, 0, 1, 0], [0, 3, 2, 0, 1, 0]),
    Chord('A', [-1, 0, 2, 2, 2, 0], [0, 0, 1, 2, 3, 0]),
    Chord('G', [3, 2, 0, 0, 0, 3], [2, 1, 0, 0, 0, 3]),
    Chord('E', [0, 2, 2, 1, 0, 0], [0, 2, 3, 1, 0, 0]),
    Chord('D', [-1, -1, 0, 2, 3, 2], [0, 0, 0, 1, 3, 2]),
    Chord('Am', [-1, 0, 2, 2, 1, 0], [0, 0, 2, 3, 1, 0]),
    Chord('Em', [0, 2, 2, 0, 0, 0], [0, 2, 3, 0, 0, 0]),
    Chord('Dm', [-1, -1, 0, 2, 3, 1], [0, 0, 0, 2, 3, 1]),
  ],
  'Gantung': [
    Chord('F', [1, 3, 3, 2, 1, 1], [1, 3, 4, 2, 1, 1]),
    Chord('Fm', [1, 3, 3, 1, 1, 1], [1, 3, 4, 1, 1, 1]),
    Chord('B', [-1, 2, 4, 4, 4, 2], [0, 1, 2, 3, 4, 1]),
    Chord('Bm', [-1, 2, 4, 4, 3, 2], [0, 1, 3, 4, 2, 1]),
  ],
  'Warna': [
    Chord('G7', [3, 2, 0, 0, 0, 1], [3, 2, 0, 0, 0, 1]),
    Chord('C7', [-1, 3, 2, 3, 1, 0], [0, 3, 2, 4, 1, 0]),
    Chord('E7', [0, 2, 0, 1, 0, 0], [0, 2, 0, 1, 0, 0]),
    Chord('A7', [-1, 0, 2, 0, 2, 0], [0, 0, 2, 0, 3, 0]),
    Chord('D7', [-1, -1, 0, 2, 1, 2], [0, 0, 0, 2, 1, 3]),
    Chord('Cmaj7', [-1, 3, 2, 0, 0, 0], [0, 3, 2, 0, 0, 0]),
    Chord('Fmaj7', [-1, -1, 3, 2, 1, 0], [0, 0, 3, 2, 1, 0]),
    Chord('Am7', [-1, 0, 2, 0, 1, 0], [0, 0, 2, 0, 1, 0]),
    Chord('Em7', [0, 2, 0, 0, 0, 0], [0, 2, 0, 0, 0, 0]),
    Chord('Dsus2', [-1, -1, 0, 2, 3, 0], [0, 0, 0, 1, 3, 0]),
    Chord('Dsus4', [-1, -1, 0, 2, 3, 3], [0, 0, 0, 1, 3, 4]),
    Chord('Asus4', [-1, 0, 2, 2, 3, 0], [0, 0, 1, 2, 3, 0]),
  ],
};
