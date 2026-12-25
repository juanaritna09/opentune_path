use std::{env, fs};
use tuner_core::{cents, detect_pitch, midi_to_hz, note_name};

fn main() {
    let dir = env::args().nth(1).unwrap_or_else(|| "examples".into());
    let mut files: Vec<_> = fs::read_dir(&dir)
        .expect("folder tidak ditemukan")
        .filter_map(|e| e.ok().map(|e| e.path()))
        .filter(|p| p.extension().is_some_and(|x| x == "wav"))
        .collect();
    files.sort();

    for path in files {
        let mut reader = hound::WavReader::open(&path).expect("WAV tidak bisa dibaca");
        let sr = reader.spec().sample_rate;
        // Format hasil ffmpeg: mono, 16-bit.
        let samples: Vec<f32> = reader
            .samples::<i16>()
            .map(|s| s.expect("sampel rusak") as f32 / 32768.0)
            .collect();

        let mut found: Vec<f32> = samples
            .windows(4096)
            .step_by(2048)
            .filter_map(|w| detect_pitch(w, sr))
            .collect();
        let name = path.file_name().unwrap().to_string_lossy().into_owned();
        if found.is_empty() {
            println!("{name}: tidak terdeteksi");
            continue;
        }
        // Median, supaya bunyi petikan awal tidak mengacaukan hasil.
        found.sort_by(f32::total_cmp);
        let hz = found[found.len() / 2];
        let midi = (69.0 + 12.0 * (hz / 440.0).log2()).round() as u8;
        println!(
            "{name}: {hz:.2} Hz -> {} ({:+.0} cent, {} potongan)",
            note_name(midi),
            cents(hz, midi_to_hz(midi)),
            found.len()
        );
    }
}

