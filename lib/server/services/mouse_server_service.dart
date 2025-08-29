import 'dart:io';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../../common/mouse_controller.dart';

/// A service class that manages server connections
class MouseServerService extends ChangeNotifier {
  ServerSocket? _serverSocket;
  final List<Socket> _clients = [];
  final List<String> _logs = [];
  String _status = 'Stopped';
  final int _port;
  List<String> _localIps = [];

  // Getters
  String get status => _status;
  int get port => _port;
  List<Socket> get clients => List.unmodifiable(_clients);
  List<String> get logs => List.unmodifiable(_logs);
  List<String> get localIps => List.unmodifiable(_localIps);
  bool get isRunning => _status == 'Running';

  /// Constructor that initializes the server
  MouseServerService({int port = 4040}) : _port = port;

  /// Start the server
  Future<void> startServer() async {
    if (_serverSocket != null) {
      _cleanupServer();
    }

    try {
      _serverSocket = await ServerSocket.bind(InternetAddress.anyIPv4, _port);
      _status = 'Running';
      _addLog('Server started on port $_port');
      _discoverLocalIps();

      _serverSocket!.listen(_handleClientConnection);
      notifyListeners();
    } catch (e) {
      _status = 'Error';
      _addLog('Server error: $e');
      notifyListeners();
    }
  }

  /// Stop the server
  void stopServer() {
    _cleanupServer();
    _status = 'Stopped';
    _addLog('Server stopped');
    notifyListeners();
  }

  /// Clean up resources
  void _cleanupServer() {
    _serverSocket?.close();
    for (var client in _clients.toList()) {
      disconnectClient(client);
    }
    _serverSocket = null;
  }

  /// Discover local IP addresses
  Future<void> _discoverLocalIps() async {
    try {
      List<NetworkInterface> interfaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
      );
      List<String> ips = [];
      for (var interface in interfaces) {
        for (var addr in interface.addresses) {
          if (!addr.isLoopback) {
            ips.add(addr.address);
          }
        }
      }
      _localIps = ips;
      notifyListeners();
    } catch (e) {
      _addLog('Error getting local IPs: $e');
    }
  }

  /// Handle new client connections
  void _handleClientConnection(Socket client) {
    _clients.add(client);
    _addLog(
      'Client connected: ${client.remoteAddress.address}:${client.remotePort}',
    );

    client.listen(
      (data) => _handleClientData(client, data),
      onError: (error) => _handleClientError(client, error),
      onDone: () => _handleClientDisconnect(client),
    );

    notifyListeners();
  }

  /// Handle client data
  void _handleClientData(Socket client, List<int> data) {
    final message = utf8.decode(data);
    _addLog('Received: $message');

    // Process mouse commands using the MouseController
    handleMouseCommand(message);

    notifyListeners();
  }

  /// Handle client errors
  void _handleClientError(Socket client, error) {
    _addLog('Client error: $error');
    notifyListeners();
  }

  /// Handle client disconnection
  void _handleClientDisconnect(Socket client) {
    if (_clients.contains(client)) {
      _clients.remove(client);
      _addLog(
        'Client disconnected: ${client.remoteAddress.address}:${client.remotePort}',
      );
      notifyListeners();
    }
  }

  /// Manually disconnect a client
  void disconnectClient(Socket client) {
    try {
      client.close();
      _handleClientDisconnect(client);
    } catch (e) {
      _addLog('Error disconnecting client: $e');
    }
  }

  /// Add a log entry (private implementation)
  void _addLog(String message) {
    final timestamp = DateTime.now().toIso8601String().substring(11, 19);
    _logs.add('$timestamp $message');
    notifyListeners();
  }

  /// Add a log entry (public method)
  void addLog(String message) {
    _addLog(message);
  }

  /// Clear all logs
  void clearLogs() {
    _logs.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    _cleanupServer();
    super.dispose();
  }
}
