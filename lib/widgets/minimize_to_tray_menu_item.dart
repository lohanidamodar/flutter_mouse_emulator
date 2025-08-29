import 'package:flutter/material.dart';

class MinimizeToTrayMenuItem extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const MinimizeToTrayMenuItem({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return CheckboxListTile(
      value: value,
      onChanged: (val) {
        if (val != null) {
          onChanged(val);
        }
      },
      title: Text('Minimize to Tray'),
    );
  }
}
