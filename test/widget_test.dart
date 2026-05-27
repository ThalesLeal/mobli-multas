import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app_multa_mobile/main.dart';

void main() {
  testWidgets('App inicia na splash', (WidgetTester tester) async {
    await tester.pumpWidget(const MultaApp());
    expect(find.byIcon(Icons.local_police), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
