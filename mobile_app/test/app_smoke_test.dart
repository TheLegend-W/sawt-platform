import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sawt/app/app.dart';

void main() {
  testWidgets('app boots to splash', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: SawtApp()));
    await tester.pump();
    expect(find.byType(MaterialApp), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 2));
  });
}
