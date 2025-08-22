import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mockito/mockito.dart';

import '../../lib/core/app.route/routes.dart';

class MockGoRouter extends Mock implements GoRouter {}

void main() {
  group('BottomNavigation Tests', () {
    testWidgets('BottomNavigation displays correct items for Uzbek', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('uz'),
          home: MainWrapper(child: Container()),
        ),
      );

      expect(find.text('Bosh sahifa'), findsOneWidget);
      expect(find.text('Simptomlar'), findsOneWidget);
      expect(find.text('Tahlillar'), findsOneWidget);
      expect(find.text('Sozlamalar'), findsOneWidget);
    });

    testWidgets('BottomNavigation displays correct items for English', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          home: MainWrapper(child: Container()),
        ),
      );

      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Symptoms'), findsOneWidget);
      expect(find.text('Insights'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);
    });

    testWidgets('BottomNavigation changes route on tap', (WidgetTester tester) async {
      final router = MockGoRouter();

      await tester.pumpWidget(
        MaterialApp(
          home: MainWrapper(child: Container()),
        ),
      );

      await tester.tap(find.text('Simptomlar'));
      await tester.pumpAndSettle();

      verify(router.go('/symptoms')).called(1);
    });
  });
}