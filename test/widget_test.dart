import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pusula/features/auth/login_screen.dart';

void main() {
  testWidgets('Login screen shows Pusula title', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: LoginScreen())),
    );
    expect(find.text('Pusula'), findsOneWidget);
  });

  testWidgets('Login screen has Giriş button', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: LoginScreen())),
    );
    expect(find.text('Giriş'), findsOneWidget);
  });
}
