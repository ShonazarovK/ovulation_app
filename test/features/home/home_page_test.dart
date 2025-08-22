import 'package:evulation_tracker_app/features/sample/presentation/bloc/settings/settings_state.dart';
import 'package:evulation_tracker_app/features/sample/presentation/widgets/home/calendar_Wg.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../../../lib/features/sample/presentation/pages/home_page.dart';
import '../../../lib/features/sample/presentation/bloc/settings/settings_bloc.dart';
import '../../../lib/features/sample/domain/entities/user_settings.dart';

class MockSettingsBloc extends Mock implements SettingsBloc {}
class MockSettingsState extends Mock implements SettingsState {}

void main() {
  group('HomePage Tests', () {
    late MockSettingsBloc mockSettingsBloc;

    setUp(() {
      mockSettingsBloc = MockSettingsBloc();
    });

    testWidgets('HomePage displays loading indicator initially', (WidgetTester tester) async {
      when(mockSettingsBloc.stream).thenAnswer((_) => Stream.value(SettingsLoading()));
      when(mockSettingsBloc.state).thenReturn(SettingsLoading());

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<SettingsBloc>(
            create: (context) => mockSettingsBloc,
            child: const HomePage(),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('HomePage displays data when loaded', (WidgetTester tester) async {
      final settings = UserSettings(
        lastPeriodDate: DateTime.now().subtract(const Duration(days: 10)),
        cycleLength: 28,
        periodLength: 5,
        notificationsEnabled: true,
        notificationTime: const TimeOfDay(hour: 9, minute: 0),
      );

      when(mockSettingsBloc.stream).thenAnswer((_) => Stream.value(SettingsLoaded(settings)));
      when(mockSettingsBloc.state).thenReturn(SettingsLoaded(settings));

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<SettingsBloc>(
            create: (context) => mockSettingsBloc,
            child: const HomePage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Bosh sahifa'), findsOneWidget);
      expect(find.byType(CalendarWidget), findsOneWidget);
    });

    testWidgets('HomePage shows error message when error occurs', (WidgetTester tester) async {
      when(mockSettingsBloc.stream).thenAnswer((_) => Stream.value(SettingsError('Error loading settings')));
      when(mockSettingsBloc.state).thenReturn(SettingsError('Error loading settings'));

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<SettingsBloc>(
            create: (context) => mockSettingsBloc,
            child: const HomePage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Error loading settings'), findsOneWidget);
    });
  });
}