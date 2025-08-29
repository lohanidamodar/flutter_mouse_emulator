import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';
import 'mouse_ffi_update.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _initializeWindowManager();
  await _setupTrayIcon();
  runApp(const ServerUIApp());
}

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

Future<void> _setupTrayIcon() async {
  final iconPath = Platform.isWindows
      ? 'g:\\dev\\projects\\flutter_mouse_emulator\\assets\\tray_icon.png'
      : 'assets/tray_icon.png';
  await trayManager.setIcon(iconPath);
}

class ServerUIApp extends StatefulWidget {
  const ServerUIApp({super.key});

  @override
  State<ServerUIApp> createState() => _ServerUIAppState();
}

class _ServerUIAppState extends State<ServerUIApp>
    with TrayListener, WindowListener {
  // Server state
  ServerSocket? _serverSocket;
  final List<Socket> _clients = [];
  String _status = 'Stopped';
  int _port = 0;
  final List<String> _logs = [];
  List<String> _localIps = [];
  bool _minimizeToTray = true;

  @override
  void initState() {
    super.initState();
    _initializeServices();
  }

  void _initializeServices() async {
    trayManager.addListener(this);
    windowManager.addListener(this);
    await windowManager.setPreventClose(true);
    await _setupTrayMenu();
    await _getLocalIps();
    _startServer();
  }

  @override
  void dispose() {
    _cleanupServices();
    super.dispose();
  }

  void _cleanupServices() {
    trayManager.removeListener(this);
    windowManager.removeListener(this);
    _serverSocket?.close();
    for (var client in _clients) {
      client.close();
    }
  }

  // Network methods
  Future<void> _getLocalIps() async {
    try {
      List<NetworkInterface> interfaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
      );
      List<String> ips = [];
      for (var interface in interfaces) {
        for (var addr in interface.addresses) {
          if (!addr.isLoopback) {
            ips.add(addr.address);
          }
        }
      }
      setState(() => _localIps = ips);
    } catch (e) {
      _addLog('Error getting local IPs: $e');
    }
  }

  Future<void> _startServer() async {
    try {
      _serverSocket = await ServerSocket.bind(InternetAddress.anyIPv4, 4040);
      setState(() {
        _status = 'Running';
        _port = _serverSocket!.port;
        _addLog('Server started on port $_port');
      });

      _serverSocket!.listen(_handleClientConnection);
    } catch (e) {
      setState(() {
        _status = 'Error';
        _addLog('Server error: $e');
      });
    }
  }

  void _handleClientConnection(Socket client) {
    setState(() {
      _clients.add(client);
      _addLog(
        'Client connected: ${client.remoteAddress.address}:${client.remotePort}',
      );
    });

    client.listen(
      (data) => _handleClientData(client, data),
      onError: (error) => _handleClientError(client, error),
      onDone: () => _handleClientDisconnect(client),
    );
  }

  void _handleClientData(Socket client, List<int> data) {
    final message = utf8.decode(data);
    setState(() => _addLog('Received: $message'));
    handleMouseCommand(message);
  }

  void _handleClientError(Socket client, error) {
    setState(() => _addLog('Client error: $error'));
  }

  void _handleClientDisconnect(Socket client) {
    if (_clients.contains(client)) {
      setState(() {
        _clients.remove(client);
        _addLog(
          'Client disconnected: ${client.remoteAddress.address}:${client.remotePort}',
        );
      });
    }
  }

  void _addLog(String message) {
    _logs.add('${DateTime.now().toIso8601String().substring(11, 19)} $message');
  }

  void _restartServer() {
    _serverSocket?.close();
    setState(() {
      _status = 'Restarting';
      _clients.clear();
      _addLog('Restarting server...');
    });
    _startServer();
  }

  // Tray methods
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
    switch (menuItem.key) {
      case 'show':
        await windowManager.show();
        break;
      case 'hide':
        await windowManager.hide();
        break;
      case 'exit':
        exit(0);
    }
  }

  // Window methods
  @override
  void onWindowClose() async {
    bool isPreventClose = await windowManager.isPreventClose();
    if (isPreventClose) {
      await windowManager.hide();
      setState(() => _addLog('Window closed - application running in tray'));
    }
  }

  // UI Building methods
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
      home: Scaffold(appBar: _buildAppBar(), body: _buildBody()),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      title: const Text('Mouse Server UI'),
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh),
          onPressed: _restartServer,
          tooltip: 'Restart Server',
        ),
        _buildMenuButton(),
      ],
    );
  }

  PopupMenuButton<String> _buildMenuButton() {
    return PopupMenuButton<String>(
      onSelected: (value) {
        switch (value) {
          case 'exit':
            exit(0);
          case 'minimize':
            windowManager.minimize();
            break;
          case 'toggleMinimizeToTray':
            setState(() => _minimizeToTray = !_minimizeToTray);
            break;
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
        PopupMenuItem(
          value: 'minimize',
          child: const Row(
            children: [
              Icon(Icons.minimize),
              SizedBox(width: 8),
              Text('Minimize'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'exit',
          child: const Row(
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

  Widget _buildBody() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStatusCard(),
          const SizedBox(height: 16),
          const Text(
            'Connected Clients:',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          _buildClientsCard(),
          const SizedBox(height: 16),
          const Text(
            'Log Messages:',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          _buildLogsCard(),
        ],
      ),
    );
  }

  Widget _buildStatusCard() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  _status == 'Running' ? Icons.check_circle : Icons.error,
                  color: _status == 'Running' ? Colors.green : Colors.red,
                ),
                const SizedBox(width: 8),
                Text(
                  'Status: $_status',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Server IPs:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            ..._buildIpAddressList(),
            Text('Port: $_port', style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 8),
            Text(
              'Connected clients: ${_clients.length}',
              style: const TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildIpAddressList() {
    if (_localIps.isEmpty) {
      return [
        const Text(
          'Detecting...',
          style: TextStyle(fontSize: 16, fontStyle: FontStyle.italic),
        ),
      ];
    }
    return _localIps
        .map((ip) => Text(ip, style: const TextStyle(fontSize: 16)))
        .toList();
  }

  Widget _buildClientsCard() {
    return Card(
      elevation: 2,
      child: Container(
        height: 100,
        padding: const EdgeInsets.all(8),
        child: _clients.isEmpty
            ? const Center(child: Text('No clients connected'))
            : ListView.builder(
                itemCount: _clients.length,
                itemBuilder: (context, index) =>
                    _buildClientListItem(_clients[index]),
              ),
      ),
    );
  }

  Widget _buildClientListItem(Socket client) {
    return ListTile(
      dense: true,
      leading: const Icon(Icons.devices),
      title: Text('${client.remoteAddress.address}:${client.remotePort}'),
      trailing: IconButton(
        icon: const Icon(Icons.close),
        onPressed: () {
          client.close();
          setState(() {
            _clients.remove(client);
            _addLog(
              'Client disconnected: ${client.remoteAddress.address}:${client.remotePort}',
            );
          });
        },
        tooltip: 'Disconnect client',
      ),
    );
  }

  Widget _buildLogsCard() {
    return Expanded(
      child: Card(
        elevation: 2,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => setState(() => _logs.clear()),
                    tooltip: 'Clear logs',
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: _logs.length,
                reverse: true,
                itemBuilder: (context, index) {
                  final log = _logs[_logs.length - index - 1];
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16.0,
                      vertical: 4.0,
                    ),
                    child: Text(
                      log,
                      style: const TextStyle(fontFamily: 'monospace'),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
