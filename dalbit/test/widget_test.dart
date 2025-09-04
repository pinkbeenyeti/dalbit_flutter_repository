// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:dalbit/main.dart';
import 'package:dalbit/providers/bluetooth_provider.dart';

void main() {
  testWidgets('DALBIT app basic test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (context) => BluetoothProvider(),
        child: const DalbitApp(),
      ),
    );

    // Verify that our app contains DALBIT text.
    expect(find.text('DALBIT'), findsOneWidget);
    expect(find.text('DALBIT IoT Control'), findsOneWidget);

    // Verify that the scan button exists
    expect(find.text('DALBIT 디바이스 스캔 시작'), findsOneWidget);
  });
}
