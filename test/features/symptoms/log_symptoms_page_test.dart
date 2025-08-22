import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../../../lib/features/sample/presentation/pages/logsymptoms_page.dart';
import '../../../lib/features/sample/presentation/bloc/symptom/symptom_bloc.dart';
import '../../../lib/features/sample/presentation/bloc/symptom/symptom_state.dart';

class MockSymptomBloc extends Mock implements SymptomBloc {}
class MockSymptomState extends Mock implements SymptomState {}

void main() {
  group('LogSymptomsPage Tests', () {
    late MockSymptomBloc mockSymptomBloc;

    setUp(() {
      mockSymptomBloc = MockSymptomBloc();
    });

    testWidgets('LogSymptomsPage displays form fields', (WidgetTester tester) async {
      when(mockSymptomBloc.stream).thenAnswer((_) => Stream.value(SymptomInitial()));
      when(mockSymptomBloc.state).thenReturn(SymptomInitial());

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<SymptomBloc>(
            create: (context) => mockSymptomBloc,
            child: const LogSymptomsPage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(TextFormField), findsNWidgets(2));
      expect(find.text('Basal Body Temperature'), findsOneWidget);
      expect(find.text('Additional Notes (optional)'), findsOneWidget);
    });

    testWidgets('LogSymptomsPage shows success message when symptom is logged', (WidgetTester tester) async {
      when(mockSymptomBloc.stream).thenAnswer((_) => Stream.value(SymptomLogged()));
      when(mockSymptomBloc.state).thenReturn(SymptomLogged());

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<SymptomBloc>(
            create: (context) => mockSymptomBloc,
            child: const LogSymptomsPage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Should show success message
      expect(find.text('Symptoms saved successfully'), findsOneWidget);
    });
  });
}