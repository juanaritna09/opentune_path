import 'dart:typed_data';
import 'package:record/record.dart';

class AudioService {
  final AudioRecorder _recorder =
  AudioRecorder();
  
  Future<Stream<Uint8List>?> start() async {
    final izin = await _recorder.hasPermission();

    if (!izin) {
      return null;      
    }
    const config = RecordConfig(
      encoder: AudioEncoder.pcm16bits,
      sampleRate: 44100,
      numChannels: 1,
    );
    
    return await _recorder.startStream(config);
  }
List<double> decodePcm16(Uint8List bytes) {
  final data = ByteData.sublistView(bytes);
  final samples = <double>[];

  for (int i = 0;i + 1 < bytes.length; i += 2){
    final nilai = data.getInt16(i,Endian.little);
    samples.add(nilai / 32768.0);
  }
  return samples;
  }
  Future<void> stop() async{
    if (await _recorder.isRecording()){
      await _recorder.stop();
    }
  }
  Future<void> dispose() async {
    await _recorder.dispose();
  }
}