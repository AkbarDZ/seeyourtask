import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seeyourtask/main.dart';

void main() {
  testWidgets('SeeYourTask smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const SeeYourTaskApp());
    expect(find.byType(SeeYourTaskApp), findsOneWidget);
    expect(find.byType(Image), findsWidgets);
  });
}
