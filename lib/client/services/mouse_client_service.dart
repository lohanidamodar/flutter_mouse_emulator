import 'dart:io';
import 'dart:convert';
import 'dart:async';
import 'package:flutter/foundation.dart';

/// A service class that manages client connections to the mouse server
class MouseClientService extends ChangeNotifier {
  Socket? _socket;
  bool _isConnected = false;
  String? _lastServerIp;
  int? _lastServerPort;

  // Callbacks
  Function(String)? onConnectionError;
  Function()? onAutoReconnect;
  Function(String)? onRetryAttempt;

  /// Check if the client is connected
  bool get isConnected => _isConnected;

  /// Check if the socket is healthy
  bool _isSocketHealthy() {
    if (_socket == null || !_isConnected) return false;
    try {
      // Try to access socket properties to check if it's still valid
      _socket!.remoteAddress;
      return true;
    } catch (e) {
      debugPrint('Socket health check failed: $e');
      _isConnected = false;
      notifyListeners();
      return false;
    }
  }

  /// Connect to a server with the given IP and port
  Future<String> connect(String ip, int port) async {
    try {
      _socket?.close();
      _socket = await Socket.connect(ip, port);
      _isConnected = true;
      _lastServerIp = ip;
      _lastServerPort = port;

      // Listen for socket errors to detect connection loss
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

  /// Send a message to the server
  Future<void> send(String message) async {
    try {
      // Check socket health first
      if (!_isSocketHealthy()) {
        debugPrint('Socket unhealthy, attempting retry...');
        await _retryCommandAfterReconnect(message);
        return;
      }

      if (_isConnected && _socket != null) {
        _socket!.add(utf8.encode(message));
        await _socket!.flush(); // Force sending and detect connection issues
      } else {
        // Try to reconnect and resend if not connected
        debugPrint('Socket not connected, attempting retry...');
        await _retryCommandAfterReconnect(message);
      }
    } on SocketException catch (e) {
      _isConnected = false;
      debugPrint('Send failed with SocketException: ${e.message}');
      notifyListeners();
      // Try to reconnect and resend the command
      await _retryCommandAfterReconnect(message);
    } catch (e) {
      _isConnected = false;
      debugPrint('Send failed with error: $e');
      notifyListeners();
      // Try to reconnect and resend the command
      await _retryCommandAfterReconnect(message);
    }
  }

  /// Attempt to reconnect and resend a command after a connection failure
  Future<void> _retryCommandAfterReconnect(String command) async {
    if (_lastServerIp == null || _lastServerPort == null) {
      onConnectionError?.call('Cannot retry: No previous connection info');
      return;
    }

    debugPrint('Attempting to reconnect and retry command: $command');
    onRetryAttempt?.call('Retrying command...');

    try {
      // Attempt reconnection with timeout
      final result = await connect(
        _lastServerIp!,
        _lastServerPort!,
      ).timeout(Duration(seconds: 5));

      if (_isConnected) {
        debugPrint('Reconnection successful, retrying command');
        // Wait a moment for connection to stabilize
        await Future.delayed(Duration(milliseconds: 200));

        // Retry the command
        if (_socket != null && _isSocketHealthy()) {
          _socket!.add(utf8.encode(command));
          await _socket!.flush();
          debugPrint('Command retried successfully: $command');
          onRetryAttempt?.call('Command sent successfully after retry');
        } else {
          onConnectionError?.call('Socket unhealthy after reconnection');
        }
      } else {
        onConnectionError?.call('Reconnection failed: $result');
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

  /// Disconnect from the server
  void disconnect() {
    try {
      _socket?.close();
    } catch (e) {
      debugPrint('Disconnect error: $e');
    } finally {
      _isConnected = false;
      _socket = null;
      // Don't clear connection info so we can retry later if needed
      // _lastServerIp = null;
      // _lastServerPort = null;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    disconnect();
    super.dispose();
  }
}
