import 'dart:io';
import 'package:flutter/material.dart';

/// A card widget that displays connected clients
class ClientsCard extends StatelessWidget {
  final List<Socket> clients;
  final Function(Socket) onDisconnect;

  const ClientsCard({
    Key? key,
    required this.clients,
    required this.onDisconnect,
  }) : super(key: key);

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
