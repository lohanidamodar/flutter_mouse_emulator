import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart';

class MinimizeToTrayMenuItem extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const MinimizeToTrayMenuItem({
    Key? key,
    required this.value,
    required this.onChanged,
  }) : super(key: key);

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
