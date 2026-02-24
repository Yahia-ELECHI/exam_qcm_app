import 'dart:io';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

class TtsService {
  static final TtsService _instance = TtsService._internal();
  factory TtsService() => _instance;

  bool _isInitialized = false;
  Process? _currentProcess;

  TtsService._internal();

  Future<void> initialize() async {
    if (_isInitialized) return;
    _isInitialized = true;
  }

  Future<void> speak(String text) async {
    if (!_isInitialized) {
      await initialize();
    }

    if (text.isEmpty) return;

    try {
      await stop();

      if (Platform.isWindows) {
        await _speakWindows(text);
      } else if (Platform.isLinux) {
        await _speakLinux(text);
      } else if (Platform.isMacOS) {
        await _speakMacOS(text);
      }
    } catch (e) {
      // Silently fail
    }
  }

  Future<void> _speakWindows(String text) async {
    File? tempFile;
    
    try {
      final tempDir = await getTemporaryDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      tempFile = File(path.join(tempDir.path, 'tts_$timestamp.txt'));
      
      await tempFile.writeAsString(text, encoding: utf8);
      
      final script = '''
Add-Type -AssemblyName System.Speech
\$text = Get-Content -Path "${tempFile.path.replaceAll('\\', '\\\\')}" -Raw -Encoding UTF8
\$synth = New-Object System.Speech.Synthesis.SpeechSynthesizer
\$synth.SelectVoiceByHints([System.Speech.Synthesis.VoiceGender]::NotSet, [System.Speech.Synthesis.VoiceAge]::NotSet, 0, [System.Globalization.CultureInfo]::GetCultureInfo("fr-FR"))
\$synth.Rate = 0
\$synth.Volume = 100
\$synth.Speak(\$text)
\$synth.Dispose()
''';

      _currentProcess = await Process.start(
        'powershell.exe',
        ['-NoProfile', '-NonInteractive', '-Command', script],
      );

      await _currentProcess?.exitCode;
      _currentProcess = null;
      
      if (await tempFile.exists()) {
        await tempFile.delete();
      }
    } catch (e) {
      _currentProcess = null;
      if (tempFile != null && await tempFile.exists()) {
        try {
          await tempFile.delete();
        } catch (_) {}
      }
    }
  }

  Future<void> _speakLinux(String text) async {
    try {
      _currentProcess = await Process.start(
        'espeak',
        ['-v', 'fr', text],
      );

      await _currentProcess?.exitCode;
      _currentProcess = null;
    } catch (e) {
      _currentProcess = null;
      debugPrint('Erreur Linux TTS: $e');
    }
  }

  Future<void> _speakMacOS(String text) async {
    try {
      _currentProcess = await Process.start(
        'say',
        ['-v', 'Thomas', text],
      );

      await _currentProcess?.exitCode;
      _currentProcess = null;
    } catch (e) {
      _currentProcess = null;
      debugPrint('Erreur macOS TTS: $e');
    }
  }

  Future<void> stop() async {
    try {
      if (_currentProcess != null) {
        _currentProcess!.kill();
        _currentProcess = null;
      }
    } catch (e) {
      // Silently fail
    }
  }

  void dispose() {
    stop();
  }
}
