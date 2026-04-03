import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'control_button.dart';

/// A widget that displays the touchpad interface and control buttons when
/// connected to a mouse server.
///
/// Provides gesture detection for mouse movement (pan), left click (tap),
/// two-finger scroll, and explicit control buttons.
class ConnectedView extends StatelessWidget {
  /// The IP address of the connected server (displayed in the status bar).
  final String serverIp;

  /// Called when a pointer contacts the screen (for two-finger tap detection).
  final Function(PointerDownEvent) onPointerDown;

  /// Called when a pointer leaves the screen (for two-finger tap detection).
  final Function(PointerUpEvent) onPointerUp;

  /// Called to send a command string to the server.
  final Function(String) onSendCommand;

  /// Called to start continuous scrolling in the given direction.
  final Function(String) startContinuousScroll;

  /// Called to stop continuous scrolling.
  final VoidCallback stopContinuousScroll;

  const ConnectedView({
    super.key,
    required this.serverIp,
    required this.onPointerDown,
    required this.onPointerUp,
    required this.onSendCommand,
    required this.startContinuousScroll,
    required this.stopContinuousScroll,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 12),
          color: Colors.green,
          child: Text(
            'Connected to $serverIp',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Expanded(
          flex: 3,
          child: Listener(
            onPointerDown: onPointerDown,
            onPointerUp: onPointerUp,
            child: RawGestureDetector(
              gestures: {
                PanGestureRecognizer:
                    GestureRecognizerFactoryWithHandlers<PanGestureRecognizer>(
                  () => PanGestureRecognizer(),
                  (PanGestureRecognizer instance) {
                    instance.onUpdate = (details) {
                      onSendCommand(
                        'move:${details.delta.dx},${details.delta.dy}',
                      );
                    };
                  },
                ),
                TapGestureRecognizer:
                    GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
                  () => TapGestureRecognizer(),
                  (TapGestureRecognizer instance) {
                    instance.onTap = () {
                      onSendCommand('click:left');
                    };
                  },
                ),
                ScaleGestureRecognizer:
                    GestureRecognizerFactoryWithHandlers<ScaleGestureRecognizer>(
                  () => ScaleGestureRecognizer(),
                  (ScaleGestureRecognizer instance) {
                    instance.onUpdate = (details) {
                      if (details.pointerCount == 2) {
                        final delta = details.focalPointDelta.dy;
                        if (delta.abs() > 2) {
                          onSendCommand(
                            'scroll:${delta > 0 ? 'down' : 'up'}',
                          );
                        }
                      }
                    };
                  },
                ),
              },
              child: Container(
                margin: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Colors.grey[200]!, Colors.grey[300]!],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    const SizedBox(
                      width: double.infinity,
                      height: double.infinity,
                    ),
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.touch_app,
                            size: 50,
                            color: Colors.blue,
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Touch to Move',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.blue.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Column(
                              children: [
                                Text(
                                  'Tap for left click',
                                  style: TextStyle(color: Colors.grey),
                                ),
                                Text(
                                  'Two-finger tap for right click',
                                  style: TextStyle(color: Colors.grey),
                                ),
                                Text(
                                  'Two-finger slide to scroll',
                                  style: TextStyle(color: Colors.grey),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: ControlButton(
                      text: 'Left Click',
                      icon: Icons.mouse,
                      color: Colors.blue,
                      onPressed: () => onSendCommand('click:left'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ControlButton(
                      text: 'Right Click',
                      icon: Icons.mouse,
                      color: Colors.orange,
                      onPressed: () => onSendCommand('click:right'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ControlButton(
                      text: 'Scroll Up',
                      icon: Icons.keyboard_arrow_up,
                      color: Colors.green,
                      onPressed: () => onSendCommand('scroll:up'),
                      onPressedDown: () => startContinuousScroll('up'),
                      onPressedUp: stopContinuousScroll,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ControlButton(
                      text: 'Scroll Down',
                      icon: Icons.keyboard_arrow_down,
                      color: Colors.green,
                      onPressed: () => onSendCommand('scroll:down'),
                      onPressedDown: () => startContinuousScroll('down'),
                      onPressedUp: stopContinuousScroll,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
