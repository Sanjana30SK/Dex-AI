import 'package:flutter/material.dart';
import 'theme.dart';
import 'models/chat_state.dart';
import 'widgets/responsive_layout.dart';
import 'package:window_manager/window_manager.dart';
import 'services/windows_tts_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await WindowsTTSService.init();

  await windowManager.ensureInitialized();

  WindowOptions windowOptions = const WindowOptions(
    size: Size(1400, 900),
    center: true,
    backgroundColor: Colors.transparent,
    skipTaskbar: false,
    titleBarStyle: TitleBarStyle.hidden,
    windowButtonVisibility: false,
  );
  windowManager.waitUntilReadyToShow(windowOptions, () async {
    await windowManager.setTitleBarStyle(
      TitleBarStyle.hidden,
      windowButtonVisibility: false,
    );

    await windowManager.maximize();
    await windowManager.show();
    await windowManager.focus();
  });

  runApp(const DexAIApp());
}

class DexAIApp extends StatefulWidget {
  const DexAIApp({super.key});

  @override
  State<DexAIApp> createState() => _DexAIAppState();
}

class _DexAIAppState extends State<DexAIApp> {
  // Global application chat state
  late final ChatState _chatState;

  @override
  void initState() {
    super.initState();
    _chatState = ChatState();
  }

  @override
  void dispose() {
    _chatState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _chatState,
      builder: (context, child) {
        return MaterialApp(
          title: 'The DEX Company AI',
          debugShowCheckedModeBanner: false,
          themeMode: _chatState.themeMode,
          theme: DexTheme.lightTheme,
          darkTheme: DexTheme.darkTheme,
          home: ResponsiveLayout(state: _chatState),
        );
      },
    );
  }
}
