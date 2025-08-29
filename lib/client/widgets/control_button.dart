import 'package:flutter/material.dart';

/// A custom control button widget for client controls
class ControlButton extends StatelessWidget {
  final String text;
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;
  final VoidCallback? onPressedDown;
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
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
