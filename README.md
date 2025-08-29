# Flutter Mouse Emulator

A wireless mouse application with both mobile client and desktop server components. This project allows you to control your computer's mouse from your mobile device.

## Demo

https://github.com/user-attachments/assets/7376772c-2267-41b3-9ff7-84fd44af76bd


## Features

- **Cross-platform Desktop Server**: Supports Windows, macOS, and Linux
- **Mobile Client**: Flutter-based mobile app
- **System Tray Support**: Run the server minimized in the system tray
- **Connection Status Monitoring**: Track client connections and server status
- **Automatic Reconnection**: Client automatically reconnects when connection is lost
- **Mouse Control**: Move cursor, click, scroll, and more
- **Touchpad Mode**: Full-area touchpad for precise mouse control

## Architecture

The project consists of two main components:

1. **Server Application** (`server_ui_main.dart`): 
   - Desktop application with UI for managing connections
   - Tray icon support for background operation
   - Real-time connection status monitoring
   - Socket server for receiving commands

2. **Mobile Client** (`client_main.dart`): 
   - Mobile application for controlling the mouse
   - Touchpad interface for mouse movement
   - Tap detection for clicking
   - Automatic reconnection on connection loss

## Running the Application

### Server
1. Run the server on your desktop:
   ```
   flutter run -d windows lib/server_ui_main.dart
   ```
   (Replace `windows` with `macos` or `linux` for other platforms)

2. The server will start and display in the system tray.

### Client
1. Run the client on your mobile device:
   ```
   flutter run -d android
   ```
   (Replace `android` with `ios` for iOS devices)

2. Enter the IP address and port (default: 4040) of your server
3. Connect and use the touchpad to control your mouse

## Requirements
- Flutter SDK
- Mobile device or emulator
- Desktop environment for the server

## Dependencies
- `tray_manager`: For system tray support
- `window_manager`: For desktop window management
- `mouse`: For controlling the mouse cursor
