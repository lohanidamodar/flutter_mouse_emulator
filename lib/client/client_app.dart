import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'services/mouse_client_service.dart';
import 'widgets/connection_view.dart';
import 'widgets/connected_view.dart';

/// Entry point for the client application
void main() {
  runApp(
    MaterialApp(
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: ChangeNotifierProvider(
        create: (_) => MouseClientService(),
        child: const MouseClientApp(),
      ),
    ),
  );
}

/// Main client application widget
class MouseClientApp extends StatefulWidget {
  const MouseClientApp({super.key});

  @override
  State<MouseClientApp> createState() => _MouseClientAppState();
}

class _MouseClientAppState extends State<MouseClientApp> {
  final ipController = TextEditingController(text: '192.168.1.1');
  bool connecting = false;
  String statusMessage = 'Not connected';

  // Two-finger tap detection variables
  final Set<int> _activePointers = {};
  bool _isTwoFingerTapInProgress = false;
  DateTime? _firstPointerDownTime;
  DateTime? _secondPointerDownTime;
  Timer? _scrollTimer;

  @override
  void initState() {
    super.initState();

    // Initialize service callbacks after frame is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final clientService = Provider.of<MouseClientService>(
        context,
        listen: false,
      );
      clientService.onConnectionError = _showToastAndReconnect;
      clientService.onAutoReconnect = _autoReconnect;
      clientService.onRetryAttempt = _showRetryMessage;
    });
  }

  @override
  void dispose() {
    _scrollTimer?.cancel();
    ipController.dispose();
    super.dispose();
  }

  /// Show a toast message and attempt reconnection on error
  void _showToastAndReconnect(String message) {
    debugPrint('Connection error callback triggered: $message'); // Debug log
    if (mounted) {
      try {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: message.contains('Retry')
                ? Colors.orange
                : Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      } catch (e) {
        debugPrint('Could not show SnackBar: $e');
      }
    }
    setState(() {
      statusMessage = message;
    });
  }

  /// Show a snackbar message with appropriate styling
  void _showSafeSnackBar(String message, Color backgroundColor) {
    if (mounted) {
      try {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: backgroundColor,
            duration: const Duration(milliseconds: 500),
          ),
        );
      } catch (e) {
        debugPrint('Could not show SnackBar: $e');
      }
    }
  }

  /// Show a retry message with loading indicator
  void _showRetryMessage(String message) {
    debugPrint('Retry message callback triggered: $message'); // Debug log
    if (mounted) {
      try {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation(Colors.white),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(message)),
              ],
            ),
            backgroundColor: Colors.orange,
            duration: const Duration(seconds: 2),
          ),
        );
      } catch (e) {
        debugPrint('Could not show retry SnackBar: $e');
      }
    }
  }

  /// Handle pointer down events for two-finger tap detection
  void _onPointerDown(PointerDownEvent event) {
    _activePointers.add(event.pointer);

    if (_activePointers.length == 1) {
      _firstPointerDownTime = DateTime.now();
    } else if (_activePointers.length == 2) {
      _secondPointerDownTime = DateTime.now();
      _isTwoFingerTapInProgress = true;
    }
  }

  /// Handle pointer up events for two-finger tap detection
  void _onPointerUp(PointerUpEvent event) {
    _activePointers.remove(event.pointer);

    final clientService = Provider.of<MouseClientService>(
      context,
      listen: false,
    );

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
          clientService.send('click:right');
          _showSafeSnackBar('🖱️ Right Click (Two Finger)', Colors.orange);
        }
      }

      // Reset state
      _isTwoFingerTapInProgress = false;
      _firstPointerDownTime = null;
      _secondPointerDownTime = null;
    }
  }

  /// Attempt to automatically reconnect after a delay
  void _autoReconnect() {
    debugPrint('Auto reconnect callback triggered'); // Debug log
    if (!connecting) {
      Future.delayed(const Duration(seconds: 2), () {
        if (!mounted) return;
        if (!Provider.of<MouseClientService>(
              context,
              listen: false,
            ).isConnected &&
            !connecting &&
            mounted) {
          debugPrint('Attempting auto reconnection...'); // Debug log
          _connectToServer();
        }
      });
    }
  }

  /// Connect to the server with the specified IP
  Future<void> _connectToServer() async {
    setState(() {
      connecting = true;
      statusMessage = 'Connecting...';
    });

    final clientService = Provider.of<MouseClientService>(
      context,
      listen: false,
    );
    final result = await clientService.connect(ipController.text, 4040);

    setState(() {
      connecting = false;
      statusMessage = result;
    });

    if (clientService.isConnected && mounted) {
      // Add a small delay to ensure Scaffold is ready
      Future.delayed(const Duration(milliseconds: 100), () {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Connected successfully!'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2),
            ),
          );
        }
      });
    }
  }

  /// Disconnect from the server
  void _disconnect() {
    final clientService = Provider.of<MouseClientService>(
      context,
      listen: false,
    );
    clientService.disconnect();
    setState(() {
      statusMessage = 'Disconnected';
    });
  }

  /// Start continuous scrolling in the specified direction
  void _startContinuousScroll(String direction) {
    _scrollTimer?.cancel();
    final clientService = Provider.of<MouseClientService>(
      context,
      listen: false,
    );
    _scrollTimer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      clientService.send('scroll:$direction');
    });
  }

  /// Stop continuous scrolling
  void _stopContinuousScroll() {
    _scrollTimer?.cancel();
    _scrollTimer = null;
  }

  @override
  Widget build(BuildContext context) {
    final clientService = Provider.of<MouseClientService>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Wireless Mouse'),
        backgroundColor: clientService.isConnected ? Colors.green : Colors.red,
        foregroundColor: Colors.white,
        actions: clientService.isConnected
            ? [
                IconButton(
                  icon: const Icon(Icons.logout),
                  onPressed: _disconnect,
                  tooltip: 'Disconnect',
                ),
              ]
            : null,
      ),
      body: clientService.isConnected
          ? ConnectedView(
              serverIp: ipController.text,
              onPointerDown: _onPointerDown,
              onPointerUp: _onPointerUp,
              onSendCommand: clientService.send,
              showSafeSnackBar: _showSafeSnackBar,
              startContinuousScroll: _startContinuousScroll,
              stopContinuousScroll: _stopContinuousScroll,
            )
          : ConnectionView(
              ipController: ipController,
              statusMessage: statusMessage,
              connecting: connecting,
              isConnected: clientService.isConnected,
              onConnect: _connectToServer,
            ),
    );
  }
}
