// ignore_for_file: avoid_print

import 'dart:io';
import 'dart:convert';
import './server/services/mouse_controller.dart';

// Simple server to receive mouse commands from mobile app
// Run this on your PC/laptop
void main() async {
  final server = await ServerSocket.bind(InternetAddress.anyIPv4, 4040);
  print('Mouse server running on port 4040');

  await for (final client in server) {
    client.listen((data) {
      final message = utf8.decode(data);
      print('Received: $message');
      handleMouseCommand(message);
    });
  }
}
