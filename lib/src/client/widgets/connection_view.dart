import 'package:flutter/material.dart';

/// A widget that displays a connection form for entering the server IP address.
///
/// Shows the current connection status and a connect button with loading state.
class ConnectionView extends StatelessWidget {
  /// Controller for the IP address text field.
  final TextEditingController ipController;

  /// A message describing the current connection status.
  final String statusMessage;

  /// Whether a connection attempt is in progress.
  final bool connecting;

  /// Whether the client is currently connected.
  final bool isConnected;

  /// Called when the user taps the connect button.
  final VoidCallback onConnect;

  const ConnectionView({
    super.key,
    required this.ipController,
    required this.statusMessage,
    required this.connecting,
    required this.isConnected,
    required this.onConnect,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.computer, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 30),
          Text(
            'Connect to Mouse Server',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 30),
          TextField(
            controller: ipController,
            decoration: InputDecoration(
              labelText: 'Server IP Address',
              hintText: '192.168.1.x',
              prefixIcon: const Icon(Icons.wifi),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: Colors.grey[50],
            ),
            enabled: !connecting,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
          const SizedBox(height: 20),
          Text(
            statusMessage,
            style: TextStyle(
              color: isConnected ? Colors.green : Colors.red,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 30),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: connecting ? null : onConnect,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: connecting
                  ? const Row(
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
                  : const Row(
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
}
