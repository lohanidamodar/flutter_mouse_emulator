# Flutter Mouse Emulator

A Flutter package for building wireless mouse control applications. Use your mobile device as a touchpad to control your desktop mouse cursor over a local network.

## Features

- **Client service** - TCP socket client with auto-reconnect and retry logic
- **Server service** - TCP socket server with client management and logging
- **Mouse controller** - Native Windows mouse control via FFI (`user32.dll`)
- **Pre-built widgets** - Touchpad, connection form, control buttons, server dashboard
- **Gesture detection** - Pan (move), tap (click), two-finger tap (right-click), two-finger scroll

## Getting started

Add the package to your `pubspec.yaml`:

```yaml
dependencies:
  flutter_mouse_emulator: ^0.1.0
```

## Usage

### Client (mobile app)

```dart
import 'package:flutter_mouse_emulator/flutter_mouse_emulator.dart';

// Create and connect
final client = MouseClientService();
final result = await client.connect('192.168.1.100', 4040);

// Send commands
client.send('move:10,5');    // Move cursor
client.send('click:left');   // Left click
client.send('click:right');  // Right click
client.send('scroll:up');    // Scroll up
client.send('scroll:down');  // Scroll down

// Use pre-built connection widget
ConnectionView(
  ipController: TextEditingController(text: '192.168.1.100'),
  statusMessage: 'Not connected',
  connecting: false,
  isConnected: false,
  onConnect: () => client.connect('192.168.1.100', 4040),
);
```

### Server (desktop app)

```dart
import 'package:flutter_mouse_emulator/flutter_mouse_emulator.dart';

final server = MouseServerService(port: 4040);

// Handle incoming commands
server.onCommand = (command) {
  // On Windows, use the built-in handler:
  handleMouseCommand(command);
};

await server.startServer();

// Use pre-built status widget
StatusCard(
  status: server.status,
  localIps: server.localIps,
  port: server.port,
  clientCount: server.clients.length,
);
```

## Protocol

Commands are sent as UTF-8 text over TCP sockets:

| Command | Format | Description |
|---------|--------|-------------|
| Move | `move:dx,dy` | Move cursor by delta pixels |
| Left click | `click:left` | Left mouse button click |
| Right click | `click:right` | Right mouse button click |
| Scroll up | `scroll:up` | Scroll wheel up |
| Scroll down | `scroll:down` | Scroll wheel down |

## Platform support

| Component | Android | iOS | Windows | macOS | Linux |
|-----------|---------|-----|---------|-------|-------|
| Client (send commands) | Yes | Yes | Yes | Yes | Yes |
| Server (receive commands) | Yes | Yes | Yes | Yes | Yes |
| Mouse control (execute) | No | No | Yes | No | No |

Mouse control via `MouseController` currently supports Windows only. The server service works on all platforms - you can provide your own command handler for macOS/Linux.

## License

BSD 3-Clause License. See [LICENSE](LICENSE) for details.
