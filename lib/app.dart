import 'package:evulation_tracker_app/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/services/translation_service.dart';
import 'features/sample/presentation/bloc/chart/chart_bloc.dart';
import 'features/sample/presentation/bloc/settings/settings_bloc.dart';
import 'features/sample/presentation/bloc/settings/settings_event.dart';
import 'features/sample/presentation/bloc/symptom/symptom_bloc.dart';
import 'injection.dart';
import 'core/app.route/routes.dart';

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => MyAppState();
}

class MyAppState extends State<MyApp> {
  late final GoRouter _router;
  Locale? _locale;

  @override
  void initState() {
    super.initState();
    _loadLocale();
    _router = AppRouter.router;
  }

  Future<void> _loadLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final savedLang = prefs.getString('language') ?? 'uz';
    setState(() {
      _locale = Locale(savedLang);
    });
  }

  void changeLanguage(String langCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', langCode);
    setState(() {
      _locale = Locale(langCode);
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => getIt<SettingsBloc>()..add(LoadSettingsEvent())),
        BlocProvider(create: (context) => getIt<SymptomBloc>()),
        BlocProvider(create: (context) => getIt<ChartBloc>()),
      ],
      child: MaterialApp.router(
        routerConfig: _router,
        debugShowCheckedModeBanner: false,
        title: 'Ovulyatsiya Kuzatuvchi',
        theme: AppTheme.buildTheme(),
        locale: _locale,
        supportedLocales: TranslationService.supportedLocales,
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
      ),
    );
  }
}