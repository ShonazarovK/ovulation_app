import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mockito/mockito.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../lib/app.dart';
import '../lib/core/app.route/routes.dart';

class MockGoRouter extends Mock implements GoRouter {}
class MockSharedPreferences extends Mock implements SharedPreferences {}

void main() {
  group('MyApp Tests', () {
    testWidgets('App builds correctly', (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({'language': 'uz'});

      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      expect(find.byType(MaterialApp), findsOneWidget);
    });

    testWidgets('Navigation works correctly', (WidgetTester tester) async {
      final router = MockGoRouter();
      when(router.go('/')).thenReturn(null);

      await tester.pumpWidget(
        MaterialApp(
          home: MainWrapper(child: Container()),
        ),
      );
      expect(find.text('Bosh sahifa'), findsOneWidget);
      expect(find.text('Simptomlar'), findsOneWidget);
      expect(find.text('Tahlillar'), findsOneWidget);
      expect(find.text('Sozlamalar'), findsOneWidget);
    });
  });
}