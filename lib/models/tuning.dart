
const int sampleRate = 44100;
const int frameSize = 4096;

// Urutan nada: senar 6 → senar 1
const Map<String, List<int>> tunings = {
  // Standar
  'Standard': [40, 45, 50, 55, 59, 64],
  'Half Step Down': [39, 44, 49, 54, 58, 63],
  'D Standard': [38, 43, 48, 53, 57, 62],
  'C# Standard': [37, 42, 47, 52, 56, 61],
  'C Standard': [36, 41, 46, 51, 55, 60],
  'Half Step Up': [41, 46, 51, 56, 60, 65],
  'Full Step Up': [42, 47, 52, 57, 61, 66],
  // Drop
  'Drop D': [38, 45, 50, 55, 59, 64],
  'Double Drop D': [38, 45, 50, 55, 59, 62],
  'Drop C#': [37, 44, 49, 54, 58, 63],
  'Drop C': [36, 43, 48, 53, 57, 62],
  'Drop B': [35, 42, 47, 52, 56, 61],
  // Open
  'Open D': [38, 45, 50, 54, 57, 62],
  'Open D Minor': [38, 45, 50, 53, 57, 62],
  'Open E': [40, 47, 52, 56, 59, 64],
  'Open E Minor': [40, 47, 52, 55, 59, 64],
  'Open G': [38, 43, 50, 55, 59, 62],
  'Open G Minor': [38, 43, 50, 55, 58, 62],
  'Open A': [40, 45, 52, 57, 61, 64],
  'Open A Minor': [40, 45, 52, 57, 60, 64],
  'Open C': [36, 43, 48, 55, 60, 64],
  'Open C Minor': [36, 43, 48, 55, 60, 63],
  'Open C6': [36, 45, 48, 55, 60, 64],
  'Open F': [41, 45, 48, 53, 60, 65],
  // Modal
  'DADGAD': [38, 45, 50, 55, 57, 62],
  'DADEAD': [38, 45, 50, 52, 57, 62],
  'DADDAD': [38, 45, 50, 50, 57, 62],
  'DGDGCD': [38, 43, 50, 55, 60, 62],
  'CGDGCD': [36, 43, 50, 55, 60, 62],
  'CGCGCD': [36, 43, 48, 55, 60, 62],
  'EADEAE': [40, 45, 50, 52, 57, 64],
  // Reguler
  'All Fourths': [40, 45, 50, 55, 60, 65],
  'All Fifths': [36, 43, 50, 57, 64, 71],
  'Major Thirds': [40, 44, 48, 52, 56, 60],
  'Augmented Fourths': [36, 42, 48, 54, 60, 66],
  'New Standard': [36, 43, 50, 57, 64, 67],
  // Lainnya
  'Nashville': [52, 57, 62, 67, 59, 64],
  'Baritone B': [35, 40, 45, 50, 54, 59],
};
