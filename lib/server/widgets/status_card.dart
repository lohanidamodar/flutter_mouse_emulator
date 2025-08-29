import 'dart:io';
import 'package:flutter/material.dart';

/// A card widget that displays server status information
class StatusCard extends StatelessWidget {
  final String status;
  final List<String> localIps;
  final int port;
  final int clientCount;

  const StatusCard({
    Key? key,
    required this.status,
    required this.localIps,
    required this.port,
    required this.clientCount,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  status == 'Running' ? Icons.check_circle : Icons.error,
                  color: status == 'Running' ? Colors.green : Colors.red,
                ),
                const SizedBox(width: 8),
                Text(
                  'Status: $status',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Server IPs:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            ..._buildIpAddressList(),
            Text('Port: $port', style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 8),
            Text(
              'Connected clients: $clientCount',
              style: const TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildIpAddressList() {
    if (localIps.isEmpty) {
      return [
        const Text(
          'Detecting...',
          style: TextStyle(fontSize: 16, fontStyle: FontStyle.italic),
        ),
      ];
    }
    return localIps
        .map((ip) => Text(ip, style: const TextStyle(fontSize: 16)))
        .toList();
  }
}
