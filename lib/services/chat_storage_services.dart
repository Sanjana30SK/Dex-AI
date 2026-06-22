import 'dart:convert';
import 'dart:io';

class ChatStorageService {
  final File file = File("assets/data/chat_history.json");

  Future<List<dynamic>> loadChats() async {
    if (!await file.exists()) {
      await file.writeAsString("[]");
    }

    final jsonString = await file.readAsString();

    return jsonDecode(jsonString);
  }

  Future<void> saveChats(List<dynamic> chats) async {
    await file.writeAsString(const JsonEncoder.withIndent("  ").convert(chats));
  }
}
