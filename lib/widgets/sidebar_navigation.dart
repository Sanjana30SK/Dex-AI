import 'package:flutter/material.dart';
import '../models/chat_state.dart';
import '../theme.dart';
import 'dex_logo.dart';

class SidebarNavigation extends StatelessWidget {
  final ChatState state;

  const SidebarNavigation({
    super.key,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 320,
      decoration: const BoxDecoration(
        color: DexTheme.secondaryDark,
        border: Border(
          right: BorderSide(color: DexTheme.borderDark, width: 1.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Logo Section (Top Left)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
            child: DexLogo(size: 38),
          ),

          // Divider
          Container(
            height: 1,
            margin: const EdgeInsets.symmetric(horizontal: 20),
            color: DexTheme.borderDark.withValues(alpha: 0.5),
          ),
          
          const SizedBox(height: 24),

          // Section Title
          // 2. Spacer to separate Top Logo and Footer
          const Spacer(),

          // 3. Footer Profile & Connection Status
          _buildFooter(),
        ],
      ),
    );
  }



  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: DexTheme.primaryDark,
        border: Border(
          top: BorderSide(color: DexTheme.borderDark, width: 1.5),
        ),
      ),
      child: Column(
        children: [
          // Connection Status
          const Row(
            children: [
              _BlinkingDot(),
              SizedBox(width: 10),
              Text(
                'CORE INTERFACE ONLINE',
                style: TextStyle(
                  color: DexTheme.textMedium,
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
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: DexTheme.accentCyan, width: 1.5),
                  gradient: const LinearGradient(
                    colors: [DexTheme.accentCyan, DexTheme.accentViolet],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: const Center(
                  child: Text(
                    'S',
                    style: TextStyle(
                      color: DexTheme.primaryDark,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sanjana',
                      style: TextStyle(
                        color: DexTheme.textHigh,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      'Premium Developer',
                      style: TextStyle(
                        color: DexTheme.textLow,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.settings_outlined, color: DexTheme.textMedium),
                iconSize: 20,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () {},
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

class _BlinkingDotState extends State<_BlinkingDot> with SingleTickerProviderStateMixin {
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
            )
          ],
        ),
      ),
    );
  }
}

