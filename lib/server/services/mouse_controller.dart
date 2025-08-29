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
  static const int MOUSEEVENTF_MOVE = 0x0001;
  static const int MOUSEEVENTF_LEFTDOWN = 0x0002;
  static const int MOUSEEVENTF_LEFTUP = 0x0004;
  static const int MOUSEEVENTF_RIGHTDOWN = 0x0008;
  static const int MOUSEEVENTF_RIGHTUP = 0x0010;
  static const int MOUSEEVENTF_MIDDLEDOWN = 0x0020;
  static const int MOUSEEVENTF_MIDDLEUP = 0x0040;
  static const int MOUSEEVENTF_WHEEL = 0x0800;
  static const int MOUSEEVENTF_ABSOLUTE = 0x8000;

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
    _mouseEvent(MOUSEEVENTF_LEFTDOWN, 0, 0, 0, 0);
    _mouseEvent(MOUSEEVENTF_LEFTUP, 0, 0, 0, 0);
  }

  /// Perform a right mouse button click
  static void rightClick() {
    _mouseEvent(MOUSEEVENTF_RIGHTDOWN, 0, 0, 0, 0);
    _mouseEvent(MOUSEEVENTF_RIGHTUP, 0, 0, 0, 0);
  }

  /// Perform a middle mouse button click
  static void middleClick() {
    _mouseEvent(MOUSEEVENTF_MIDDLEDOWN, 0, 0, 0, 0);
    _mouseEvent(MOUSEEVENTF_MIDDLEUP, 0, 0, 0, 0);
  }

  /// Scroll the mouse wheel
  static void scrollWheel(int amount) {
    _mouseEvent(MOUSEEVENTF_WHEEL, 0, 0, amount, 0);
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

/// Parse and handle mouse commands from string messages
void handleMouseCommand(String message) {
  final parts = message.trim().split(':');
  if (parts.isEmpty) return;

  final command = parts[0].toLowerCase();

  try {
    switch (command) {
      case 'move':
        if (parts.length >= 3) {
          final x = int.parse(parts[1]);
          final y = int.parse(parts[2]);
          print('Moving cursor to ($x, $y)');
          MouseController.moveMouse(x, y);
        }
        break;

      case 'left':
        print('Left click');
        MouseController.leftClick();
        break;

      case 'right':
        print('Right click');
        MouseController.rightClick();
        break;

      case 'middle':
        print('Middle click');
        MouseController.middleClick();
        break;

      case 'scroll':
        if (parts.length >= 2) {
          final amount = int.parse(parts[1]);
          print('Scrolling wheel: $amount');
          MouseController.scrollWheel(amount);
        }
        break;

      default:
        print('Unknown command: $command');
    }
  } catch (e) {
    print('Error processing mouse command: $e');
  }
}
