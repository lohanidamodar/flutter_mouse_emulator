import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';
import 'mouse_ffi_update.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize window manager
  await windowManager.ensureInitialized();
  WindowOptions windowOptions = WindowOptions(
    size: Size(800, 600),
    center: true,
    title: 'Mouse Server UI',
    minimumSize: Size(400, 300),
  );
  await windowManager.waitUntilReadyToShow(windowOptions, () async {
    await windowManager.show();
    await windowManager.focus();
  });

  // Setup tray
  await trayManager.setIcon(
    Platform.isWindows
        ? 'g:\\dev\\projects\\flutter_mouse_emulator\\assets\\tray_icon.png'
        : 'assets/tray_icon.png',
  );

  runApp(ServerUIApp());
}

class ServerUIApp extends StatefulWidget {
  @override
  State<ServerUIApp> createState() => _ServerUIAppState();
}

class _ServerUIAppState extends State<ServerUIApp>
    with TrayListener, WindowListener {
  ServerSocket? _serverSocket;
  List<Socket> _clients = [];
  String _status = 'Stopped';
  String _ip = '';
  List<String> _localIps = [];
  int _port = 0;
  List<String> _logs = [];
  bool _minimizeToTray = true;

  Future<void> _getLocalIps() async {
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
    setState(() {
      _localIps = ips;
    });
  }

  @override
  void initState() {
    super.initState();
    trayManager.addListener(this);
    windowManager.addListener(this);
    _getLocalIps();
    _startServer();
    _setupTrayMenu();
    _initWindowManager();
  }

  Future<void> _initWindowManager() async {
    // Set prevent close to true so we can handle the close event
    await windowManager.setPreventClose(true);
  }

  @override
  void dispose() {
    trayManager.removeListener(this);
    windowManager.removeListener(this);
    _serverSocket?.close();
    for (var client in _clients) {
      client.close();
    }
    super.dispose();
  }

  void _setupTrayMenu() async {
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
      // Hide the window instead of closing it
      await windowManager.hide();
      setState(() {
        _logs.add('Window closed - application running in tray');
      });
    }
  }

  Future<void> _startServer() async {
    try {
      _serverSocket = await ServerSocket.bind(InternetAddress.anyIPv4, 4040);
      setState(() {
        _status = 'Running';
        _ip = _serverSocket!.address.address;
        _port = _serverSocket!.port;
        _logs.add('Server started on $_ip:$_port');
        // Refresh the local IPs when server starts
        _getLocalIps();
      });
      _serverSocket!.listen((client) {
        setState(() {
          _clients.add(client);
          _logs.add(
            'Client connected: ${client.remoteAddress.address}:${client.remotePort}',
          );
        });

        // Handle client messages
        client.listen(
          (data) {
            final message = utf8.decode(data);
            setState(() {
              _logs.add('Received: $message');
            });
            _handleMouseCommand(message);
          },
          onError: (error) {
            setState(() {
              _logs.add('Client error: $error');
            });
          },
          onDone: () {
            setState(() {
              _clients.remove(client);
              _logs.add(
                'Client disconnected: ${client.remoteAddress.address}:${client.remotePort}',
              );
            });
          },
        );
      });
    } catch (e) {
      setState(() {
        _status = 'Error';
        _logs.add('Server error: $e');
      });
    }
  }

  void _handleMouseCommand(String command) {
    // Integrate with mouse_ffi_update.dart
    handleMouseCommand(command);
  }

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
      home: Scaffold(
        appBar: AppBar(
          title: Text('Mouse Server UI'),
          actions: [
            IconButton(
              icon: Icon(Icons.refresh),
              onPressed: () {
                if (_serverSocket != null) {
                  _serverSocket!.close();
                  setState(() {
                    _status = 'Restarting';
                    _clients.clear();
                  });
                  _startServer();
                } else {
                  _startServer();
                }
              },
              tooltip: 'Restart Server',
            ),
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'exit') {
                  exit(0);
                } else if (value == 'minimize') {
                  windowManager.minimize();
                } else if (value == 'toggleMinimizeToTray') {
                  setState(() {
                    _minimizeToTray = !_minimizeToTray;
                  });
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
                      SizedBox(width: 8),
                      Text('Minimize to Tray'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'minimize',
                  child: Row(
                    children: [
                      Icon(Icons.minimize),
                      SizedBox(width: 8),
                      Text('Minimize'),
                    ],
                  ),
                ),
                PopupMenuItem(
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
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildStatusCard(),
              SizedBox(height: 16),
              Text(
                'Connected Clients:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              _buildClientsCard(),
              SizedBox(height: 16),
              Text(
                'Log Messages:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              _buildLogsCard(),
            ],
          ),
        ),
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
                SizedBox(width: 8),
                Text(
                  'Status: $_status',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            SizedBox(height: 8),
            Text(
              'Server IPs:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            ..._localIps.isNotEmpty
                ? _localIps
                      .map((ip) => Text(ip, style: TextStyle(fontSize: 16)))
                      .toList()
                : [
                    Text(
                      'Detecting...',
                      style: TextStyle(
                        fontSize: 16,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
            Text('Port: $_port', style: TextStyle(fontSize: 16)),
            SizedBox(height: 8),
            Text(
              'Connected clients: ${_clients.length}',
              style: TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClientsCard() {
    return Card(
      elevation: 2,
      child: Container(
        height: 100,
        padding: EdgeInsets.all(8),
        child: _clients.isEmpty
            ? Center(child: Text('No clients connected'))
            : ListView.builder(
                itemCount: _clients.length,
                itemBuilder: (context, index) {
                  final client = _clients[index];
                  return ListTile(
                    dense: true,
                    leading: Icon(Icons.devices),
                    title: Text(
                      '${client.remoteAddress.address}:${client.remotePort}',
                    ),
                    trailing: IconButton(
                      icon: Icon(Icons.close),
                      onPressed: () {
                        client.close();
                        setState(() {
                          _clients.remove(client);
                          _logs.add(
                            'Client disconnected: ${client.remoteAddress.address}:${client.remotePort}',
                          );
                        });
                      },
                      tooltip: 'Disconnect client',
                    ),
                  );
                },
              ),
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
                    icon: Icon(Icons.delete),
                    onPressed: () {
                      setState(() {
                        _logs.clear();
                      });
                    },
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
                    child: Text(log, style: TextStyle(fontFamily: 'monospace')),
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
