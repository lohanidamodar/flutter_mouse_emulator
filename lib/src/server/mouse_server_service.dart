import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

/// A service that manages a TCP socket server for receiving mouse commands.
///
/// Listens for client connections, decodes incoming messages, and dispatches
/// them via the [onCommand] callback. Extends [ChangeNotifier] for reactive
/// state updates.
///
/// ```dart
/// final server = MouseServerService(port: 4040);
/// server.onCommand = (command) => handleMouseCommand(command);
/// await server.startServer();
/// ```
class MouseServerService extends ChangeNotifier {
  ServerSocket? _serverSocket;
  final List<Socket> _clients = [];
  final List<String> _logs = [];
  String _status = 'Stopped';
  final int _port;
  List<String> _localIps = [];

  /// Called when a command is received from a connected client.
  ///
  /// The command string follows the protocol format:
  /// - `move:dx,dy` - Move cursor by delta
  /// - `click:left` / `click:right` - Mouse click
  /// - `scroll:up` / `scroll:down` - Scroll wheel
  void Function(String command)? onCommand;

  /// The current server status: `'Running'`, `'Stopped'`, or `'Error'`.
  String get status => _status;

  /// The port the server is configured to listen on.
  int get port => _port;

  /// An unmodifiable list of currently connected client sockets.
  List<Socket> get clients => List.unmodifiable(_clients);

  /// An unmodifiable list of timestamped log entries.
  List<String> get logs => List.unmodifiable(_logs);

  /// An unmodifiable list of discovered local IP addresses.
  List<String> get localIps => List.unmodifiable(_localIps);

  /// Whether the server is currently running.
  bool get isRunning => _status == 'Running';

  /// Creates a [MouseServerService] listening on the given [port].
  MouseServerService({int port = 4040}) : _port = port;

  /// Starts the server and begins listening for client connections.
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

  /// Stops the server and disconnects all clients.
  void stopServer() {
    _cleanupServer();
    _status = 'Stopped';
    _addLog('Server stopped');
    notifyListeners();
  }

  void _cleanupServer() {
    _serverSocket?.close();
    for (var client in _clients.toList()) {
      disconnectClient(client);
    }
    _serverSocket = null;
  }

  Future<void> _discoverLocalIps() async {
    try {
      final interfaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
      );
      final ips = <String>[];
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

  void _handleClientData(Socket client, List<int> data) {
    final message = utf8.decode(data);
    _addLog('Received: $message');
    onCommand?.call(message);
    notifyListeners();
  }

  void _handleClientError(Socket client, dynamic error) {
    _addLog('Client error: $error');
    notifyListeners();
  }

  void _handleClientDisconnect(Socket client) {
    if (_clients.contains(client)) {
      _clients.remove(client);
      _addLog(
        'Client disconnected: ${client.remoteAddress.address}:${client.remotePort}',
      );
      notifyListeners();
    }
  }

  /// Manually disconnects a specific [client].
  void disconnectClient(Socket client) {
    try {
      client.close();
      _handleClientDisconnect(client);
    } catch (e) {
      _addLog('Error disconnecting client: $e');
    }
  }

  void _addLog(String message) {
    final timestamp = DateTime.now().toIso8601String().substring(11, 19);
    _logs.add('$timestamp $message');
    notifyListeners();
  }

  /// Adds a log entry visible in [logs].
  void addLog(String message) {
    _addLog(message);
  }

  /// Clears all log entries.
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
