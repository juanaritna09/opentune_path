
import 'dart:math';

import 'settings.dart';

class PitchResult {
  final String note;
  final double frequency;
  final double cents;
  final String advice;

  const PitchResult({
    required this.note,
    required this.frequency,
    required this.cents,
    required this.advice,
  });
}

double midiToHz(int midi) {
  return a4.value * pow(2, (midi - 69) / 12).toDouble();
}

String noteName(int midi) {
  const names = [
    'C', 'C#', 'D', 'D#',
    'E', 'F', 'F#', 'G',
    'G#', 'A', 'A#', 'B',
  ];

  final name = names[midi % 12];
  final octave = (midi ~/ 12) - 1;

  return '$name$octave';
}

double calculateCents(double hz, double targetHz) {
  return 1200 * (log(hz / targetHz) / ln2);
}

String tuningAdvice(double cents) {
  if (cents > 5) {
    return 'Kendurkan';
  }

  if (cents < -5) {
    return 'Kencangkan';
  }

  return 'Pas';
}

PitchResult? calculatePitch(
  double hz,
  List<int> targetNotes, {
  double maxCents = 250,
}) {
  if (hz <= 0 || targetNotes.isEmpty) {
    return null;
  }

  int? nearestNote;
  double? smallestDifference;

  for (final note in targetNotes) {
    final targetHz = midiToHz(note);
    final difference = calculateCents(hz, targetHz);

    if (smallestDifference == null ||
        difference.abs() < smallestDifference) {
      nearestNote = note;
      smallestDifference = difference.abs();
    }
  }

  final targetHz = midiToHz(nearestNote!);
  final cents = calculateCents(hz, targetHz);

  if (cents.abs() > maxCents) {
    return null;
  }

  return PitchResult(
    note: noteName(nearestNote),
    frequency: hz,
    cents: cents,
    advice: tuningAdvice(cents),
  );
}
