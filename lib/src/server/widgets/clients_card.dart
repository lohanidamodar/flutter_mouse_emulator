import 'dart:io';

import 'package:flutter/material.dart';

/// A card widget that displays a list of connected clients with disconnect
/// buttons.
class ClientsCard extends StatelessWidget {
  /// The list of connected client sockets.
  final List<Socket> clients;

  /// Called when the user requests to disconnect a specific client.
  final Function(Socket) onDisconnect;

  const ClientsCard({
    super.key,
    required this.clients,
    required this.onDisconnect,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Container(
        height: 100,
        padding: const EdgeInsets.all(8),
        child: clients.isEmpty
            ? const Center(child: Text('No clients connected'))
            : ListView.builder(
                itemCount: clients.length,
                itemBuilder: (context, index) =>
                    _buildClientListItem(clients[index]),
              ),
      ),
    );
  }

  Widget _buildClientListItem(Socket client) {
    return ListTile(
      dense: true,
      leading: const Icon(Icons.devices),
      title: Text('${client.remoteAddress.address}:${client.remotePort}'),
      trailing: IconButton(
        icon: const Icon(Icons.close),
        onPressed: () => onDisconnect(client),
        tooltip: 'Disconnect client',
      ),
    );
  }
}
