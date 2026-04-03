import 'package:flutter/material.dart';

/// A card widget that displays scrollable log messages with a clear button.
class LogsCard extends StatelessWidget {
  /// The list of timestamped log entries.
  final List<String> logs;

  /// Called when the user taps the clear logs button.
  final VoidCallback onClear;

  const LogsCard({super.key, required this.logs, required this.onClear});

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
