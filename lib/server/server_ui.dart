import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';

import '../common/mouse_controller.dart';
import 'services/mouse_server_service.dart';
import 'widgets/status_card.dart';
import 'widgets/clients_card.dart';
import 'widgets/logs_card.dart';

/// Main entry point for the server UI application
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _initializeWindowManager();
  await _setupTrayIcon();

  runApp(
    ChangeNotifierProvider(
      create: (_) => MouseServerService(),
      child: const ServerUIApp(),
    ),
  );
}

/// Initialize the window manager for desktop UI
Future<void> _initializeWindowManager() async {
  await windowManager.ensureInitialized();
  WindowOptions windowOptions = const WindowOptions(
    size: Size(800, 600),
    center: true,
    title: 'Mouse Server UI',
    minimumSize: Size(400, 300),
  );
  await windowManager.waitUntilReadyToShow(windowOptions, () async {
    await windowManager.show();
    await windowManager.focus();
  });
}

/// Set up the tray icon for the application
Future<void> _setupTrayIcon() async {
  final iconPath = Platform.isWindows
      ? 'assets/tray_icon.png'
      : 'assets/tray_icon.png';
  await trayManager.setIcon(iconPath);
}

/// The main application widget
class ServerUIApp extends StatelessWidget {
  const ServerUIApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mouse Server UI',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        brightness: Brightness.light,
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      themeMode: ThemeMode.system,
      home: const ServerUIScreen(),
    );
  }
}

/// The main screen of the server UI
class ServerUIScreen extends StatefulWidget {
  const ServerUIScreen({Key? key}) : super(key: key);

  @override
  State<ServerUIScreen> createState() => _ServerUIScreenState();
}

class _ServerUIScreenState extends State<ServerUIScreen>
    with TrayListener, WindowListener {
  bool _minimizeToTray = true;

  @override
  void initState() {
    super.initState();
    _initializeListeners();
  }

  /// Initialize listeners and start the server
  void _initializeListeners() async {
    trayManager.addListener(this);
    windowManager.addListener(this);
    await windowManager.setPreventClose(true);
    await _setupTrayMenu();

    // Start the server
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final serverService = Provider.of<MouseServerService>(
        context,
        listen: false,
      );
      serverService.startServer();
    });
  }

  @override
  void dispose() {
    _cleanupListeners();
    super.dispose();
  }

  /// Clean up listeners when disposing
  void _cleanupListeners() {
    trayManager.removeListener(this);
    windowManager.removeListener(this);
  }

  /// Set up the tray menu for system tray functionality
  Future<void> _setupTrayMenu() async {
    final menu = Menu(
      items: [
        MenuItem(key: 'show', label: 'Show'),
        MenuItem(key: 'hide', label: 'Hide'),
        MenuItem(key: 'exit', label: 'Exit'),
      ],
    );
    await trayManager.setContextMenu(menu);
    await trayManager.setToolTip('Mouse Server');
  }

  @override
  void onTrayIconMouseDown() async {
    await trayManager.popUpContextMenu();
  }

  @override
  void onTrayMenuItemClick(MenuItem menuItem) async {
    if (menuItem.key == 'show') {
      await windowManager.show();
    } else if (menuItem.key == 'hide') {
      await windowManager.hide();
    } else if (menuItem.key == 'exit') {
      exit(0);
    }
  }

  @override
  void onWindowClose() async {
    bool isPreventClose = await windowManager.isPreventClose();
    if (isPreventClose) {
      await windowManager.hide();

      final serverService = Provider.of<MouseServerService>(
        context,
        listen: false,
      );
      serverService.addLog('Window closed - application running in tray');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<MouseServerService>(
      builder: (context, serverService, child) {
        return Scaffold(
          appBar: _buildAppBar(context, serverService),
          body: _buildBody(context, serverService),
        );
      },
    );
  }

  /// Build the app bar with actions
  AppBar _buildAppBar(BuildContext context, MouseServerService serverService) {
    return AppBar(
      title: const Text('Mouse Server UI'),
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh),
          onPressed: () => serverService.startServer(),
          tooltip: 'Restart Server',
        ),
        _buildMenuButton(),
      ],
    );
  }

  /// Build the popup menu button with options
  PopupMenuButton<String> _buildMenuButton() {
    return PopupMenuButton<String>(
      onSelected: (value) {
        if (value == 'exit') {
          exit(0);
        } else if (value == 'minimize') {
          windowManager.minimize();
        } else if (value == 'toggleMinimizeToTray') {
          setState(() => _minimizeToTray = !_minimizeToTray);
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'toggleMinimizeToTray',
          child: Row(
            children: [
              Icon(
                _minimizeToTray
                    ? Icons.check_box
                    : Icons.check_box_outline_blank,
              ),
              const SizedBox(width: 8),
              const Text('Minimize to Tray'),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'minimize',
          child: Row(
            children: [
              Icon(Icons.minimize),
              SizedBox(width: 8),
              Text('Minimize'),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'exit',
          child: Row(
            children: [
              Icon(Icons.exit_to_app),
              SizedBox(width: 8),
              Text('Exit'),
            ],
          ),
        ),
      ],
    );
  }

  /// Build the main body of the UI
  Widget _buildBody(BuildContext context, MouseServerService serverService) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StatusCard(
            status: serverService.status,
            localIps: serverService.localIps,
            port: serverService.port,
            clientCount: serverService.clients.length,
          ),
          const SizedBox(height: 16),
          const Text(
            'Connected Clients:',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          ClientsCard(
            clients: serverService.clients,
            onDisconnect: (client) {
              serverService.disconnectClient(client);
            },
          ),
          const SizedBox(height: 16),
          const Text(
            'Log Messages:',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          LogsCard(
            logs: serverService.logs,
            onClear: () => serverService.clearLogs(),
          ),
        ],
      ),
    );
  }
}
