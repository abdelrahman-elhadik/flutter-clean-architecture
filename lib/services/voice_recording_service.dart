import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:io';

class VoiceRecordingService {
  final AudioRecorder _recorder = AudioRecorder();
  String? _currentPath;

  Future<bool> startRecording() async {
    try {
      // 1. Request Microphone Permission explicitly
      var status = await Permission.microphone.request();
      if (!status.isGranted) {
        print("Microphone permission denied");
        return false;
      }

      // 2. Prepare Directory
      final Directory appDocDir = await getApplicationDocumentsDirectory();
      final String folderPath = '${appDocDir.path}/recordings';
      final Directory recordDir = Directory(folderPath);
      
      if (!await recordDir.exists()) {
        await recordDir.create(recursive: true);
      }

      _currentPath = '$folderPath/record_${DateTime.now().millisecondsSinceEpoch}.m4a';
      
      // 3. Start Recording
      const config = RecordConfig(
        encoder: AudioEncoder.aacLc, // Higher compatibility
        bitRate: 128000,
        sampleRate: 44100,
      );

      await _recorder.start(config, path: _currentPath!);
      print("Recording started at: $_currentPath");
      return true;
    } catch (e) {
      print("Error starting recording: $e");
      return false;
    }
  }

  Future<String?> stopRecording() async {
    try {
      final path = await _recorder.stop();
      if (path == null) return null;

      // Small delay to ensure OS finishes writing the file
      await Future.delayed(const Duration(milliseconds: 200));

      // Verify file exists before returning path
      final file = File(path);
      if (await file.exists() && await file.length() > 0) {
        print("Recording saved successfully: $path (Size: ${await file.length()} bytes)");
        return path;
      } else {
        print("File was not created or is empty");
        return null;
      }
    } catch (e) {
      print("Error stopping recording: $e");
      return null;
    }
  }

  void dispose() {
    _recorder.dispose();
  }
}
