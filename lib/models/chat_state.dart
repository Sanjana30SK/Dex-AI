import 'dart:async';
// import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import '../services/knowledge_service.dart';
import 'package:flutter/foundation.dart';
import '../services/chat_storage_services.dart';

class ChatMessage {
  final String sender; // 'user' or 'bot'
  final String text;
  final DateTime timestamp;
  final bool isCode;
  final String? codeSnippet;
  final String? appData; // JSON or special indicator for app-specific widgets
  final List<String>? suggestions;

  ChatMessage({
    required this.sender,
    required this.text,
    required this.timestamp,
    this.isCode = false,
    this.codeSnippet,
    this.appData,
    this.suggestions,
  });
}

class ChatSession {
  final String id;
  String title;
  final List<ChatMessage> messages;
  final DateTime createdAt;

  ChatSession({
    required this.id,
    required this.title,
    required this.messages,
    required this.createdAt,
  });
}

class ChatState extends ChangeNotifier {
  final KnowledgeService _knowledgeService = KnowledgeService();
  final ChatStorageService _storage = ChatStorageService();

  final List<ChatSession> _sessions = [];
  String _currentSessionId = '';

  String _selectedApp = 'analytics';
  bool _isTyping = false;
  bool _isStreaming = false;
  bool _isOffline = false;

  double _temperature = 0.7;
  double _topP = 0.9;
  String _selectedModel = 'Dex-Pro 1.5';
  ThemeMode _themeMode = ThemeMode.dark;

  // Getters
  List<ChatSession> get sessions => _sessions;
  String get currentSessionId => _currentSessionId;

  ChatSession? get currentSession {
    if (_sessions.isEmpty) return null;
    final index = _sessions.indexWhere((s) => s.id == _currentSessionId);
    return index != -1 ? _sessions[index] : _sessions.first;
  }

  List<ChatMessage> get currentMessages => currentSession?.messages ?? [];

  String get selectedApp => _selectedApp;
  bool get isTyping => _isTyping;
  bool get isStreaming => _isStreaming;
  bool get isOffline => _isOffline;

  double get temperature => _temperature;
  double get topP => _topP;
  String get selectedModel => _selectedModel;
  ThemeMode get themeMode => _themeMode;

  // Models list
  final List<String> availableModels = [
    'Dex-Pro 1.5',
    'Dex-Flash 1.5',
    'Dex-Ultra 2.0',
    'Dex-Coder v2',
  ];

  ChatState() {
    _loadHistory();
  }

  // Session lifecycle
  void createNewSession({String? title}) {
    final sessionId = DateTime.now().millisecondsSinceEpoch.toString();
    final newSession = ChatSession(
      id: sessionId,
      title: title ?? "Conversation ${_sessions.length + 1}",
      messages: [
        ChatMessage(
          sender: 'bot',
          text:
              "Hello, I'm Dex AI, your advanced assistant. I can write code, analyze data, perform semantic searches, and automate workflows. How can I help you today?",
          timestamp: DateTime.now(),
        ),
      ],
      createdAt: DateTime.now(),
    );
    _sessions.insert(0, newSession);
    _currentSessionId = sessionId;
    notifyListeners();
  }

  void selectSession(String sessionId) {
    _currentSessionId = sessionId;
    notifyListeners();
  }

  void deleteSession(String sessionId) {
    _sessions.removeWhere((s) => s.id == sessionId);
    if (_currentSessionId == sessionId) {
      if (_sessions.isNotEmpty) {
        _currentSessionId = _sessions.first.id;
      } else {
        createNewSession(title: "New Conversation");
      }
    }
    notifyListeners();
  }

  // App Selection (remains for backward compatibility if any)
  void selectApp(String appId) {
    if (_selectedApp != appId) {
      _selectedApp = appId;
      notifyListeners();
    }
  }

  // Setters for parameters
  void setTemperature(double value) {
    _temperature = value;
    notifyListeners();
  }

  void setTopP(double value) {
    _topP = value;
    notifyListeners();
  }

  void setModel(String model) {
    _selectedModel = model;
    notifyListeners();
  }

  void toggleThemeMode() {
    _themeMode = _themeMode == ThemeMode.dark
        ? ThemeMode.light
        : ThemeMode.dark;
    notifyListeners();
  }

  // Clear chat
  void clearChat() {
    final session = currentSession;
    if (session != null) {
      session.messages.clear();
      session.messages.add(
        ChatMessage(
          sender: 'bot',
          text:
              "Hello, I'm Dex AI, your advanced assistant. I can write code, analyze data, perform semantic searches, and automate workflows. How can I help you today?",
          timestamp: DateTime.now(),
        ),
      );
      notifyListeners();
    }
  }

  Future<String> sendMessage(String text) async {
    if (text.trim().isEmpty) return "";

    final session = currentSession;
    if (session == null) return "";

    // Rename conversation on first message
    if (session.title == "New Conversation" ||
        session.title.startsWith("Conversation ")) {
      session.title = text.length > 25 ? "${text.substring(0, 22)}..." : text;
    }

    // Add user message
    session.messages.add(
      ChatMessage(sender: 'user', text: text, timestamp: DateTime.now()),
    );

    // Save user message
    final chats = await _storage.loadChats();

    chats.add({
      "sender": "user",
      "message": text,
      "time": DateTime.now().toIso8601String(),
    });

    await _storage.saveChats(chats);

    notifyListeners();

    // Show typing
    _isTyping = true;
    _isOffline = false;
    notifyListeners();

    // Internet check
    // final connectivity = await Connectivity().checkConnectivity();

    // if (connectivity.contains(ConnectivityResult.none)) {
    //   _isTyping = false;
    //   _isOffline = true;

    //   session.messages.add(
    //     ChatMessage(
    //       sender: 'bot',
    //       text:
    //           "⚠ You're offline.\nPlease check your internet connection and try again.",
    //       timestamp: DateTime.now(),
    //     ),
    //   );

    //   notifyListeners();

    //   return "You're offline.";
    // }

    // Simulated thinking
    await Future.delayed(const Duration(milliseconds: 1200));

    _isTyping = false;
    _isStreaming = true;

    debugPrint("Searching...");

    String? answer = await _knowledgeService.searchAnswer(text);
    final suggestions = await _knowledgeService.getSuggestions(text);

    ChatMessage response;

    if (answer != null) {
      response = ChatMessage(
        sender: 'bot',
        text: answer,
        timestamp: DateTime.now(),
        suggestions: suggestions,
      );
    } else {
      response = _generateBotResponse(text);
    }

    // Empty message for streaming
    session.messages.add(
      ChatMessage(
        sender: 'bot',
        text: "",
        timestamp: DateTime.now(),
        isCode: response.isCode,
        codeSnippet: response.codeSnippet,
        appData: response.appData,
        suggestions: response.suggestions,
      ),
    );

    notifyListeners();

    String streamedText = "";

    final words = response.text.split(" ");

    for (final word in words) {
      streamedText += "$word ";

      session.messages.removeLast();

      session.messages.add(
        ChatMessage(
          sender: 'bot',
          text: streamedText,
          timestamp: DateTime.now(),
          isCode: response.isCode,
          codeSnippet: response.codeSnippet,
          appData: response.appData,
          suggestions: response.suggestions,
        ),
      );

      notifyListeners();

      await Future.delayed(const Duration(milliseconds: 45));
    }

    // Save bot response
    chats.add({
      "sender": "bot",
      "message": response.text,
      "time": DateTime.now().toIso8601String(),
    });

    await _storage.saveChats(chats);
    await _saveHistory();

    _isStreaming = false;
    _isOffline = false;
    notifyListeners();

    return response.text;
  }

  Future<void> _saveHistory() async {
    final data = _sessions.map((session) {
      return {
        "id": session.id,
        "title": session.title,
        "createdAt": session.createdAt.toIso8601String(),
        "messages": session.messages.map((message) {
          return {
            "sender": message.sender,
            "text": message.text,
            "timestamp": message.timestamp.toIso8601String(),
          };
        }).toList(),
      };
    }).toList();

    await _storage.saveChats(data);
  }

  Future<void> _loadHistory() async {
    final data = await _storage.loadChats();

    if (data.isEmpty) {
      createNewSession(title: "New Conversation");
      return;
    }

    _sessions.clear();

    for (final session in data) {
      final List<ChatMessage> messages = [];

      for (final msg in session["messages"]) {
        messages.add(
          ChatMessage(
            sender: msg["sender"],
            text: msg["text"],
            timestamp: DateTime.parse(msg["timestamp"]),
          ),
        );
      }

      _sessions.add(
        ChatSession(
          id: session["id"],
          title: session["title"],
          createdAt: DateTime.parse(session["createdAt"]),
          messages: messages,
        ),
      );
    }

    // Always start with a fresh conversation.
    createNewSession(title: "New Conversation");

    return;
  }

  ChatMessage _generateBotResponse(String userText) {
    final textLower = userText.toLowerCase();

    // Check keyword across various categories to make response selection intelligent
    if (textLower.contains('query') ||
        textLower.contains('select') ||
        textLower.contains('sql')) {
      _selectedApp = 'analytics';
      return ChatMessage(
        sender: 'bot',
        text:
            "I ran the SQL query successfully. Here is the response set containing recent orders:",
        timestamp: DateTime.now(),
        appData: 'chart_table',
      );
    } else if (textLower.contains('chart') ||
        textLower.contains('sales') ||
        textLower.contains('graph')) {
      _selectedApp = 'analytics';
      return ChatMessage(
        sender: 'bot',
        text:
            "Based on the monthly breakdown, here is the Sales performance visualization showing a strong upward trend in Q2:",
        timestamp: DateTime.now(),
        appData: 'chart_sales',
      );
    } else if (textLower.contains('flutter') ||
        textLower.contains('code') ||
        textLower.contains('widget')) {
      _selectedApp = 'developer';
      return ChatMessage(
        sender: 'bot',
        text:
            "Here is a clean implementation of a glassmorphic sidebar button in Flutter. You can copy this code directly into your layout:",
        timestamp: DateTime.now(),
        isCode: true,
        codeSnippet: '''
Widget buildGlassButton({
  required IconData icon, 
  required String label, 
  required VoidCallback onTap,
}) {
  return ClipRRect(
    borderRadius: BorderRadius.circular(12),
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          border: Border.all(color: Colors.white.withOpacity(0.1)),
        ),
        child: ListTile(
          leading: Icon(icon, color: Colors.cyanAccent),
          title: Text(label),
          onTap: onTap,
        ),
      ),
    ),
  );
}''',
      );
    } else if (textLower.contains('file') ||
        textLower.contains('upload') ||
        textLower.contains('pdf')) {
      _selectedApp = 'search';
      return ChatMessage(
        sender: 'bot',
        text:
            "Document indexing complete. I've processed 14 semantic nodes. You can now ask questions about the contents of this document.",
        timestamp: DateTime.now(),
        appData: 'doc_indexed',
      );
    } else if (textLower.contains('run') ||
        textLower.contains('workflow') ||
        textLower.contains('trigger')) {
      _selectedApp = 'flow';
      return ChatMessage(
        sender: 'bot',
        text: "Triggering simulation workflow...",
        timestamp: DateTime.now(),
        appData: 'flow_running',
      );
    } else {
      // General response
      return ChatMessage(
        sender: 'bot',
        text:
            "I've analyzed your prompt. As your DEX Company AI assistant, I can run analytics, generate code widgets, search indexes, or automate system tasks. How would you like to proceed next?",
        timestamp: DateTime.now(),
      );
    }
  }
}
