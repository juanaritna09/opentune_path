# Jalankan dari folder utama proyek: python buat_ikon.py
from pathlib import Path
from PIL import Image

sumber = Path('assets/icon')
res = Path('android/app/src/main/res')
if not res.is_dir():
    raise SystemExit('Jalankan dari folder utama proyek (yang ada pubspec.yaml).')

ukuran = {'mdpi': 1, 'hdpi': 1.5, 'xhdpi': 2, 'xxhdpi': 3, 'xxxhdpi': 4}
gambar = [
    ('ikon.png', 'ic_launcher.png', 48),
    ('ikon_depan.png', 'ic_launcher_foreground.png', 108),
    ('ikon_mono.png', 'ic_launcher_monochrome.png', 108),
]
for asal, hasil, dp in gambar:
    img = Image.open(sumber / asal).convert('RGBA')
    for nama, k in ukuran.items():
        folder = res / f'mipmap-{nama}'
        folder.mkdir(exist_ok=True)
        n = int(dp * k)
        img.resize((n, n), Image.LANCZOS).save(folder / hasil)

(res / 'mipmap-anydpi-v26').mkdir(exist_ok=True)
(res / 'mipmap-anydpi-v26' / 'ic_launcher.xml').write_text(
    '''<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background"/>
    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>
    <monochrome android:drawable="@mipmap/ic_launcher_monochrome"/>
</adaptive-icon>
''')
(res / 'values').mkdir(exist_ok=True)
(res / 'values' / 'ic_launcher_background.xml').write_text(
    '''<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="ic_launcher_background">#000000</color>
</resources>
''')
print('Ikon selesai dibuat.')
