// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hello_serverpod/theme/alerty_theme.dart';

void main() {
  testWidgets('AlertyTheme builds dark MaterialApp without errors', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AlertyTheme.darkTheme(),
        home: const Scaffold(body: Center(child: Text('Alerty Ready'))),
      ),
    );
    expect(find.text('Alerty Ready'), findsOneWidget);
  });
}
