import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';

typedef DetectPitchNative = Float Function(
  Pointer<Float>samples,
  Size length,
  Uint32 sampleRate,
);

typedef DetectPitchDart = double Function(
  Pointer<Float>samples,
  int length,
  int sampleRate,
);

class RustTuner {
  late final DynamicLibrary _library;
  late final DetectPitchDart _detectPitch;

 RustTuner() {
  if (Platform.isAndroid) {
    _library = DynamicLibrary.open('libtuner_core.so');
  } else {
    throw UnsupportedError(
      'Platform belum didukung',
    );
  }

  _detectPitch = _library.lookupFunction<
    DetectPitchNative,
    DetectPitchDart
  >('tuner_detect_pitch');
}

double detectPitch(
    List<double> samples,
    int sampleRate,
  ) {
    if (samples.isEmpty) return 0.0;

    final pointer = malloc.allocate<Float>(
      samples.length * sizeOf<Float>(),
    );

    try {
      final nativeSamples = pointer.asTypedList(
        samples.length,
      );

      for (int i = 0; i < samples.length; i++) {
        nativeSamples[i] = samples[i].toDouble();
      }

      return _detectPitch(
        pointer,
        samples.length,
        sampleRate,
      );
    } finally {
      malloc.free(pointer);
    }
  }
}