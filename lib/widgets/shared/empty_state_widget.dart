import 'package:flutter/material.dart';
import '../custom/gradient_button.dart';

class EmptyStateWidget extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? buttonText;
  final VoidCallback? onButtonPressed;
  final List<Color>? buttonGradient;

  const EmptyStateWidget({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.buttonText,
    this.onButtonPressed,
    this.buttonGradient,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon Container
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: const Color(0xFF2196F3).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 56,
                color: const Color(0xFF2196F3).withOpacity(0.7),
              ),
            ),

            const SizedBox(height: 24),

            // Title
            Text(
              title,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D3142),
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 12),

            // Subtitle
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 15,
                color: Color(0xFF9095A0),
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),

            // Button
            if (buttonText != null && onButtonPressed != null) ...[
              const SizedBox(height: 32),
              GradientButton(
                text: buttonText!,
                onPressed: onButtonPressed,
                gradientColors: buttonGradient ??
                    const [Color(0xFF2196F3), Color(0xFF1565C0)],
                width: 200,
              ),
            ],
          ],
        ),
      ),
    );
  }
}