import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';

/// Controls the system mouse cursor via platform-native APIs.
///
/// Currently supports **Windows only** using `user32.dll` FFI bindings.
/// Check [isSupported] before calling any methods on non-Windows platforms.
///
/// ```dart
/// if (MouseController.isSupported) {
///   final pos = MouseController.getMousePosition();
///   MouseController.moveMouse(pos.x + 10, pos.y + 5);
///   MouseController.leftClick();
/// }
/// ```
class MouseController {
  MouseController._();

  /// Whether the current platform is supported (Windows only).
  static bool get isSupported => Platform.isWindows;

  static DynamicLibrary? _user32;

  static DynamicLibrary get _lib {
    if (!isSupported) {
      throw UnsupportedError(
        'MouseController is only supported on Windows. '
        'Check MouseController.isSupported before calling.',
      );
    }
    return _user32 ??= DynamicLibrary.open('user32.dll');
  }

  // Lazy FFI lookups
  static int Function(int x, int y)? _setCursorPos;
  static int Function(Pointer<POINT> lpPoint)? _getCursorPos;
  static void Function(int dwFlags, int dx, int dy, int dwData, int dwExtraInfo)?
      _mouseEvent;

  static int Function(int, int) get _setCursorPosFunc =>
      _setCursorPos ??= _lib.lookupFunction<
          Int32 Function(Int32 x, Int32 y),
          int Function(int x, int y)>('SetCursorPos');

  static int Function(Pointer<POINT>) get _getCursorPosFunc =>
      _getCursorPos ??= _lib.lookupFunction<
          Int32 Function(Pointer<POINT> lpPoint),
          int Function(Pointer<POINT> lpPoint)>('GetCursorPos');

  static void Function(int, int, int, int, int) get _mouseEventFunc =>
      _mouseEvent ??= _lib.lookupFunction<
          Void Function(
            Uint32 dwFlags,
            Uint32 dx,
            Uint32 dy,
            Uint32 dwData,
            UintPtr dwExtraInfo,
          ),
          void Function(
            int dwFlags,
            int dx,
            int dy,
            int dwData,
            int dwExtraInfo,
          )>('mouse_event');

  // Mouse event flags
  static const int _mouseEventLeftDown = 0x0002;
  static const int _mouseEventLeftUp = 0x0004;
  static const int _mouseEventRightDown = 0x0008;
  static const int _mouseEventRightUp = 0x0010;
  static const int _mouseEventMiddleDown = 0x0020;
  static const int _mouseEventMiddleUp = 0x0040;
  static const int _mouseEventWheel = 0x0800;

  /// Moves the mouse cursor to absolute screen coordinates ([x], [y]).
  ///
  /// Returns `true` if the cursor was moved successfully.
  static bool moveMouse(int x, int y) {
    return _setCursorPosFunc(x, y) != 0;
  }

  /// Returns the current mouse cursor position.
  static MousePoint getMousePosition() {
    final point = calloc<POINT>();
    try {
      _getCursorPosFunc(point);
      return MousePoint(point.ref.x, point.ref.y);
    } finally {
      calloc.free(point);
    }
  }

  /// Performs a left mouse button click (press and release).
  static void leftClick() {
    _mouseEventFunc(_mouseEventLeftDown, 0, 0, 0, 0);
    _mouseEventFunc(_mouseEventLeftUp, 0, 0, 0, 0);
  }

  /// Performs a right mouse button click (press and release).
  static void rightClick() {
    _mouseEventFunc(_mouseEventRightDown, 0, 0, 0, 0);
    _mouseEventFunc(_mouseEventRightUp, 0, 0, 0, 0);
  }

  /// Performs a middle mouse button click (press and release).
  static void middleClick() {
    _mouseEventFunc(_mouseEventMiddleDown, 0, 0, 0, 0);
    _mouseEventFunc(_mouseEventMiddleUp, 0, 0, 0, 0);
  }

  /// Scrolls the mouse wheel by [amount].
  ///
  /// Positive values scroll up, negative values scroll down.
  /// A typical scroll increment is 120.
  static void scrollWheel(int amount) {
    _mouseEventFunc(_mouseEventWheel, 0, 0, amount, 0);
  }
}

/// A Windows POINT struct for FFI interop.
final class POINT extends Struct {
  @Int32()
  external int x;
  @Int32()
  external int y;
}

/// Represents a mouse cursor position.
class MousePoint {
  /// The x coordinate.
  final int x;

  /// The y coordinate.
  final int y;

  /// Creates a [MousePoint] with the given [x] and [y] coordinates.
  const MousePoint(this.x, this.y);

  @override
  String toString() => 'MousePoint($x, $y)';
}

/// Parses and executes a mouse command string.
///
/// Supported commands:
/// - `move:dx,dy` - Move cursor by delta values
/// - `click:left` - Left mouse click
/// - `click:right` - Right mouse click
/// - `scroll:up` - Scroll wheel up
/// - `scroll:down` - Scroll wheel down
///
/// Requires [MouseController.isSupported] to be `true`.
void handleMouseCommand(String message) {
  if (!MouseController.isSupported) return;

  if (message.contains('move:')) {
    final parts = message.split('move:');
    for (final part in parts) {
      if (part.trim().isNotEmpty && part.contains(',')) {
        _handleSingleMoveCommand('move:$part');
      }
    }
    return;
  }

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

void _handleSingleMoveCommand(String command) {
  if (!command.startsWith('move:')) return;

  final parts = command.substring(5).split(',');
  if (parts.length != 2) return;

  final dx = double.tryParse(parts[0]);
  final dy = double.tryParse(parts[1]);
  if (dx == null || dy == null) return;

  final scaledDx = (dx * 2).round();
  final scaledDy = (dy * 2).round();

  final pos = MouseController.getMousePosition();
  MouseController.moveMouse(pos.x + scaledDx, pos.y + scaledDy);
}
