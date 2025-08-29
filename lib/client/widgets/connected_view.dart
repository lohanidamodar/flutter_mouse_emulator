import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'control_button.dart';

/// A widget that displays the touchpad and controls when connected to the server
class ConnectedView extends StatelessWidget {
  final String serverIp;
  final Function(PointerDownEvent) onPointerDown;
  final Function(PointerUpEvent) onPointerUp;
  final Function(String) onSendCommand;
  final Function(String, Color) showSafeSnackBar;
  final Function(String) startContinuousScroll;
  final VoidCallback stopContinuousScroll;

  const ConnectedView({
    super.key,
    required this.serverIp,
    required this.onPointerDown,
    required this.onPointerUp,
    required this.onSendCommand,
    required this.showSafeSnackBar,
    required this.startContinuousScroll,
    required this.stopContinuousScroll,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Status indicator
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 12),
          color: Colors.green,
          child: Text(
            '🟢 Connected to $serverIp',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        // Touchpad area - expanded to fill available space
        Expanded(
          flex: 3,
          child: Listener(
            onPointerDown: onPointerDown,
            onPointerUp: onPointerUp,
            child: RawGestureDetector(
              gestures: {
                // Handle pan movements (cursor movement)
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
                // Handle single tap (left click)
                TapGestureRecognizer:
                    GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
                      () => TapGestureRecognizer(),
                      (TapGestureRecognizer instance) {
                        instance.onTap = () {
                          onSendCommand('click:left');
                          showSafeSnackBar('🖱️ Left Click', Colors.blue);
                        };
                      },
                    ),
                // Handle two-finger scroll
                ScaleGestureRecognizer:
                    GestureRecognizerFactoryWithHandlers<
                      ScaleGestureRecognizer
                    >(() => ScaleGestureRecognizer(), (
                      ScaleGestureRecognizer instance,
                    ) {
                      instance.onUpdate = (details) {
                        if (details.pointerCount == 2) {
                          double delta = details.focalPointDelta.dy;
                          if (delta.abs() > 2) {
                            // Threshold to avoid tiny movements
                            onSendCommand(
                              'scroll:${delta > 0 ? 'down' : 'up'}',
                            );
                          }
                        }
                      };
                    }),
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
                    // Full area touchpad - invisible but interactive
                    const SizedBox(
                      width: double.infinity,
                      height: double.infinity,
                    ),
                    // Visual content in center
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
                                  '• Tap for left click',
                                  style: TextStyle(color: Colors.grey),
                                ),
                                Text(
                                  '• Two-finger tap for right click',
                                  style: TextStyle(color: Colors.grey),
                                ),
                                Text(
                                  '• Two-finger slide to scroll',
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

        // Control buttons
        Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Click buttons
              Row(
                children: [
                  Expanded(
                    child: ControlButton(
                      text: 'Left Click',
                      icon: Icons.mouse,
                      color: Colors.blue,
                      onPressed: () {
                        onSendCommand('click:left');
                        showSafeSnackBar('🖱️ Left Click', Colors.blue);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ControlButton(
                      text: 'Right Click',
                      icon: Icons.mouse,
                      color: Colors.orange,
                      onPressed: () {
                        onSendCommand('click:right');
                        showSafeSnackBar('🖱️ Right Click', Colors.orange);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Scroll buttons
              Row(
                children: [
                  Expanded(
                    child: ControlButton(
                      text: 'Scroll Up',
                      icon: Icons.keyboard_arrow_up,
                      color: Colors.green,
                      onPressed: () {
                        onSendCommand('scroll:up');
                        showSafeSnackBar('🖱️ Scroll Up', Colors.green);
                      },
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
                      onPressed: () {
                        onSendCommand('scroll:down');
                        showSafeSnackBar('🖱️ Scroll Down', Colors.green);
                      },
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
