//! Inti tuner: deteksi nada (YIN), data tuning, dan panduan pindah tuning.

const MIN_HZ: f32 = 60.0; // di bawah D2 (73,4 Hz)
const MAX_HZ: f32 = 500.0; // di atas E4 (329,6 Hz)
const THRESHOLD: f32 = 0.15;

/// Mengembalikan frekuensi dasar (Hz), atau None jika sunyi / tidak jelas.
/// Pakai minimal 4096 sampel mono.
pub fn detect_pitch(samples: &[f32], sample_rate: u32) -> Option<f32> {
    let sr = sample_rate as f32;
    let min_tau = (sr / MAX_HZ) as usize;
    let max_tau = (sr / MIN_HZ) as usize;
    if samples.len() < max_tau * 2 {
        return None;
    }

    // Abaikan suara yang terlalu pelan.
    let rms = (samples.iter().map(|s| s * s).sum::<f32>() / samples.len() as f32).sqrt();
    if rms < 0.01 {
        return None;
    }

    // Fungsi selisih yang dinormalisasi (inti algoritma YIN).
    let window = samples.len() - max_tau;
    let mut cmnd = vec![1.0f32; max_tau + 1];
    let mut running = 0.0f32;
    for tau in 1..=max_tau {
        let diff: f32 = (0..window)
            .map(|i| {
                let d = samples[i] - samples[i + tau];
                d * d
            })
            .sum();
        running += diff;
        if running > 0.0 {
            cmnd[tau] = diff * tau as f32 / running;
        }
    }

    // Lembah pertama di bawah ambang.
    let mut tau = (min_tau..max_tau).find(|&t| cmnd[t] < THRESHOLD)?;
    while tau + 1 < max_tau && cmnd[tau + 1] < cmnd[tau] {
        tau += 1;
    }

    // Interpolasi parabola agar lebih presisi.
    let (a, b, c) = (cmnd[tau - 1], cmnd[tau], cmnd[tau + 1]);
    let denom = a - 2.0 * b + c;
    let shift = if denom.abs() > f32::EPSILON {
        0.5 * (a - c) / denom
    } else {
        0.0
    };
    Some(sr / (tau as f32 + shift))
}

/// Frekuensi nada berdasarkan nomor MIDI (A4 = 69 = 440 Hz).
pub fn midi_to_hz(midi: u8) -> f32 {
    440.0 * 2f32.powf((midi as f32 - 69.0) / 12.0)
}

pub fn note_name(midi: u8) -> String {
    const NAMES: [&str; 12] = [
        "C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B",
    ];
    format!("{}{}", NAMES[(midi % 12) as usize], (midi / 12) as i8 - 1)
}

/// Selisih dalam cent. Negatif = terlalu rendah.
pub fn cents(freq: f32, target: f32) -> f32 {
    1200.0 * (freq / target).log2()
}

#[derive(Debug, PartialEq)]
pub enum Advice {
    Tighten, // kencangkan
    Loosen,  // kendurkan
    InTune,  // pas
}

pub fn advice(freq: f32, target_midi: u8) -> Advice {
    let c = cents(freq, midi_to_hz(target_midi));
    if c < -5.0 {
        Advice::Tighten
    } else if c > 5.0 {
        Advice::Loosen
    } else {
        Advice::InTune
    }
}

pub struct Tuning {
    pub name: &'static str,
    /// Urutan senar 6 ke senar 1.
    pub strings: [u8; 6],
}

pub const STANDARD: Tuning = Tuning { name: "Standard", strings: [40, 45, 50, 55, 59, 64] };
pub const DROP_D: Tuning = Tuning { name: "Drop D", strings: [38, 45, 50, 55, 59, 64] };
pub const OPEN_G: Tuning = Tuning { name: "Open G", strings: [38, 43, 50, 55, 59, 62] };
pub const OPEN_D: Tuning = Tuning { name: "Open D", strings: [38, 45, 50, 54, 57, 62] };
pub const DADGAD: Tuning = Tuning { name: "DADGAD", strings: [38, 45, 50, 55, 57, 62] };

/// Langkah pindah tuning. Senar yang tidak berubah dilewati.
pub fn switch_guide(from: &Tuning, to: &Tuning) -> Vec<String> {
    from.strings
        .iter()
        .zip(to.strings.iter())
        .enumerate()
        .filter(|(_, (a, b))| a != b)
        .map(|(i, (&a, &b))| {
            let verb = if b < a { "Kendurkan" } else { "Kencangkan" };
            format!(
                "{verb} senar {}: {} -> {} ({} semitone)",
                6 - i,
                note_name(a),
                note_name(b),
                a.abs_diff(b)
            )
        })
        .collect()
}

#[cfg(test)]
mod tests {
    use super::*;

    const SR: u32 = 44_100;

    /// Nada buatan dengan harmonik, mirip senar.
    fn tone(freq: f32) -> Vec<f32> {
        (0..4096)
            .map(|i| {
                let t = i as f32 / SR as f32;
                let w = 2.0 * std::f32::consts::PI * freq * t;
                0.5 * w.sin() + 0.3 * (2.0 * w).sin() + 0.2 * (3.0 * w).sin()
            })
            .collect()
    }

    #[test]
    fn detects_every_string_in_every_tuning() {
        for tuning in [STANDARD, DROP_D, OPEN_G, OPEN_D, DADGAD] {
            for midi in tuning.strings {
                let target = midi_to_hz(midi);
                let got = detect_pitch(&tone(target), SR).expect("tidak terdeteksi");
                assert!(
                    cents(got, target).abs() < 3.0,
                    "{} {}: {got} Hz",
                    tuning.name,
                    note_name(midi)
                );
            }
        }
    }

    #[test]
    fn silence_is_ignored() {
        assert_eq!(detect_pitch(&vec![0.0; 4096], SR), None);
    }

    #[test]
    fn gives_advice() {
        assert_eq!(advice(80.0, 40), Advice::Tighten);
        assert_eq!(advice(85.0, 40), Advice::Loosen);
        assert_eq!(advice(82.41, 40), Advice::InTune);
    }

    #[test]
    fn guides_standard_to_drop_d() {
        assert_eq!(
            switch_guide(&STANDARD, &DROP_D),
            vec!["Kendurkan senar 6: E2 -> D2 (2 semitone)"]
        );
    }
}

/// Fungsi penghubung C ABI untuk Flutter FFI.
///
/// Mengembalikan frekuensi dalam Hz.
/// Mengembalikan 0.0 jika nada tidak terdeteksi.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn tuner_detect_pitch(
    samples_ptr: *const f32,
    len: usize,
    sample_rate: u32,
) -> f32 {
    if samples_ptr.is_null() || len == 0 {
        return 0.0;
    }

    let samples = unsafe {
        std::slice::from_raw_parts(samples_ptr, len)
    };

    detect_pitch(samples, sample_rate).unwrap_or(0.0)
}
