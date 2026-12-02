import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders a basic MaterialApp without plugins', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: Text('Sasacation'))),
    );

    expect(find.text('Sasacation'), findsOneWidget);
  });
}
