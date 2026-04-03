import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_mouse_emulator/flutter_mouse_emulator.dart';

void main() {
  group('ConnectionView', () {
    testWidgets('renders connection form', (WidgetTester tester) async {
      final controller = TextEditingController(text: '192.168.1.100');
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ConnectionView(
              ipController: controller,
              statusMessage: 'Not connected',
              connecting: false,
              isConnected: false,
              onConnect: () {},
            ),
          ),
        ),
      );

      expect(find.text('Connect to Mouse Server'), findsOneWidget);
      expect(find.text('Not connected'), findsOneWidget);
      expect(find.text('Connect'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
    });

    testWidgets('shows loading state when connecting',
        (WidgetTester tester) async {
      final controller = TextEditingController(text: '192.168.1.100');
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ConnectionView(
              ipController: controller,
              statusMessage: 'Connecting...',
              connecting: true,
              isConnected: false,
              onConnect: () {},
            ),
          ),
        ),
      );

      expect(find.text('Connecting...'), findsWidgets);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });
  });

  group('ControlButton', () {
    testWidgets('renders with text and icon', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ControlButton(
              text: 'Left Click',
              icon: Icons.mouse,
              color: Colors.blue,
              onPressed: () {},
            ),
          ),
        ),
      );

      expect(find.text('Left Click'), findsOneWidget);
      expect(find.byIcon(Icons.mouse), findsOneWidget);
    });

    testWidgets('calls onPressed when tapped', (WidgetTester tester) async {
      var pressed = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ControlButton(
              text: 'Click',
              icon: Icons.mouse,
              color: Colors.blue,
              onPressed: () => pressed = true,
            ),
          ),
        ),
      );

      await tester.tap(find.byType(ElevatedButton));
      expect(pressed, isTrue);
    });
  });

  group('StatusCard', () {
    testWidgets('shows running status', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StatusCard(
              status: 'Running',
              localIps: ['192.168.1.100'],
              port: 4040,
              clientCount: 2,
            ),
          ),
        ),
      );

      expect(find.text('Status: Running'), findsOneWidget);
      expect(find.text('192.168.1.100'), findsOneWidget);
      expect(find.text('Port: 4040'), findsOneWidget);
      expect(find.text('Connected clients: 2'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
    });

    testWidgets('shows detecting when no IPs', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StatusCard(
              status: 'Stopped',
              localIps: [],
              port: 4040,
              clientCount: 0,
            ),
          ),
        ),
      );

      expect(find.text('Detecting...'), findsOneWidget);
      expect(find.byIcon(Icons.error), findsOneWidget);
    });
  });

  group('MouseClientService', () {
    test('initial state is disconnected', () {
      final service = MouseClientService();
      expect(service.isConnected, isFalse);
      expect(service.lastServerIp, isNull);
      expect(service.lastServerPort, isNull);
      service.dispose();
    });

    test('disconnect from unconnected state does not throw', () {
      final service = MouseClientService();
      expect(() => service.disconnect(), returnsNormally);
      service.dispose();
    });
  });

  group('MouseServerService', () {
    test('initial state is stopped', () {
      final service = MouseServerService(port: 5050);
      expect(service.isRunning, isFalse);
      expect(service.status, 'Stopped');
      expect(service.port, 5050);
      expect(service.clients, isEmpty);
      expect(service.logs, isEmpty);
      service.dispose();
    });

    test('default port is 4040', () {
      final service = MouseServerService();
      expect(service.port, 4040);
      service.dispose();
    });

    test('clearLogs removes all entries', () {
      final service = MouseServerService();
      service.addLog('test message');
      expect(service.logs, isNotEmpty);
      service.clearLogs();
      expect(service.logs, isEmpty);
      service.dispose();
    });
  });
}
