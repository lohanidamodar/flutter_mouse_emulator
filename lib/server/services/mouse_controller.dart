// ignore_for_file: avoid_print

import 'dart:ffi';
import 'dart:io';
import 'package:ffi/ffi.dart';

/// A class that handles mouse functionality via FFI
class MouseController {
  // FFI bindings for user32.dll (Windows)
  static final DynamicLibrary _user32 = Platform.isWindows
      ? DynamicLibrary.open('user32.dll')
      : throw UnsupportedError('Only Windows is supported');

  // SetCursorPos(x, y)
  static final _setCursorPos = _user32
      .lookupFunction<
        Int32 Function(Int32 x, Int32 y),
        int Function(int x, int y)
      >('SetCursorPos');

  // GetCursorPos(LPPOINT)
  static final _getCursorPos = _user32
      .lookupFunction<
        Int32 Function(Pointer<POINT> lpPoint),
        int Function(Pointer<POINT> lpPoint)
      >('GetCursorPos');

  // mouse_event(dwFlags, dx, dy, dwData, dwExtraInfo)
  static final _mouseEvent = _user32
      .lookupFunction<
        Void Function(
          Uint32 dwFlags,
          Uint32 dx,
          Uint32 dy,
          Uint32 dwData,
          UintPtr dwExtraInfo,
        ),
        void Function(int dwFlags, int dx, int dy, int dwData, int dwExtraInfo)
      >('mouse_event');

  // Mouse event flags
  static const int mouseEventMove = 0x0001;
  static const int mouseEventLeftDown = 0x0002;
  static const int mouseEventLeftUp = 0x0004;
  static const int mouseEventRightDown = 0x0008;
  static const int mouseEventRightUp = 0x0010;
  static const int mouseEventMiddleDown = 0x0020;
  static const int mouseEventMiddleUp = 0x0040;
  static const int mouseEventWheel = 0x0800;
  static const int mouseEventAbsolute = 0x8000;

  /// Move the mouse cursor to the specified coordinates
  static bool moveMouse(int x, int y) {
    return _setCursorPos(x, y) != 0;
  }

  /// Get the current mouse cursor position
  static Point getMousePosition() {
    final point = calloc<POINT>();
    try {
      _getCursorPos(point);
      return Point(point.ref.x, point.ref.y);
    } finally {
      calloc.free(point);
    }
  }

  /// Perform a left mouse button click
  static void leftClick() {
    _mouseEvent(mouseEventLeftDown, 0, 0, 0, 0);
    _mouseEvent(mouseEventLeftUp, 0, 0, 0, 0);
  }

  /// Perform a right mouse button click
  static void rightClick() {
    _mouseEvent(mouseEventRightDown, 0, 0, 0, 0);
    _mouseEvent(mouseEventRightUp, 0, 0, 0, 0);
  }

  /// Perform a middle mouse button click
  static void middleClick() {
    _mouseEvent(mouseEventMiddleDown, 0, 0, 0, 0);
    _mouseEvent(mouseEventMiddleUp, 0, 0, 0, 0);
  }

  /// Scroll the mouse wheel
  static void scrollWheel(int amount) {
    _mouseEvent(mouseEventWheel, 0, 0, amount, 0);
  }
}

/// A struct representing a point (x, y coordinates)
final class POINT extends Struct {
  @Int32()
  external int x;
  @Int32()
  external int y;
}

/// A simple point class to represent coordinates
class Point {
  final int x;
  final int y;

  Point(this.x, this.y);
}

void _handleSingleMoveCommand(String command) {
  if (command.startsWith('move:')) {
    final parts = command.substring(5).split(',');
    if (parts.length == 2) {
      final dx = double.tryParse(parts[0]) ?? 0;
      final dy = double.tryParse(parts[1]) ?? 0;

      // Scale up small movements and ensure minimum movement
      final scaledDx = (dx * 2).round();
      final scaledDy = (dy * 2).round();

      print('Moving cursor by: $scaledDx, $scaledDy (original: $dx, $dy)');

      final pos = MouseController.getMousePosition();
      final currentX = pos.x;
      final currentY = pos.y;
      final newX = currentX + scaledDx;
      final newY = currentY + scaledDy;

      print(
        'Current position: $currentX, $currentY -> New position: $newX, $newY',
      );

      final result = MouseController.moveMouse(newX, newY);
      print('SetCursorPos result: $result');
    }
  }
}

/// Parse and handle mouse commands from string messages
void handleMouseCommand(String message) {
  if (message.contains('move:')) {
    final parts = message.split('move:');
    for (final part in parts) {
      if (part.trim().isNotEmpty && part.contains(',')) {
        _handleSingleMoveCommand('move:$part');
      }
    }
    return;
  }

  // Handle other commands
  if (message == 'click:left') {
    MouseController.leftClick();
  } else if (message == 'click:right') {
    MouseController.rightClick();
  } else if (message == 'scroll:up') {
    MouseController.scrollWheel(120);
  } else if (message == 'scroll:down') {
    MouseController.scrollWheel(-120);
  }
}
