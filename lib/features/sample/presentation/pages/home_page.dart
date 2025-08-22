import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../app.dart';
import '../../../../core/services/translation_service.dart';
import '../../../../main.dart';
import '../../domain/entities/user_settings.dart';
import '../bloc/settings/settings_bloc.dart';
import '../bloc/settings/settings_event.dart';
import '../bloc/settings/settings_state.dart';
import '../widgets/home/custom_app_bar.dart';
import '../widgets/home/home_content.dart';
import '../widgets/home/wave_background.dart';


class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late DateTime _selectedDay;
  late TranslationService _translationService;
  String _currentLanguage = 'uz';

  @override
  void initState() {
    super.initState();
    _selectedDay = DateTime.now();
    context.read<SettingsBloc>().add(LoadSettingsEvent());
    _translationService = TranslationService();
    _loadLanguage();
  }

  Future<void> _loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final langCode = prefs.getString('language') ?? 'uz';
    await _translationService.load(Locale(langCode));
    if (mounted) setState(() => _currentLanguage = langCode);
  }

  Future<void> _changeLanguage(String langCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', langCode);

    final myAppState = context.findAncestorStateOfType<MyAppState>();
    myAppState?.changeLanguage(langCode);

    setState(() => _currentLanguage = langCode);
    await _translationService.load(Locale(langCode));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: CustomHomeAppBar(
        translationService: _translationService,
        onChangeLanguage: _changeLanguage,
      ),
      body: Stack(
        children: [
          const WaveBackground(),
          BlocConsumer<SettingsBloc, SettingsState>(
            listener: (context, state) {
              if (state is SettingsError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(state.message)),
                );
              }
            },
            builder: (context, state) {
              if (state is SettingsLoaded) {
                return HomeContent(
                  settings: state.settings,
                  selectedDay: _selectedDay,
                  onDaySelected: (selectedDay, _) {
                    setState(() => _selectedDay = selectedDay);
                  },
                  translationService: _translationService,
                );
              } else if (state is SettingsSaving) {
                return HomeContent(
                  settings: state.settings,
                  selectedDay: _selectedDay,
                  onDaySelected: (selectedDay, _) {
                    setState(() => _selectedDay = selectedDay);
                  },
                  translationService: _translationService,
                );
              }
              return const Center(child: CircularProgressIndicator());
            },
          ),
        ],
      ),
    );
  }
}