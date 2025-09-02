// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mytask/main.dart';

void main() {
  testWidgets('Welcome screen loads correctly', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(MyApp());

    // Verify that welcome screen elements are present
    expect(find.text('Selamat Datang MyTask'), findsOneWidget);
    expect(find.text('Silakan pilih untuk melanjutkan'), findsOneWidget);
    expect(find.text('MASUK'), findsOneWidget);
    expect(find.text('DAFTAR'), findsOneWidget);
    
    // Verify that buttons are present
    expect(find.byType(ElevatedButton), findsOneWidget);
    expect(find.byType(OutlinedButton), findsOneWidget);
    
    // Verify icons are present
    expect(find.byIcon(Icons.assignment), findsOneWidget);
    expect(find.byIcon(Icons.login), findsOneWidget);
    expect(find.byIcon(Icons.person_add), findsOneWidget);
  });

  testWidgets('Buttons are tappable', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(MyApp());

    // Test MASUK button tap
    await tester.tap(find.text('MASUK'));
    await tester.pump();
    
    // Test DAFTAR button tap
    await tester.tap(find.text('DAFTAR'));
    await tester.pump();
    
    // If no exceptions thrown, buttons are working
    expect(find.text('MASUK'), findsOneWidget);
    expect(find.text('DAFTAR'), findsOneWidget);
  });
}