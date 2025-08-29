import 'dart:ffi';
import 'dart:io';
import 'dart:convert';
import 'package:ffi/ffi.dart';

// FFI bindings for user32.dll (Windows)
final DynamicLibrary user32 = Platform.isWindows
    ? DynamicLibrary.open('user32.dll')
    : throw UnsupportedError('Only Windows is supported');

// SetCursorPos(x, y)
typedef SetCursorPosNative = Int32 Function(Int32 x, Int32 y);
typedef SetCursorPosDart = int Function(int x, int y);
final SetCursorPosDart setCursorPos = user32
    .lookupFunction<SetCursorPosNative, SetCursorPosDart>('SetCursorPos');

// GetCursorPos(LPPOINT)
final class POINT extends Struct {
  @Int32()
  external int x;
  @Int32()
  external int y;
}

typedef GetCursorPosNative = Int32 Function(Pointer<POINT> lpPoint);
typedef GetCursorPosDart = int Function(Pointer<POINT> lpPoint);
final GetCursorPosDart getCursorPos = user32
    .lookupFunction<GetCursorPosNative, GetCursorPosDart>('GetCursorPos');

// mouse_event(dwFlags, dx, dy, dwData, dwExtraInfo)
typedef MouseEventNative =
    Void Function(
      Uint32 dwFlags,
      Uint32 dx,
      Uint32 dy,
      Uint32 dwData,
      UintPtr dwExtraInfo,
    );
typedef MouseEventDart =
    void Function(int dwFlags, int dx, int dy, int dwData, int dwExtraInfo);
final MouseEventDart mouseEvent = user32
    .lookupFunction<MouseEventNative, MouseEventDart>('mouse_event');

// Mouse event flags
const int MOUSEEVENTF_MOVE = 0x0001;
const int MOUSEEVENTF_LEFTDOWN = 0x0002;
const int MOUSEEVENTF_LEFTUP = 0x0004;
const int MOUSEEVENTF_RIGHTDOWN = 0x0008;
const int MOUSEEVENTF_RIGHTUP = 0x0010;
const int MOUSEEVENTF_WHEEL = 0x0800;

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

      final pointer = calloc<POINT>();
      getCursorPos(pointer);
      final currentX = pointer.ref.x;
      final currentY = pointer.ref.y;
      final newX = currentX + scaledDx;
      final newY = currentY + scaledDy;

      print(
        'Current position: $currentX, $currentY -> New position: $newX, $newY',
      );

      final result = setCursorPos(newX, newY);
      print('SetCursorPos result: $result');

      calloc.free(pointer);
    }
  }
}

void handleMouseCommand(String message) {
  print('Raw message: $message');

  // Split by 'move:' and process each part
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
    mouseEvent(MOUSEEVENTF_LEFTDOWN, 0, 0, 0, 0);
    mouseEvent(MOUSEEVENTF_LEFTUP, 0, 0, 0, 0);
  } else if (message == 'click:right') {
    mouseEvent(MOUSEEVENTF_RIGHTDOWN, 0, 0, 0, 0);
    mouseEvent(MOUSEEVENTF_RIGHTUP, 0, 0, 0, 0);
  } else if (message == 'scroll:up') {
    mouseEvent(MOUSEEVENTF_WHEEL, 0, 0, 120, 0);
  } else if (message == 'scroll:down') {
    mouseEvent(MOUSEEVENTF_WHEEL, 0, 0, -120, 0);
  }
}

void main() async {
  final server = await ServerSocket.bind(InternetAddress.anyIPv4, 4040);
  print('Mouse server running on port 4040');

  await for (final client in server) {
    client.listen((data) {
      final message = utf8.decode(data);
      print('Received: $message');
      handleMouseCommand(message);
    });
  }
}
