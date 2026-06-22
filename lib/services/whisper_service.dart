import 'dart:io';

class WhisperService {
  static const String whisperExe = r"C:\Whisper.cpp1\Release\whisper-cli.exe";

  static const String model = r"C:\Whisper.cpp1\models\ggml-base.en.bin";

  static Future<String> transcribe(String wavPath) async {
    final result = await Process.run(whisperExe, [
      "-m",
      model,
      "-f",
      wavPath,
      "-nt",
      "-l",
      "en",
    ]);

    if (result.exitCode != 0) {
      throw Exception(result.stderr.toString());
    }

    String output = result.stdout.toString();

    // Remove Whisper logs and keep only the recognized text
    final lines = output.split('\n');

    final text = lines
        .where(
          (line) =>
              line.trim().isNotEmpty &&
              !line.startsWith('whisper') &&
              !line.startsWith('system_info') &&
              !line.startsWith('main:') &&
              !line.startsWith('load_model') &&
              !line.startsWith('encode') &&
              !line.startsWith('decode'),
        )
        .join(' ')
        .trim();

    return text;
  }
}
