import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:quickdrop/app.dart';

void main() {
  setUp(() async {
    Hive.init('test/.hive');
  });

  tearDown(() async {
    await Hive.deleteBoxFromDisk('devices');
  });

  testWidgets('QuickDrop app renders home page', (WidgetTester tester) async {
    await tester.pumpWidget(const QuickDropApp());
    await tester.pumpAndSettle();

    expect(find.text('QuickDrop'), findsOneWidget);
    expect(find.text('还没有配对设备'), findsOneWidget);
    expect(find.text('扫描二维码'), findsOneWidget);
  });
}
