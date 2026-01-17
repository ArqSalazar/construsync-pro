// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:construsync_pro/main.dart';
import 'package:construsync_pro/core/config/app_config.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build app with dev config
    await tester.pumpWidget(ConstrusyncProApp(config: AppConfig.development()));

    // Verify app builds without crashing
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
