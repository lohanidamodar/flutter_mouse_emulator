# Flutter Mouse Emulator

<div align="center">

![Flutter Mouse Emulator](screenshots/header.png)

A cross-platform wireless mouse application that turns your mobile device into a remote touchpad for your computer.

[![Flutter Version](https://img.shields.io/badge/Flutter-%3E%3D3.9.0-blue.svg)](https://flutter.dev/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS%20%7C%20Windows%20%7C%20macOS%20%7C%20Linux-green.svg)](https://flutter.dev/)
[![Build Status](https://img.shields.io/github/actions/workflow/status/yourusername/flutter_mouse_emulator/flutter-ci.yml?branch=main)](https://github.com/yourusername/flutter_mouse_emulator/actions)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](CONTRIBUTING.md)

</div>

## Overview

Flutter Mouse Emulator enables you to control your computer's mouse from your mobile device over a wireless network connection. With a desktop server application running in the system tray and an intuitive mobile client, you can move your cursor, perform clicks, and scroll with ease.

> Note: Replace placeholder images with actual screenshots of your application

## Features

### Server
- 🖥️ **Cross-platform Desktop Server**: Supports Windows, macOS, and Linux
- 🔄 **System Tray Support**: Run the server minimized in the system tray
- 📊 **Connection Status Monitoring**: Track client connections and server status
- 📝 **Activity Logging**: Real-time event tracking and troubleshooting
- 🔌 **Automatic IP Address Detection**: Discovers available network interfaces

### Client
- 📱 **Mobile Client**: Flutter-based mobile app with intuitive controls
- 🔄 **Automatic Reconnection**: Client automatically reconnects when connection is lost
- 🎯 **Touchpad Mode**: Full-area touchpad for precise mouse control
- 👆 **Multi-gesture Support**: Various gestures for different mouse actions

### General
- 🚀 **Unified Launcher**: Choose between client or server mode from a single app
- 🧩 **Modular Architecture**: Clean separation of concerns for better maintainability
- 🔄 **Real-time Communication**: Minimal latency for smooth operation
- 💻 **Cross-device Support**: Control computers from mobile devices

## Architecture

The project follows a modular architecture with clear separation of concerns:

### Core Components

- **Common**: Shared utilities and services
  - `mouse_controller.dart`: FFI bindings for mouse control via Windows API

### Server Application

- **Server Services**:
  - `mouse_server_service.dart`: Handles network connections and mouse command processing
  
- **Server UI Components**:
  - `status_card.dart`: Displays server status information
  - `clients_card.dart`: Shows connected clients with management options
  - `logs_card.dart`: Real-time log viewer with auto-scrolling

- **Entry Points**:
  - `server_main.dart`: Direct entry point for server-only mode
  - `server_ui_main.dart`: Main server implementation

### Client Application

- **Client Services**:
  - `mouse_client_service.dart`: Manages network connections to server
  
- **Client UI Components**:
  - `connection_view.dart`: Connection screen with server configuration
  - `connected_view.dart`: Touchpad interface for mouse control
  - `control_button.dart`: Control buttons for mouse actions

- **Entry Points**:
  - `client_main.dart`: Direct entry point for client-only mode
  - `client_app.dart`: Main client implementation

## Running the Application

### Unified Launcher
1. Launch the unified app selector:
   ```
   flutter run -d windows
   ```
   (Replace `windows` with `macos` or `linux` for other platforms)
   
2. Choose whether to run the server or client application.

### Server Only
1. Run the server directly on your desktop:
   ```
   flutter run -d windows -t lib/server_main.dart
   ```
   (Replace `windows` with `macos` or `linux` for other platforms)

2. The server will start and display in the system tray.
3. You can view connected clients and logs in the server UI.
4. Closing the window will minimize the app to the system tray.

### Client Only
1. Run the client on your mobile device:
   ```
   flutter run -d android -t lib/client_main.dart
   ```
   (Replace `android` with `ios` for iOS devices)

2. Enter the IP address of your server (port 4040 is used by default)
3. Connect and use the touchpad interface to control your mouse
4. Use the provided buttons for mouse actions or use gestures:
   - Tap: Left click
   - Two-finger tap: Right click
   - Drag: Move cursor
   - Two-finger drag: Scroll

## Getting Started

### Prerequisites
- Flutter SDK >= 3.9.0
- Mobile device or emulator for client
- Desktop environment for the server (Windows, macOS, or Linux)
- Basic understanding of Flutter development

### Installation

1. Clone the repository:
   ```
   git clone https://github.com/yourusername/flutter_mouse_emulator.git
   cd flutter_mouse_emulator
   ```

2. Install dependencies:
   ```
   flutter pub get
   ```

3. Run the application:
   ```
   flutter run
   ```

## Dependencies
- `provider`: State management
- `tray_manager`: System tray integration
- `window_manager`: Desktop window management
- `ffi`: Foreign Function Interface for native code
- `desktop_window`: Window size control
- `mouse`: Mouse control utilities

## Screenshots

| Launcher | Server UI | System Tray |
|:--------:|:--------:|:----------:|
| ![Launcher](screenshots/launcher.png) | ![Server](screenshots/server.png) | ![Tray](screenshots/tray.png) |

| Client Connection | Client Touchpad |
|:----------------:|:---------------:|
| ![Client Connection](screenshots/client_connection.png) | ![Client Touchpad](screenshots/client_touchpad.png) |

> Note: Replace placeholder images with actual screenshots of your application

## Project Structure

```
lib/
├── main.dart              # Main launcher application
├── client_main.dart       # Client entry point
├── server_main.dart       # Server entry point
├── common/                # Shared functionality
│   └── mouse_controller.dart
├── client/                # Client application
│   ├── client_app.dart
│   ├── services/
│   │   └── mouse_client_service.dart
│   └── widgets/
│       ├── connection_view.dart
│       ├── connected_view.dart
│       └── control_button.dart
├── server/                # Server application
│   ├── server_ui_main.dart
│   ├── services/
│   │   └── mouse_server_service.dart
│   └── widgets/
│       ├── clients_card.dart
│       ├── logs_card.dart
│       └── status_card.dart
└── widgets/               # Shared widgets
    └── minimize_to_tray_menu_item.dart
```

## Development

### Adding New Features

1. **Mouse Commands**
   - Extend the `MouseController` class in `common/mouse_controller.dart` to add new mouse functionality
   - Add the new command handlers in the client UI

2. **UI Customization**
   - Client and server UI components are separated into widgets for easy customization
   - Use the Provider pattern for state management

### Building for Production

For production builds, use:

```
# Server (Windows)
flutter build windows --release -t lib/server_main.dart

# Client (Android)
flutter build apk --release -t lib/client_main.dart
```

### Continuous Integration

This project uses GitHub Actions for continuous integration. The workflow:

1. Runs on each push to main and on pull requests
2. Validates the code with `flutter analyze` and `flutter test`
3. Builds Windows and Android versions on pushes to main
4. Uploads build artifacts for easy access

See `.github/workflows/flutter-ci.yml` for details.

## Contributing

Contributions are welcome! Please see [CONTRIBUTING.md](CONTRIBUTING.md) for detailed guidelines.

If you'd like to contribute to this project:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

For a complete history of changes, please see [CHANGELOG.md](CHANGELOG.md).

### Code Style

This project follows the standard Flutter/Dart code style. To ensure your code meets these standards:

```
flutter analyze
flutter format .
```

## Future Development

Here are some planned features and improvements for future versions:

### Short-term Goals
- **Security Enhancement**: Add encryption for client-server communication
- **UI Themes**: Light and dark mode support
- **Custom Gestures**: Allow users to define custom gestures for specific actions
- **Connection Profiles**: Save multiple server connections

### Long-term Goals
- **Keyboard Emulation**: Allow typing from the client device
- **File Transfer**: Basic file sharing between devices
- **Multi-monitor Support**: Explicit control for systems with multiple displays
- **Bluetooth Support**: Option for Bluetooth connection as an alternative to Wi-Fi
- **Advanced Settings Panel**: Fine-tune performance and behavior

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Troubleshooting

### Common Issues

#### Client Can't Connect to Server
- Ensure both devices are on the same network
- Check if the IP address is correct (verify in the server UI)
- Make sure port 4040 is not blocked by a firewall
- Restart the server application

#### Mouse Movement Issues
- Adjust sensitivity in the client settings (if implemented)
- Make sure the server has the necessary permissions to control the mouse
- On some systems, you may need to run the server as administrator

#### System Tray Not Working
- This is a known issue on some Linux distributions
- Try running with the latest version of Flutter
- Check the terminal output for any error messages

#### Build Errors
- Ensure you have the latest Flutter SDK
- Run `flutter clean` and then `flutter pub get`
- Check that you have all the required dependencies in `pubspec.yaml`

### Reporting Bugs
If you encounter any issues not covered here, please submit an issue on the GitHub repository with:
- Detailed steps to reproduce the problem
- Your operating system and Flutter version
- Error messages or logs
- Screenshots if applicable

## Acknowledgments

- Flutter team for the amazing cross-platform framework
- Contributors who have helped improve this project
- Open source community for various libraries and inspiration
