/// A Flutter package for building wireless mouse control applications.
///
/// Provides client and server components for remote mouse control over TCP
/// sockets. The mobile client sends gesture commands (move, click, scroll)
/// to a desktop server that executes them via platform-native APIs.
///
/// ## Client components
///
/// Use [MouseClientService] to connect to a mouse server and send commands:
///
/// ```dart
/// final client = MouseClientService();
/// await client.connect('192.168.1.100', 4040);
/// client.send('move:10,5');
/// ```
///
/// Pre-built widgets are available for the client UI:
/// - [ConnectionView] - Server IP input form
/// - [ConnectedView] - Touchpad with gesture detection
/// - [ControlButton] - Styled action button
///
/// ## Server components
///
/// Use [MouseServerService] to receive commands from connected clients:
///
/// ```dart
/// final server = MouseServerService(port: 4040);
/// server.onCommand = (cmd) => handleMouseCommand(cmd);
/// await server.startServer();
/// ```
///
/// On Windows, [MouseController] provides native mouse control via FFI,
/// and [handleMouseCommand] parses command strings into mouse actions.
///
/// Pre-built widgets for the server dashboard:
/// - [StatusCard] - Server status display
/// - [ClientsCard] - Connected clients list
/// - [LogsCard] - Log message viewer
library flutter_mouse_emulator;

// Client
export 'src/client/mouse_client_service.dart';
export 'src/client/widgets/connected_view.dart';
export 'src/client/widgets/connection_view.dart';
export 'src/client/widgets/control_button.dart';

// Server
export 'src/server/mouse_server_service.dart';
export 'src/server/mouse_controller.dart';
export 'src/server/widgets/status_card.dart';
export 'src/server/widgets/clients_card.dart';
export 'src/server/widgets/logs_card.dart';
