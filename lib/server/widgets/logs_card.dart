import 'package:flutter/material.dart';

/// A card widget that displays log messages
class LogsCard extends StatelessWidget {
  final List<String> logs;
  final VoidCallback onClear;

  const LogsCard({Key? key, required this.logs, required this.onClear})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        elevation: 2,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: onClear,
                    tooltip: 'Clear logs',
                  ),
                ],
              ),
            ),
            Expanded(
              child: logs.isEmpty
                  ? const Center(
                      child: Text(
                        'No logs yet',
                        style: TextStyle(fontStyle: FontStyle.italic),
                      ),
                    )
                  : ListView.builder(
                      itemCount: logs.length,
                      reverse: true,
                      itemBuilder: (context, index) {
                        final log = logs[logs.length - index - 1];
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16.0,
                            vertical: 4.0,
                          ),
                          child: Text(
                            log,
                            style: const TextStyle(fontFamily: 'monospace'),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
