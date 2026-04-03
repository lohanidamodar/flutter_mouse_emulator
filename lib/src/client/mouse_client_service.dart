import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

/// A service that manages TCP socket connections to a mouse emulator server.
///
/// Provides connection management, automatic reconnection, and message sending
/// capabilities. Extends [ChangeNotifier] for reactive state updates.
///
/// ```dart
/// final client = MouseClientService();
/// await client.connect('192.168.1.100', 4040);
/// client.send('move:10,5');
/// client.send('click:left');
/// ```
class MouseClientService extends ChangeNotifier {
  Socket? _socket;
  bool _isConnected = false;
  String? _lastServerIp;
  int? _lastServerPort;

  /// Called when a connection error occurs with an error message.
  Function(String)? onConnectionError;

  /// Called when the service initiates an automatic reconnection attempt.
  Function()? onAutoReconnect;

  /// Called during retry attempts with a status message.
  Function(String)? onRetryAttempt;

  /// Whether the client is currently connected to a server.
  bool get isConnected => _isConnected;

  /// The last server IP that was connected to, if any.
  String? get lastServerIp => _lastServerIp;

  /// The last server port that was connected to, if any.
  int? get lastServerPort => _lastServerPort;

  bool _isSocketHealthy() {
    if (_socket == null || !_isConnected) return false;
    try {
      _socket!.remoteAddress;
      return true;
    } catch (e) {
      debugPrint('Socket health check failed: $e');
      _isConnected = false;
      notifyListeners();
      return false;
    }
  }

  /// Connects to a mouse server at the given [ip] and [port].
  ///
  /// Returns a status message indicating success or failure.
  Future<String> connect(String ip, int port) async {
    if (ip.isEmpty) return 'Connection failed: IP address is empty';

    try {
      _socket?.close();
      _socket = await Socket.connect(ip, port);
      _isConnected = true;
      _lastServerIp = ip;
      _lastServerPort = port;

      _socket!.handleError((error) {
        debugPrint('Socket error detected: $error');
        _isConnected = false;
        onConnectionError?.call('Connection lost: $error');
        notifyListeners();
      });

      _socket!.done.catchError((error) {
        debugPrint('Socket connection closed: $error');
        _isConnected = false;
        onConnectionError?.call('Connection closed unexpectedly');
        notifyListeners();
      });

      notifyListeners();
      return 'Connected successfully';
    } on SocketException catch (e) {
      _isConnected = false;
      notifyListeners();
      return 'Connection failed: ${e.message}';
    } catch (e) {
      _isConnected = false;
      notifyListeners();
      return 'Connection failed: $e';
    }
  }

  /// Sends a command [message] to the connected server.
  ///
  /// If the connection is lost, attempts to reconnect and retry the command.
  /// Common messages: `move:dx,dy`, `click:left`, `click:right`,
  /// `scroll:up`, `scroll:down`.
  Future<void> send(String message) async {
    try {
      if (!_isSocketHealthy()) {
        debugPrint('Socket unhealthy, attempting retry...');
        await _retryCommandAfterReconnect(message);
        return;
      }

      if (_isConnected && _socket != null) {
        _socket!.add(utf8.encode(message));
        await _socket!.flush();
      } else {
        debugPrint('Socket not connected, attempting retry...');
        await _retryCommandAfterReconnect(message);
      }
    } on SocketException catch (e) {
      _isConnected = false;
      debugPrint('Send failed with SocketException: ${e.message}');
      notifyListeners();
      await _retryCommandAfterReconnect(message);
    } catch (e) {
      _isConnected = false;
      debugPrint('Send failed with error: $e');
      notifyListeners();
      await _retryCommandAfterReconnect(message);
    }
  }

  Future<void> _retryCommandAfterReconnect(String command) async {
    if (_lastServerIp == null || _lastServerPort == null) {
      onConnectionError?.call('Cannot retry: No previous connection info');
      return;
    }

    debugPrint('Attempting to reconnect and retry command: $command');
    onRetryAttempt?.call('Retrying command...');

    try {
      await connect(
        _lastServerIp!,
        _lastServerPort!,
      ).timeout(const Duration(seconds: 5));

      if (_isConnected) {
        debugPrint('Reconnection successful, retrying command');
        await Future.delayed(const Duration(milliseconds: 200));

        if (_socket != null && _isSocketHealthy()) {
          _socket!.add(utf8.encode(command));
          await _socket!.flush();
          debugPrint('Command retried successfully: $command');
          onRetryAttempt?.call('Command sent successfully after retry');
        } else {
          onConnectionError?.call('Socket unhealthy after reconnection');
        }
      } else {
        onConnectionError?.call('Reconnection failed');
        onAutoReconnect?.call();
      }
    } on TimeoutException catch (e) {
      onConnectionError?.call('Retry timeout: ${e.message}');
      onAutoReconnect?.call();
    } catch (e) {
      onConnectionError?.call('Retry failed: $e');
      onAutoReconnect?.call();
    }
  }

  /// Disconnects from the current server.
  void disconnect() {
    try {
      _socket?.close();
    } catch (e) {
      debugPrint('Disconnect error: $e');
    } finally {
      _isConnected = false;
      _socket = null;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    disconnect();
    super.dispose();
  }
}
