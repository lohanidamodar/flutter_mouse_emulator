import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'dart:io';
import 'dart:convert';
import 'dart:async';

class MouseClient {
  Socket? _socket;
  bool _isConnected = false;
  Function(String)? onConnectionError;
  Function()? onAutoReconnect;

  bool get isConnected => _isConnected;

  Future<String> connect(String ip, int port) async {
    try {
      _socket?.close();
      _socket = await Socket.connect(ip, port);
      _isConnected = true;
      return 'Connected successfully';
    } on SocketException catch (e) {
      _isConnected = false;
      return 'Connection failed: ${e.message}';
    } catch (e) {
      _isConnected = false;
      return 'Connection failed: $e';
    }
  }

  Future<void> send(String message) async {
    try {
      if (_isConnected && _socket != null) {
        _socket!.add(utf8.encode(message));
      }
    } on SocketException catch (e) {
      _isConnected = false;
      onConnectionError?.call('Connection lost: ${e.message}');
      onAutoReconnect?.call();
    } catch (e) {
      _isConnected = false;
      onConnectionError?.call('Send error: $e');
      onAutoReconnect?.call();
    }
  }

  void disconnect() {
    try {
      _socket?.close();
    } catch (e) {
      print('Disconnect error: $e');
    } finally {
      _isConnected = false;
      _socket = null;
    }
  }
}

void main() {
  runApp(
    MaterialApp(
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: Scaffold(body: MouseApp()),
    ),
  );
}

class MouseApp extends StatefulWidget {
  const MouseApp({super.key});

  @override
  State<MouseApp> createState() => _MouseAppState();
}

class _MouseAppState extends State<MouseApp> {
  final MouseClient client = MouseClient();
  final ipController = TextEditingController(text: '192.168.68.59');
  bool connecting = false;
  String statusMessage = 'Not connected';

  // Two-finger tap detection variables
  Set<int> _activePointers = {};
  bool _isTwoFingerTapInProgress = false;
  DateTime? _firstPointerDownTime;
  DateTime? _secondPointerDownTime;
  Timer? _scrollTimer;

  @override
  void initState() {
    super.initState();
    client.onConnectionError = _showToastAndReconnect;
    client.onAutoReconnect = _autoReconnect;
  }

  @override
  void dispose() {
    client.disconnect();
    super.dispose();
  }

  void _showToastAndReconnect(String message) {
    if (mounted) {
      try {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
      } catch (e) {
        print('Could not show SnackBar: $e');
      }
    }
    setState(() {
      statusMessage = message;
    });
  }

  void _showSafeSnackBar(String message, Color backgroundColor) {
    if (mounted) {
      try {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: backgroundColor,
            duration: Duration(milliseconds: 500),
          ),
        );
      } catch (e) {
        print('Could not show SnackBar: $e');
      }
    }
  }

  void _onPointerDown(PointerDownEvent event) {
    _activePointers.add(event.pointer);

    if (_activePointers.length == 1) {
      _firstPointerDownTime = DateTime.now();
    } else if (_activePointers.length == 2) {
      _secondPointerDownTime = DateTime.now();
      _isTwoFingerTapInProgress = true;
    }
  }

  void _onPointerUp(PointerUpEvent event) {
    _activePointers.remove(event.pointer);

    if (_isTwoFingerTapInProgress && _activePointers.isEmpty) {
      // Check if it was a quick two-finger tap
      if (_firstPointerDownTime != null && _secondPointerDownTime != null) {
        final timeDiff = _secondPointerDownTime!
            .difference(_firstPointerDownTime!)
            .inMilliseconds;
        final upTime = DateTime.now();
        final totalDuration = upTime
            .difference(_firstPointerDownTime!)
            .inMilliseconds;

        // Two fingers pressed within 200ms and total duration less than 500ms
        if (timeDiff.abs() <= 200 && totalDuration <= 500) {
          client.send('click:right');
          _showSafeSnackBar('🖱️ Right Click (Two Finger)', Colors.orange);
        }
      }

      // Reset state
      _isTwoFingerTapInProgress = false;
      _firstPointerDownTime = null;
      _secondPointerDownTime = null;
    }
  }

  void _autoReconnect() {
    if (!connecting) {
      Future.delayed(Duration(seconds: 2), () {
        if (!client.isConnected && !connecting) {
          _connectToServer();
        }
      });
    }
  }

  Future<void> _connectToServer() async {
    setState(() {
      connecting = true;
      statusMessage = 'Connecting...';
    });

    final result = await client.connect(ipController.text, 4040);

    setState(() {
      connecting = false;
      statusMessage = result;
    });

    if (client.isConnected && mounted) {
      // Add a small delay to ensure Scaffold is ready
      Future.delayed(Duration(milliseconds: 100), () {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Connected successfully!'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2),
            ),
          );
        }
      });
    }
  }

  void _disconnect() {
    client.disconnect();
    setState(() {
      statusMessage = 'Disconnected';
    });
  }

  void _startContinuousScroll(String direction) {
    _scrollTimer?.cancel();
    _scrollTimer = Timer.periodic(Duration(milliseconds: 100), (_) {
      client.send('scroll:$direction');
    });
  }

  void _stopContinuousScroll() {
    _scrollTimer?.cancel();
    _scrollTimer = null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Wireless Mouse'),
        backgroundColor: client.isConnected ? Colors.green : Colors.red,
        foregroundColor: Colors.white,
        actions: client.isConnected
            ? [
                IconButton(
                  icon: Icon(Icons.logout),
                  onPressed: _disconnect,
                  tooltip: 'Disconnect',
                ),
              ]
            : null,
      ),
      body: client.isConnected ? _buildConnectedView() : _buildConnectionView(),
    );
  }

  Widget _buildConnectionView() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.computer, size: 80, color: Colors.grey[400]),
          SizedBox(height: 30),
          Text(
            'Connect to Mouse Server',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.grey[700],
            ),
          ),
          SizedBox(height: 30),
          TextField(
            controller: ipController,
            decoration: InputDecoration(
              labelText: 'Server IP Address',
              hintText: '192.168.68.59',
              prefixIcon: Icon(Icons.wifi),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: Colors.grey[50],
            ),
            enabled: !connecting,
            keyboardType: TextInputType.numberWithOptions(decimal: true),
          ),
          SizedBox(height: 20),
          Text(
            statusMessage,
            style: TextStyle(
              color: client.isConnected ? Colors.green : Colors.red,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 30),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: connecting ? null : _connectToServer,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: connecting
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation(Colors.white),
                          ),
                        ),
                        SizedBox(width: 10),
                        Text('Connecting...'),
                      ],
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.link),
                        SizedBox(width: 8),
                        Text('Connect', style: TextStyle(fontSize: 16)),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConnectedView() {
    return Column(
      children: [
        // Status indicator
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(vertical: 12),
          color: Colors.green,
          child: Text(
            '🟢 Connected to ${ipController.text}',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),

        // Touchpad area - expanded to fill available space
        Expanded(
          flex: 3,
          child: Listener(
            onPointerDown: _onPointerDown,
            onPointerUp: _onPointerUp,
            child: RawGestureDetector(
              gestures: {
                // Handle pan movements (cursor movement)
                PanGestureRecognizer:
                    GestureRecognizerFactoryWithHandlers<PanGestureRecognizer>(
                      () => PanGestureRecognizer(),
                      (PanGestureRecognizer instance) {
                        instance.onUpdate = (details) {
                          client.send(
                            'move:${details.delta.dx},${details.delta.dy}',
                          );
                        };
                      },
                    ),
                // Handle single tap (left click)
                TapGestureRecognizer:
                    GestureRecognizerFactoryWithHandlers<
                      TapGestureRecognizer
                    >(() => TapGestureRecognizer(), (
                      TapGestureRecognizer instance,
                    ) {
                      instance.onTap = () {
                        // Only register left click if it's not a two-finger tap
                        if (!_isTwoFingerTapInProgress) {
                          client.send('click:left');
                          _showSafeSnackBar('🖱️ Left Click', Colors.blue);
                        }
                      };
                    }),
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
                            client.send('scroll:${delta > 0 ? 'down' : 'up'}');
                          }
                        }
                      };
                    }),
              },
              child: Container(
                margin: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Colors.grey[200]!, Colors.grey[300]!],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: Offset(0, 5),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    // Full area touchpad - invisible but interactive
                    Container(width: double.infinity, height: double.infinity),
                    // Visual content in center
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.touch_app,
                            size: 50,
                            color: Colors.grey[600],
                          ),
                          SizedBox(height: 15),
                          Text(
                            'Touchpad',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[700],
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Move anywhere • Tap for left click • Two fingers for right click',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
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
          padding: EdgeInsets.all(16),
          child: Column(
            children: [
              // Click buttons
              Row(
                children: [
                  Expanded(
                    child: _buildControlButton(
                      'Left Click',
                      Icons.mouse,
                      Colors.blue,
                      () => client.send('click:left'),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: _buildControlButton(
                      'Right Click',
                      Icons.mouse,
                      Colors.orange,
                      () => client.send('click:right'),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12),
              // Scroll buttons
              Row(
                children: [
                  Expanded(
                    child: _buildControlButton(
                      'Scroll Up',
                      Icons.keyboard_arrow_up,
                      Colors.green,
                      () => client.send('scroll:up'),
                      onPressedDown: () => _startContinuousScroll('up'),
                      onPressedUp: _stopContinuousScroll,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: _buildControlButton(
                      'Scroll Down',
                      Icons.keyboard_arrow_down,
                      Colors.red,
                      () => client.send('scroll:down'),
                      onPressedDown: () => _startContinuousScroll('down'),
                      onPressedUp: _stopContinuousScroll,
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

  Widget _buildControlButton(
    String text,
    IconData icon,
    Color color,
    VoidCallback onPressed, {
    VoidCallback? onPressedDown,
    VoidCallback? onPressedUp,
  }) {
    return GestureDetector(
      onTap: onPressed,
      onTapDown: (_) {
        if (onPressedDown != null) onPressedDown();
      },
      onTapUp: (_) {
        if (onPressedUp != null) onPressedUp();
      },
      onTapCancel: () {
        if (onPressedUp != null) onPressedUp();
      },
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          padding: EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 4,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 24),
            SizedBox(height: 4),
            Text(
              text,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
