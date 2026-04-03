import 'package:flutter/material.dart';

/// A card widget that displays the mouse server's status information.
///
/// Shows the running status, discovered local IP addresses, listening port,
/// and the number of connected clients.
class StatusCard extends StatelessWidget {
  /// The server status string (e.g. `'Running'`, `'Stopped'`, `'Error'`).
  final String status;

  /// List of local IP addresses the server is reachable on.
  final List<String> localIps;

  /// The port the server is listening on.
  final int port;

  /// The number of currently connected clients.
  final int clientCount;

  const StatusCard({
    super.key,
    required this.status,
    required this.localIps,
    required this.port,
    required this.clientCount,
  });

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
            if (localIps.isEmpty)
              const Text(
                'Detecting...',
                style: TextStyle(fontSize: 16, fontStyle: FontStyle.italic),
              )
            else
              ...localIps.map(
                (ip) => Text(ip, style: const TextStyle(fontSize: 16)),
              ),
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
}
