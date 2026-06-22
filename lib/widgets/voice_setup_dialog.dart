import 'package:flutter/material.dart';

class VoiceSetupDialog extends StatelessWidget {
  const VoiceSetupDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Voice Assistant"),

      content: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.mic, size: 60),

          SizedBox(height: 20),

          Text(
            "Offline Voice Assistant will be enabled.\n\n"
            "Language: English\n"
            "Model: Base",
            textAlign: TextAlign.center,
          ),
        ],
      ),

      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context, false);
          },
          child: const Text("Cancel"),
        ),

        ElevatedButton(
          onPressed: () {
            Navigator.pop(context, true);
          },
          child: const Text("Continue"),
        ),
      ],
    );
  }
}
