// Test basique pour vérifier que l'application se lance correctement

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:residence_front/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Vérifier que l'app se lance sans erreur
    await tester.pumpWidget(const AppRoot());
    await tester.pump();

    // Vérifier qu'on a un CircularProgressIndicator pendant l'initialisation
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
