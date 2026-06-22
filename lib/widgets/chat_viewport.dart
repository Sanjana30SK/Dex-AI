import 'dart:async';
import 'dart:math' as math;
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:record/record.dart';
import 'package:window_manager/window_manager.dart';

import '../models/chat_state.dart';
import '../theme.dart';
import '../services/whisper_service.dart';
import '../services/voice_setup_service.dart';
import '../services/windows_tts_service.dart';
import 'voice_setup_dialog.dart';
import 'animated_logo_center.dart';

class ChatViewport extends StatefulWidget {
  final ChatState state;
  final bool isContextPanelOpen;
  final VoidCallback onToggleContextPanel;

  const ChatViewport({
    super.key,
    required this.state,
    required this.isContextPanelOpen,
    required this.onToggleContextPanel,
  });

  @override
  State<ChatViewport> createState() => _ChatViewportState();
}

class _ChatViewportState extends State<ChatViewport>
    with TickerProviderStateMixin {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  // Offline Whisper recorder
  final AudioRecorder _recorder = AudioRecorder();
  // final TTSService _ttsService = TTSService();

  bool _isListening = false;
  // bool _isSpeaking = false;
  bool _lastInputWasVoice = false;

  // Pulse animation
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  late AnimationController _speakerController;
  int? _speakingIndex;

  @override
  void initState() {
    super.initState();

    WindowsTTSService.speak("Hello. This is a Windows speech test.");
    VoiceSetupService.reset();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.35).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _speakerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
  }

  Future<void> startRecording() async {
    final path = "${Directory.systemTemp.path}\\speech.wav";

    await _recorder.start(
      const RecordConfig(
        encoder: AudioEncoder.wav,
        sampleRate: 16000,
        numChannels: 1,
      ),
      path: path,
    );

    _pulseController.repeat(reverse: true);

    setState(() {
      _isListening = true;
    });
  }

  Future<void> stopRecording() async {
    final path = await _recorder.stop();

    _pulseController.stop();
    _pulseController.reset();

    setState(() {
      _isListening = false;
    });

    if (path == null) return;

    try {
      final text = await WhisperService.transcribe(path);

      final cleaned = text.trim().toUpperCase();

      if (cleaned.isEmpty ||
          cleaned == "[BLANK_AUDIO]" ||
          cleaned == "BLANK_AUDIO" ||
          cleaned == "<|NOSPEECH|>") {
        return;
      }

      _lastInputWasVoice = true;

      setState(() {
        _textController.text = text;
        _textController.selection = TextSelection.fromPosition(
          TextPosition(offset: _textController.text.length),
        );
      });

      _handleSend();
    } catch (e) {
      debugPrint("Whisper Error: $e");
    }
  }

  @override
  void dispose() {
    _recorder.dispose();
    _textController.dispose();
    _scrollController.dispose();
    _pulseController.dispose();
    _speakerController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _handleSend() async {
    final text = _textController.text.trim();

    if (text.isEmpty) return;

    _textController.clear();

    final response = await widget.state.sendMessage(text);

    if (_lastInputWasVoice) {
      await WindowsTTSService.speak(response);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToBottom();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        color: context.primaryColor,
        child: Column(
          children: [
            // 1. Top Header Bar
            _buildHeader(),

            // 2. Chat Contents (Landing welcome page vs message list)
            Expanded(
              child: Center(
                child: ListenableBuilder(
                  listenable: widget.state,
                  builder: (context, child) {
                    final messages = widget.state.currentMessages;

                    if (messages.length <= 1) {
                      return _buildLandingPage();
                    }

                    // Auto scroll on new messages
                    _scrollToBottom();

                    return ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24.0,
                        vertical: 20.0,
                      ),
                      itemCount:
                          messages.length + (widget.state.isTyping ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == messages.length && widget.state.isTyping) {
                          return _buildTypingBubble();
                        }

                        final msg = messages[index];
                        return _buildMessageBubble(msg, index);
                      },
                    );
                  },
                ),
              ),
            ),

            // 3. Bottom Input Area
            _buildInputArea(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        if (widget.state.isOffline)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 8),
            color: Colors.red.shade700,
            child: const Center(
              child: Text(
                "⚠ Offline Mode",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

        DragToMoveArea(
          child: Container(
            height: 70,
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            decoration: BoxDecoration(
              color: context.primaryColor,
              border: Border(
                bottom: BorderSide(color: context.borderColor, width: 1.5),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Builder(
                      builder: (context) {
                        return IconButton(
                          icon: Icon(
                            Icons.menu_rounded,
                            color: context.textMedium,
                          ),
                          tooltip: 'Conversations history',
                          onPressed: () {
                            Scaffold.of(context).openDrawer();
                          },
                        );
                      },
                    ),
                    const SizedBox(width: 12),
                    const Icon(
                      Icons.bolt_rounded,
                      color: DexTheme.accentCyan,
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Dex AI Assistant',
                          style: TextStyle(
                            color: context.textHigh,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Row(
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: widget.state.isOffline
                                    ? Colors.redAccent
                                    : Colors.greenAccent,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              widget.state.isOffline
                                  ? 'Offline'
                                  : 'Agent Active • ${widget.state.selectedModel}',
                              style: TextStyle(
                                color: context.textLow,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
                Row(
                  children: [
                    IconButton(
                      icon: Icon(
                        Icons.delete_outline_rounded,
                        color: context.textMedium,
                      ),
                      tooltip: 'Clear history',
                      onPressed: () => widget.state.clearChat(),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: Icon(
                        widget.state.themeMode == ThemeMode.dark
                            ? Icons.light_mode_rounded
                            : Icons.dark_mode_rounded,
                        color: widget.state.themeMode == ThemeMode.dark
                            ? DexTheme.accentCyan
                            : DexTheme.accentViolet,
                      ),
                      tooltip: widget.state.themeMode == ThemeMode.dark
                          ? 'Switch to Light Mode'
                          : 'Switch to Dark Mode',
                      onPressed: () {
                        widget.state.toggleThemeMode();
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLandingPage() {
    final suggestions = [
      'Show a chart of Q2 sales performance',
      'Generate a glassmorphic button widget in Flutter',
      'Search for secure session token storage protocols',
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final logoSize = constraints.maxHeight * 0.32;

        return SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          child: SizedBox(
            height: constraints.maxHeight,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedLogoCenter(size: logoSize.clamp(100.0, 150.0)),

                      const SizedBox(height: 20),

                      Text(
                        'How can I help you today?',
                        style: TextStyle(
                          color: context.textHigh,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        'Pick a quick starter below to explore my capabilities.',
                        style: TextStyle(
                          color: context.textMedium,
                          fontSize: 15,
                        ),
                      ),

                      const SizedBox(height: 32),

                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 16,
                        runSpacing: 16,
                        children: suggestions
                            .map((e) => _buildSuggestionCard(e))
                            .toList(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSuggestionCard(String text) {
    return _HoverableStateWidget(
      builder: (context, isHovered) {
        return Container(
          width: 280,
          height: 90,
          decoration: BoxDecoration(
            color: isHovered
                ? context.surfaceColor
                : context.secondaryColor.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isHovered
                  ? context.accentCyan.withValues(alpha: 0.5)
                  : context.borderColor,
              width: 1.5,
            ),
            boxShadow: isHovered
                ? [
                    BoxShadow(
                      color: context.accentCyan.withValues(alpha: 0.05),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () async {
                await widget.state.sendMessage(text);
              },
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.all(18.0),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        text,
                        style: TextStyle(
                          color: isHovered
                              ? context.textHigh
                              : context.textMedium,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          height: 1.4,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Icon(
                      Icons.arrow_forward_rounded,
                      color: isHovered ? context.accentCyan : context.textLow,
                      size: 16,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildMessageBubble(ChatMessage msg, int index) {
    final isUser = msg.sender == 'user';

    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: Row(
        mainAxisAlignment: isUser
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) ...[
            _buildAppAvatar(widget.state.selectedApp),
            const SizedBox(width: 16),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: isUser
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: isUser
                        ? DexTheme.accentViolet.withValues(alpha: 0.15)
                        : context.secondaryColor,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(18),
                      topRight: const Radius.circular(18),
                      bottomLeft: isUser
                          ? const Radius.circular(18)
                          : const Radius.circular(4),
                      bottomRight: isUser
                          ? const Radius.circular(4)
                          : const Radius.circular(18),
                    ),
                    border: Border.all(
                      color: isUser
                          ? DexTheme.accentViolet.withValues(alpha: 0.3)
                          : context.borderColor,
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        msg.text,
                        style: TextStyle(
                          color: context.textHigh,
                          fontSize: 14.5,
                          height: 1.5,
                        ),
                      ),
                      if (!isUser &&
                          msg.suggestions != null &&
                          msg.suggestions!.isNotEmpty) ...[
                        const SizedBox(height: 16),

                        Text(
                          "Suggested Questions",
                          style: TextStyle(
                            color: context.textMedium,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: msg.suggestions!.map((question) {
                            return ActionChip(
                              label: Text(question),
                              onPressed: () async {
                                _textController.text = question;
                                await _handleSend();
                              },
                            );
                          }).toList(),
                        ),
                      ],

                      // 1. Code Block layout (if applicable)
                      if (msg.isCode && msg.codeSnippet != null) ...[
                        const SizedBox(height: 16),
                        _buildCodeBlock(msg.codeSnippet!),
                      ],

                      // 2. Custom Rich App Widgets (if applicable)
                      if (msg.appData != null) ...[
                        const SizedBox(height: 16),
                        _buildAppSpecificWidget(msg.appData!),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 6),

                if (!isUser)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _formatTime(msg.timestamp),
                        style: TextStyle(color: context.textLow, fontSize: 10),
                      ),

                      const SizedBox(width: 12),

                      InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () async {
                          if (_speakingIndex == index) {
                            await WindowsTTSService.stop();

                            _speakerController.stop();

                            setState(() {
                              _speakingIndex = null;
                            });

                            return;
                          }

                          await WindowsTTSService.stop();

                          setState(() {
                            _speakingIndex = index;
                          });

                          _speakerController.repeat();

                          await WindowsTTSService.speak(msg.text);

                          if (mounted) {
                            _speakerController.stop();

                            setState(() {
                              _speakingIndex = null;
                            });
                          }
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: Row(
                            children: [
                              AnimatedBuilder(
                                animation: _speakerController,
                                builder: (context, child) {
                                  if (_speakingIndex != index) {
                                    return Icon(
                                      Icons.volume_up_rounded,
                                      size: 16,
                                      color: context.textLow,
                                    );
                                  }

                                  final icons = [
                                    Icons.volume_mute_rounded,
                                    Icons.volume_down_rounded,
                                    Icons.volume_up_rounded,
                                  ];

                                  final iconIndex =
                                      (_speakerController.value * icons.length)
                                          .floor() %
                                      icons.length;

                                  return Icon(
                                    icons[iconIndex],
                                    size: 16,
                                    color: DexTheme.accentCyan,
                                  );
                                },
                              ),

                              const SizedBox(width: 4),

                              Text(
                                _speakingIndex == index
                                    ? "Speaking..."
                                    : "Listen",
                                style: TextStyle(
                                  color: _speakingIndex == index
                                      ? DexTheme.accentCyan
                                      : context.textLow,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  )
                else
                  Text(
                    _formatTime(msg.timestamp),
                    style: TextStyle(color: context.textLow, fontSize: 10),
                  ),
              ],
            ),
          ),
          if (isUser) ...[const SizedBox(width: 16), _buildUserAvatar()],
        ],
      ),
    );
  }

  Widget _buildAppAvatar(String appId) {
    IconData icon = Icons.insights_rounded;
    Color color = DexTheme.accentCyan;

    switch (appId) {
      case 'analytics':
        icon = Icons.insights_rounded;
        color = DexTheme.accentCyan;
        break;
      case 'developer':
        icon = Icons.code_rounded;
        color = DexTheme.accentViolet;
        break;
      case 'search':
        icon = Icons.manage_search_rounded;
        color = Colors.amberAccent;
        break;
      case 'flow':
        icon = Icons.schema_rounded;
        color = DexTheme.accentPink;
        break;
    }

    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.4), width: 1.5),
      ),
      child: Center(child: Icon(icon, color: color, size: 18)),
    );
  }

  Widget _buildUserAvatar() {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [DexTheme.accentCyan, DexTheme.accentViolet],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        shape: BoxShape.circle,
        border: Border.all(color: context.borderColor, width: 1.5),
      ),
      child: Center(
        child: Text(
          'S',
          style: TextStyle(
            color: context.primaryColor,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildCodeBlock(String code) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: context.primaryColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: context.borderColor, width: 1),
      ),
      child: Column(
        children: [
          // Header Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: context.surfaceColor,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(9),
                topRight: Radius.circular(9),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.code_rounded,
                      color: DexTheme.accentViolet,
                      size: 14,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Dart Source',
                      style: TextStyle(
                        color: DexTheme.textMedium,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                InkWell(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: code));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text('Code copied to clipboard!'),
                        duration: const Duration(seconds: 1),
                        backgroundColor: context.surfaceColor,
                      ),
                    );
                  },
                  child: const Row(
                    children: [
                      Icon(
                        Icons.copy_rounded,
                        color: DexTheme.accentCyan,
                        size: 13,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Copy',
                        style: TextStyle(
                          color: DexTheme.accentCyan,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Code Text Area
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: SelectableText(
                code,
                style: TextStyle(
                  color: Colors.cyan.shade100,
                  fontFamily: 'monospace',
                  fontSize: 12.5,
                  height: 1.4,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppSpecificWidget(String type) {
    if (type == 'chart_sales') {
      return Container(
        width: 480,
        height: 180,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: context.primaryColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: context.borderColor, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Sales Performance (Active Users)',
                  style: TextStyle(
                    color: context.textHigh,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text(
                  '+14.2% Q2 Growth',
                  style: TextStyle(
                    color: DexTheme.accentCyan,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Expanded(
              child: Padding(
                padding: EdgeInsets.only(top: 16.0, bottom: 8.0),
                child: CustomPaint(
                  size: Size.infinite,
                  painter: NeonChartPainter(),
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'].map((month) {
                return Text(
                  month,
                  style: TextStyle(color: context.textLow, fontSize: 10),
                );
              }).toList(),
            ),
          ],
        ),
      );
    }

    if (type == 'chart_table') {
      return Container(
        width: 500,
        decoration: BoxDecoration(
          color: context.primaryColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: context.borderColor, width: 1),
        ),
        child: Column(
          children: [
            // Table Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: context.surfaceColor,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(11),
                  topRight: Radius.circular(11),
                ),
              ),
              child: Row(
                children: [
                  const Expanded(
                    flex: 2,
                    child: Text(
                      'Order ID',
                      style: TextStyle(
                        color: DexTheme.accentCyan,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: Text(
                      'Customer',
                      style: TextStyle(
                        color: context.textHigh,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      'Amount',
                      style: TextStyle(
                        color: context.textHigh,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      'Status',
                      style: TextStyle(
                        color: context.textHigh,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Table Rows
            _buildTableRow(
              '#DX-9982',
              'A. Peterson',
              '\$4,250.00',
              'Settled',
              Colors.greenAccent,
            ),
            _buildTableRow(
              '#DX-9983',
              'L. Mitchell',
              '\$840.00',
              'Settled',
              Colors.greenAccent,
            ),
            _buildTableRow(
              '#DX-9984',
              'J. Sterling',
              '\$12,110.00',
              'Processing',
              Colors.cyanAccent,
            ),
            _buildTableRow(
              '#DX-9985',
              'K. Visser',
              '\$1,920.00',
              'Failed',
              DexTheme.accentPink,
            ),
          ],
        ),
      );
    }

    if (type == 'doc_indexed') {
      return Container(
        width: 320,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: context.primaryColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: context.borderColor, width: 1.5),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.amber.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.picture_as_pdf_rounded,
                    color: Colors.amberAccent,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'API_Specification.pdf',
                        style: TextStyle(
                          color: context.textHigh,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '4.2 MB • Index Complete',
                        style: TextStyle(color: context.textLow, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.check_circle_rounded,
                  color: Colors.greenAccent,
                  size: 20,
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: 1.0,
                minHeight: 4,
                backgroundColor: context.borderColor,
                valueColor: const AlwaysStoppedAnimation<Color>(
                  Colors.greenAccent,
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (type == 'flow_running') {
      return _WorkflowAnimator();
    }

    return const SizedBox.shrink();
  }

  Widget _buildTableRow(
    String id,
    String name,
    String amount,
    String status,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: context.borderColor, width: 0.5),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              id,
              style: TextStyle(color: context.textLow, fontSize: 12),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              name,
              style: TextStyle(
                color: context.textMedium,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              amount,
              style: TextStyle(color: context.textHigh, fontSize: 12),
            ),
          ),
          Expanded(
            flex: 2,
            child: Row(
              children: [
                Container(
                  width: 5,
                  height: 5,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  status,
                  style: TextStyle(
                    color: color,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypingBubble() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildAppAvatar(widget.state.selectedApp),
          const SizedBox(width: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              color: context.secondaryColor,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(18),
                topRight: Radius.circular(18),
                bottomLeft: Radius.circular(4),
                bottomRight: Radius.circular(18),
              ),
              border: Border.all(color: context.borderColor, width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.state.isStreaming
                      ? "Generating response..."
                      : "Dex AI is thinking...",
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const SizedBox(height: 8),
                const _BouncingDotsIndicator(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputArea() {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1000),
        child: Container(
          padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),

          decoration: BoxDecoration(
            color: context.primaryColor,
            border: Border(
              top: BorderSide(color: context.borderColor, width: 1.5),
            ),
          ),
          child: Row(
            children: [
              // Attachment Clip Button
              IconButton(
                icon: Icon(Icons.add_rounded, color: context.textMedium),
                tooltip: 'Add files',
                onPressed: () {
                  widget.state.sendMessage(
                    "Uploaded file API_Specification.pdf",
                  );
                },
              ),
              const SizedBox(width: 8),

              // Main Text Input
              Expanded(
                child: TextField(
                  controller: _textController,
                  onSubmitted: (_) => _handleSend(),
                  style: TextStyle(color: context.textHigh, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: _isListening
                        ? "Listening..."
                        : widget.state.isTyping
                        ? "Dex AI is thinking..."
                        : "Ask me anything...",
                    suffixIcon: AnimatedBuilder(
                      animation: _pulseAnimation,
                      builder: (context, child) {
                        return Transform.scale(
                          scale: _isListening ? _pulseAnimation.value : 1.0,
                          child: IconButton(
                            icon: Icon(
                              _isListening
                                  ? Icons.mic_rounded
                                  : Icons.mic_none_rounded,
                              color: _isListening
                                  ? DexTheme.accentPink
                                  : context.textLow,
                            ),
                            tooltip: _isListening
                                ? 'Tap to stop'
                                : 'Tap to speak',
                            onPressed: widget.state.isTyping
                                ? null
                                : () async {
                                    if (_isListening) {
                                      await stopRecording();
                                      return;
                                    }

                                    final completed =
                                        await VoiceSetupService.isCompleted();

                                    if (!completed) {
                                      final accepted = await showDialog<bool>(
                                        context: context,
                                        builder: (_) =>
                                            const VoiceSetupDialog(),
                                      );

                                      if (accepted != true) {
                                        return;
                                      }

                                      await VoiceSetupService.complete();
                                    }

                                    await startRecording();
                                  },
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),

              // Glowing circular Send Button
              _HoverableStateWidget(
                builder: (context, isHovered) {
                  return Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [
                          DexTheme.accentCyan,
                          DexTheme.accentViolet.withValues(
                            alpha: isHovered ? 1.0 : 0.8,
                          ),
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: DexTheme.accentCyan.withValues(
                            alpha: isHovered ? 0.35 : 0.15,
                          ),
                          blurRadius: isHovered ? 12 : 6,
                          spreadRadius: isHovered ? 2 : 0,
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: widget.state.isTyping || widget.state.isStreaming
                            ? null
                            : () {
                                _lastInputWasVoice = false;
                                _handleSend();
                              },
                        borderRadius: BoxShape.circle.hashCode == 0
                            ? null
                            : BorderRadius.circular(24),
                        child: Center(
                          child: Icon(
                            Icons.send_rounded,
                            color: context.primaryColor,
                            size: 18,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final hr = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    return '$hr:$min';
  }
}

// Bouncing Typing Dots Indicator
class _BouncingDotsIndicator extends StatefulWidget {
  const _BouncingDotsIndicator();

  @override
  State<_BouncingDotsIndicator> createState() => _BouncingDotsIndicatorState();
}

class _BouncingDotsIndicatorState extends State<_BouncingDotsIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (index) {
        return AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            // Offset delay for each dot
            final double val = math.sin(
              (_controller.value * 2 * math.pi) - (index * math.pi / 3),
            );
            final double offset = (val * 4.0).clamp(-4.0, 4.0);

            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 2.5),
              transform: Matrix4.translationValues(0, offset, 0),
              width: 7,
              height: 7,
              decoration: const BoxDecoration(
                color: DexTheme.accentCyan,
                shape: BoxShape.circle,
              ),
            );
          },
        );
      }),
    );
  }
}

// Neon Line Chart Custom Painter
class NeonChartPainter extends CustomPainter {
  const NeonChartPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final points = [0.15, 0.45, 0.35, 0.65, 0.55, 0.85];
    final double stepX = size.width / (points.length - 1);

    final path = Path();
    final fillPath = Path();

    // Start fill path at bottom left
    fillPath.moveTo(0, size.height);

    for (int i = 0; i < points.length; i++) {
      final x = i * stepX;
      final y = size.height * (1.0 - points[i]);
      if (i == 0) {
        path.moveTo(x, y);
        fillPath.lineTo(x, y);
      } else {
        // Smooth bezier curve
        final prevX = (i - 1) * stepX;
        final prevY = size.height * (1.0 - points[i - 1]);
        final controlX1 = prevX + (stepX / 2);
        final controlY1 = prevY;
        final controlX2 = prevX + (stepX / 2);
        final controlY2 = y;

        path.cubicTo(controlX1, controlY1, controlX2, controlY2, x, y);
        fillPath.cubicTo(controlX1, controlY1, controlX2, controlY2, x, y);
      }
    }

    fillPath.lineTo(size.width, size.height);
    fillPath.close();

    // Draw grid horizontal lines
    final gridPaint = Paint()
      ..color = DexTheme.borderDark.withValues(alpha: 0.3)
      ..strokeWidth = 1.0;
    for (int i = 1; i <= 3; i++) {
      final double h = size.height * i / 4;
      canvas.drawLine(Offset(0, h), Offset(size.width, h), gridPaint);
    }

    // Draw fill gradient
    final fillPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          DexTheme.accentCyan.withValues(alpha: 0.25),
          DexTheme.accentCyan.withValues(alpha: 0.0),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Offset.zero & size);
    canvas.drawPath(fillPath, fillPaint);

    // Draw glow line
    final glowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..color = DexTheme.accentCyan.withValues(alpha: 0.4)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    canvas.drawPath(path, glowPaint);

    // Draw main line
    final linePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..shader = const LinearGradient(
        colors: [DexTheme.accentCyan, DexTheme.accentViolet],
      ).createShader(Offset.zero & size);
    canvas.drawPath(path, linePaint);

    // Draw glowing circles at points
    final dotPaint = Paint()..color = DexTheme.textHigh;
    final dotGlowPaint = Paint()
      ..color = DexTheme.accentCyan
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);

    for (int i = 0; i < points.length; i++) {
      final x = i * stepX;
      final y = size.height * (1.0 - points[i]);
      canvas.drawCircle(Offset(x, y), 5, dotGlowPaint);
      canvas.drawCircle(Offset(x, y), 2.5, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Stateful workflow checklist animator
class _WorkflowAnimator extends StatefulWidget {
  @override
  State<_WorkflowAnimator> createState() => _WorkflowAnimatorState();
}

class _WorkflowAnimatorState extends State<_WorkflowAnimator> {
  int _completedStepIndex = 0;
  Timer? _timer;

  final List<String> _steps = [
    'Verifying webhook security payload...',
    'Extracting order schema JSON...',
    'Writing row entry to dex_prodDB...',
    'Routing payload confirmation alert to Slack channel...',
    'Workflow Execution COMPLETE.',
  ];

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 900), (t) {
      if (_completedStepIndex < _steps.length - 1) {
        setState(() {
          _completedStepIndex++;
        });
      } else {
        _timer?.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 380,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: DexTheme.primaryDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: DexTheme.borderDark, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.play_circle_outline_rounded,
                    color: DexTheme.accentPink,
                    size: 16,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Workflow execution: Auto-Alert',
                    style: TextStyle(
                      color: DexTheme.textHigh,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              if (_completedStepIndex < _steps.length - 1)
                const SizedBox(
                  width: 12,
                  height: 12,
                  child: CircularProgressIndicator(
                    strokeWidth: 1.5,
                    color: DexTheme.accentPink,
                  ),
                )
              else
                const Icon(
                  Icons.check_circle_rounded,
                  color: Colors.greenAccent,
                  size: 14,
                ),
            ],
          ),
          const SizedBox(height: 14),
          Column(
            children: List.generate(_steps.length, (idx) {
              final isDone = idx < _completedStepIndex;
              final isCurrent = idx == _completedStepIndex;
              final isFuture = idx > _completedStepIndex;

              Color txtColor = DexTheme.textLow;
              IconData icon = Icons.circle_outlined;
              Color iconColor = DexTheme.textLow;

              if (isDone) {
                txtColor = DexTheme.textMedium;
                icon = Icons.check_circle_rounded;
                iconColor = Colors.greenAccent;
              } else if (isCurrent) {
                txtColor = DexTheme.textHigh;
                icon = Icons.radio_button_checked_rounded;
                iconColor = idx == _steps.length - 1
                    ? Colors.greenAccent
                    : DexTheme.accentPink;
              }

              if (isFuture) return const SizedBox.shrink();

              return Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  children: [
                    Icon(icon, color: iconColor, size: 14),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _steps[idx],
                        style: TextStyle(
                          color: txtColor,
                          fontSize: 11.5,
                          fontWeight: isCurrent
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

// Helper hover state widget builder
class _HoverableStateWidget extends StatefulWidget {
  final Widget Function(BuildContext context, bool isHovered) builder;

  const _HoverableStateWidget({required this.builder});

  @override
  State<_HoverableStateWidget> createState() => _HoverableStateWidgetState();
}

class _HoverableStateWidgetState extends State<_HoverableStateWidget> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: widget.builder(context, _isHovered),
    );
  }
}
