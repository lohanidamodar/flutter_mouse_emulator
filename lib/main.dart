import 'package:flutter/material.dart';
import 'dart:io';
import 'dart:convert';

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
  runApp(MouseApp());
}

class MouseApp extends StatefulWidget {
  @override
  State<MouseApp> createState() => _MouseAppState();
}

class _MouseAppState extends State<MouseApp> {
  final MouseClient client = MouseClient();
  final ipController = TextEditingController(text: '192.168.68.59');
  bool connecting = false;
  String statusMessage = 'Not connected';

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
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: Duration(seconds: 3),
      ),
    );
    setState(() {
      statusMessage = message;
    });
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

    if (client.isConnected) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Connected successfully!'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _disconnect() {
    client.disconnect();
    setState(() {
      statusMessage = 'Disconnected';
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: Scaffold(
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
        body: client.isConnected
            ? _buildConnectedView()
            : _buildConnectionView(),
      ),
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
            child: GestureDetector(
              onPanUpdate: (details) {
                client.send('move:${details.delta.dx},${details.delta.dy}');
              },
              child: Container(
                width: double.infinity,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.touch_app, size: 50, color: Colors.grey[600]),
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
                      'Move your finger here to control the cursor',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: Colors.grey[600]),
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
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: _buildControlButton(
                      'Scroll Down',
                      Icons.keyboard_arrow_down,
                      Colors.red,
                      () => client.send('scroll:down'),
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
    VoidCallback onPressed,
  ) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
    );
  }
}
