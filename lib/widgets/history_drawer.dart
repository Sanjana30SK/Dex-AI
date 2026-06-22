import 'package:flutter/material.dart';
import '../models/chat_state.dart';
import '../theme.dart';

class HistoryDrawer extends StatelessWidget {
  final ChatState state;

  const HistoryDrawer({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: context.isDarkMode
          ? context.secondaryColor
          : const Color(0xFFF8FAFC),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Drawer Header Title
          Padding(
            padding: const EdgeInsets.only(
              left: 24.0,
              right: 24.0,
              top: 40.0,
              bottom: 20.0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'CHATS',
                  style: TextStyle(
                    color: context.isDarkMode
                        ? context.textLow
                        : DexTheme.textMediumLight,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
                IconButton(
                  icon: Icon(
                    Icons.close_rounded,
                    color: context.textMedium,
                    size: 20,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),

          // 2. "New Chat" Action Button
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 8.0,
            ),
            child: _HoverableButton(
              onTap: () {
                state.createNewSession();
                Navigator.of(context).pop(); // Close drawer on mobile
              },
              builder: (context, isHovered) {
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(vertical: 14.0),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    gradient: LinearGradient(
                      colors: [
                        DexTheme.accentCyan.withValues(
                          alpha: isHovered ? 0.25 : 0.12,
                        ),
                        DexTheme.accentViolet.withValues(
                          alpha: isHovered ? 0.15 : 0.06,
                        ),
                      ],
                    ),
                    border: Border.all(
                      color: isHovered
                          ? DexTheme.accentCyan.withValues(alpha: 0.5)
                          : context.borderColor,
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.add_rounded,
                        color: DexTheme.accentCyan,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'New Chat',
                        style: TextStyle(
                          color: context.isDarkMode
                              ? DexTheme.textHigh
                              : DexTheme.textHighLight,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 16),

          // 3. Conversation List
          Expanded(
            child: ListenableBuilder(
              listenable: state,
              builder: (context, child) {
                final sessions = state.sessions;
                if (sessions.isEmpty) {
                  return Center(
                    child: Text(
                      'No chat history yet',
                      style: TextStyle(color: context.textLow, fontSize: 13),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  itemCount: sessions.length,
                  itemBuilder: (context, index) {
                    final session = sessions[index];
                    final isSelected = state.currentSessionId == session.id;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10.0),
                      child: _HoverableButton(
                        onTap: () {
                          state.selectSession(session.id);
                          Navigator.of(context).pop(); // Close drawer
                        },
                        builder: (context, isHovered) {
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              color: isSelected
                                  ? (context.isDarkMode
                                        ? DexTheme.accentCyan.withValues(
                                            alpha: 0.08,
                                          )
                                        : const Color(0xFFFFF8E1))
                                  : (isHovered
                                        ? (context.isDarkMode
                                              ? context.surfaceColor
                                              : const Color(0xFFF1F5F9))
                                        : Colors.transparent),
                              border: Border.all(
                                color: isSelected
                                    ? DexTheme.accentCyan.withValues(alpha: 0.3)
                                    : (isHovered
                                          ? context.borderColor
                                          : Colors.transparent),
                                width: 1.5,
                              ),
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12.0,
                                vertical: 2.0,
                              ),
                              dense: true,
                              leading: Icon(
                                Icons.chat_bubble_outline_rounded,
                                color: isSelected
                                    ? DexTheme.accentCyan
                                    : (context.isDarkMode
                                          ? context.textMedium
                                          : DexTheme.textHighLight),
                                size: 16,
                              ),
                              title: Text(
                                session.title,
                                style: TextStyle(
                                  color: isSelected
                                      ? (context.isDarkMode
                                            ? DexTheme.textHigh
                                            : DexTheme.textHighLight)
                                      : (context.isDarkMode
                                            ? context.textMedium
                                            : DexTheme.textHighLight),
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.w500,
                                  fontSize: 13,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: isHovered || isSelected
                                  ? IconButton(
                                      icon: const Icon(
                                        Icons.delete_outline_rounded,
                                        size: 16,
                                      ),
                                      color: DexTheme.accentPink.withValues(
                                        alpha: 0.8,
                                      ),
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                      onPressed: () {
                                        // Prevents clicking tile itself when deleting
                                        state.deleteSession(session.id);
                                      },
                                    )
                                  : null,
                            ),
                          );
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // 4. Footer profile information
          _buildFooter(context),
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.primaryColor,
        border: Border(top: BorderSide(color: context.borderColor, width: 1.5)),
      ),
      child: Column(
        children: [
          // Connection Status
          Row(
            children: [
              const _BlinkingDot(),
              const SizedBox(width: 10),
              Text(
                'CORE INTERFACE ONLINE',
                style: TextStyle(
                  color: context.isDarkMode
                      ? context.textLow
                      : DexTheme.textMediumLight,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // User Info
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: DexTheme.accentCyan, width: 1.5),
                  gradient: const LinearGradient(
                    colors: [DexTheme.accentCyan, DexTheme.accentViolet],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Center(
                  child: Text(
                    'S',
                    style: TextStyle(
                      color: context.primaryColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sanjana',
                      style: TextStyle(
                        color: context.textHigh,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      'Premium Developer',
                      style: TextStyle(
                        color: context.isDarkMode
                            ? context.textLow
                            : DexTheme.textMediumLight,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Blinking Dot Widget for system status
class _BlinkingDot extends StatefulWidget {
  const _BlinkingDot();

  @override
  State<_BlinkingDot> createState() => _BlinkingDotState();
}

class _BlinkingDotState extends State<_BlinkingDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: 0.3, end: 1.0).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _animation,
      child: Container(
        width: 8,
        height: 8,
        decoration: const BoxDecoration(
          color: Colors.greenAccent,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.greenAccent,
              blurRadius: 4,
              spreadRadius: 1,
            ),
          ],
        ),
      ),
    );
  }
}

// Simple hover state helper wrapper for widgets
class _HoverableButton extends StatefulWidget {
  final Widget Function(BuildContext context, bool isHovered) builder;
  final VoidCallback onTap;

  const _HoverableButton({required this.builder, required this.onTap});

  @override
  State<_HoverableButton> createState() => _HoverableButtonState();
}

class _HoverableButtonState extends State<_HoverableButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: widget.builder(context, _isHovered),
      ),
    );
  }
}
