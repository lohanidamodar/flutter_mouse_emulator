import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_mouse_emulator/flutter_mouse_emulator.dart';

/// Example: A minimal mouse client app that connects to a server and provides
/// a touchpad interface for remote mouse control.
void main() {
  runApp(const ExampleApp());
}

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mouse Emulator Example',
      theme: ThemeData(useMaterial3: true),
      home: const MouseClientScreen(),
    );
  }
}

class MouseClientScreen extends StatefulWidget {
  const MouseClientScreen({super.key});

  @override
  State<MouseClientScreen> createState() => _MouseClientScreenState();
}

class _MouseClientScreenState extends State<MouseClientScreen> {
  final _client = MouseClientService();
  final _ipController = TextEditingController(text: '192.168.1.100');
  String _status = 'Not connected';
  bool _connecting = false;
  Timer? _scrollTimer;

  @override
  void dispose() {
    _scrollTimer?.cancel();
    _client.dispose();
    _ipController.dispose();
    super.dispose();
  }

  Future<void> _connect() async {
    setState(() {
      _connecting = true;
      _status = 'Connecting...';
    });
    final result = await _client.connect(_ipController.text, 4040);
    setState(() {
      _connecting = false;
      _status = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mouse Emulator'),
        backgroundColor: _client.isConnected ? Colors.green : null,
        foregroundColor: _client.isConnected ? Colors.white : null,
      ),
      body: _client.isConnected
          ? ConnectedView(
              serverIp: _ipController.text,
              onPointerDown: (_) {},
              onPointerUp: (_) {},
              onSendCommand: _client.send,
              startContinuousScroll: (direction) {
                _scrollTimer?.cancel();
                _scrollTimer = Timer.periodic(
                  const Duration(milliseconds: 100),
                  (_) => _client.send('scroll:$direction'),
                );
              },
              stopContinuousScroll: () {
                _scrollTimer?.cancel();
                _scrollTimer = null;
              },
            )
          : ConnectionView(
              ipController: _ipController,
              statusMessage: _status,
              connecting: _connecting,
              isConnected: _client.isConnected,
              onConnect: _connect,
            ),
    );
  }
}
