import 'package:flutter/material.dart';
import '../theme.dart';

class DexLogo extends StatelessWidget {
  final double size;
  final bool showText;
  final bool animateGlow;

  const DexLogo({
    super.key,
    this.size = 48,
    this.showText = true,
    this.animateGlow = false,
  });

  @override
  Widget build(BuildContext context) {
    if (showText) {
      // Return the full logo with company name
      return Image.asset(
        'assets/logo_full.png',
        height: size,
        fit: BoxFit.contain,
      );
    }

    // For icon-only mode (showText = false)
    Widget logoIcon = Image.asset(
      'assets/logo_icon.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
    );

    if (animateGlow) {
      return SizedBox(
        width: size * 1.5,
        height: size * 1.5,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Background pulsing glow matching yellow theme
            Container(
              width: size * 1.3,
              height: size * 1.3,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    DexTheme.accentCyan.withValues(alpha: 0.35), // Yellow
                    DexTheme.accentViolet.withValues(alpha: 0.1), // Metallic Grey
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            logoIcon,
          ],
        ),
      );
    }

    return logoIcon;
  }
}
