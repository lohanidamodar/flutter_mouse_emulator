import 'package:flutter/material.dart';

/// A styled button widget for mouse control actions.
///
/// Supports optional long-press behavior via [onPressedDown] and [onPressedUp]
/// callbacks, useful for continuous scrolling.
class ControlButton extends StatelessWidget {
  /// The button label text.
  final String text;

  /// The icon displayed above the label.
  final IconData icon;

  /// The button's background color.
  final Color color;

  /// Called when the button is tapped.
  final VoidCallback onPressed;

  /// Called when the button press begins (for long-press/hold behavior).
  final VoidCallback? onPressedDown;

  /// Called when the button press ends (for long-press/hold behavior).
  final VoidCallback? onPressedUp;

  const ControlButton({
    super.key,
    required this.text,
    required this.icon,
    required this.color,
    required this.onPressed,
    this.onPressedDown,
    this.onPressedUp,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: onPressedDown != null ? (_) => onPressedDown!() : null,
      onTapUp: onPressedUp != null ? (_) => onPressedUp!() : null,
      onTapCancel: onPressedUp,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 4,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 24),
            const SizedBox(height: 4),
            Text(
              text,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
