// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:secchand/main.dart';

void main() {
  testWidgets('App shows HomeScreen initially with products', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const SecChandApp());

    // Verify that the HomeScreen is shown with the correct title.
    expect(find.text('SecChand - Second Hand AI'), findsOneWidget);

    // Verify that the search bar is present.
    expect(find.byType(TextField), findsOneWidget);
    
    // pumpAndSettle is needed to allow time for the GridView to build.
    await tester.pumpAndSettle();

    // Verify that a mock product is displayed.
    expect(find.text('Vintage Camera'), findsOneWidget);

    // Verify bottom navigation bar items are present.
    expect(find.byIcon(Icons.home), findsOneWidget);
    expect(find.byIcon(Icons.add_box), findsOneWidget);
    expect(find.byIcon(Icons.chat), findsOneWidget);
    expect(find.byIcon(Icons.person), findsOneWidget);
  });

  testWidgets('Tapping Sell navigation item shows AddProductScreen', (WidgetTester tester) async {
    await tester.pumpWidget(const SecChandApp());

    // Tap the 'Sell' icon and trigger a frame.
    await tester.tap(find.byIcon(Icons.add_box));
    await tester.pumpAndSettle(); // Use pumpAndSettle for screen transitions.

    // Verify that AddProductScreen is now visible by checking its title.
    expect(find.text('Sell / Trade Your Item'), findsOneWidget);

    // Verify that a widget unique to AddProductScreen is present.
    expect(find.text('What are you selling?'), findsOneWidget);

    // Verify that HomeScreen's title is no longer visible.
    expect(find.text('SecChand - Second Hand AI'), findsNothing);
  });
}
