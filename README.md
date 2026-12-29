<p align="center">
  <img src="assets/icon/ikon.png" width="160" alt="Logo OpenTune Path">
</p>

<p align="center">
  <a href="https://github.com/juanaritna09/opentune_path/releases/latest/download/OpenTunePath.apk"><b>⬇️ Unduh APK (Android arm64)</b></a>
</p>

### OpenTune Path

An open-source guitar tuner with free alternate tunings, no ads, and no account required. Built with Flutter, with pitch detection written in Rust.

### Features

* Tuner — 38 tunings (standard, drop, open, modal, and more), with automatic string detection or manual selection by tapping the tuning pegs.

* Metronome — 40–240 BPM, multiple time signatures, per-beat accents, and tap tempo.

* Chord Guide — 24 chord shapes (open, suspended, and color chords) with finger placement diagrams.

* Fretboard Explorer — a note map for frets 0–15 across all tunings.

* Chromatic Lab — a 12-note chromatic tuner, frequency spectrum, frequency peaks, harmonics, pitch history, and waveform.

* Calibration — adjustable A4 reference frequency from 400 to 480 Hz.

* Chord Detection — strum your guitar to identify the chord. A chord verification mode is also available.

* Themes — 6 color palettes.

* Languages — 12 languages, with English as the default.

Audio is processed entirely on-device, never recorded to a file, and never transmitted anywhere.

### Limitations

* Currently available only for Android arm64.

* Detectable fundamental frequency range: 60–500 Hz.

### Getting Started

Requirements: Flutter, the Android SDK and NDK, and an arm64 Android phone with USB or wireless debugging enabled.

```bash
git clone https://github.com/juanaritna09/opentune_path.git
cd opentune_path
flutter pub get
flutter run
```

### Rebuilding the Rust Library

Only required if the code in `rust/tuner-core` has been modified.

```bash
rustup target add aarch64-linux-android
cargo install cargo-ndk
cd rust/tuner-core
cargo ndk -t arm64-v8a -o ../../android/app/src/main/jniLibs build --release
```

### Project Structure

```text
lib/
  components/   visual widgets (headstock, meter, chord diagrams, charts)
  models/       tuning and chord data
  screens/      app screens
  services/     audio, Rust FFI, FFT, metronome, settings
rust/tuner-core/  pitch detection (YIN algorithm)
```

### Technologies

Flutter (Dart), Rust, `record`, `flutter_soloud`, `shared_preferences`.

### Contributing

Bug reports and pull requests are welcome. Please include your phone model and Android version when reporting a bug.

### License

MIT
