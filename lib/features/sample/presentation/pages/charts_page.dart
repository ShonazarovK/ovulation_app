import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/services/translation_service.dart';
import '../../../../injection.dart';
import '../../data/models/user_settings_model.dart';
import '../../domain/entities/user_settings.dart';
import '../bloc/chart/chart_bloc.dart';
import '../bloc/chart/chart_event.dart';
import '../bloc/chart/chart_state.dart';
import '../widgets/chart/chart_app_bar.dart';
import '../widgets/chart/chart_tab.dart';
import '../widgets/chart/heatmap_tab.dart';


class ChartPage extends StatefulWidget {
  const ChartPage({super.key});

  @override
  State<ChartPage> createState() => _ChartPageState();
}

class _ChartPageState extends State<ChartPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late DateTime _startDate;
  late DateTime _endDate;
  late TranslationService _translationService;
  bool _isLanguageLoaded = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _startDate = DateTime.now().subtract(const Duration(days: 30));
    _endDate = DateTime.now().add(const Duration(days: 1));
    _translationService = TranslationService();
    _loadLanguage();
  }

  Future<void> _loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final langCode = prefs.getString('language') ?? 'uz';
    await _translationService.load(Locale(langCode));
    if (mounted) {
      setState(() {
        _isLanguageLoaded = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isLanguageLoaded) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final title = _translationService.translate('cycle_analysis');

    return BlocProvider(
      create: (context) => getIt<ChartBloc>()
        ..add(LoadChartData(startDate: _startDate, endDate: _endDate)),
        child: Scaffold(
          backgroundColor: const Color(0xFFF8F9FC),
          appBar: ChartAppBar(
            title: title,
            tabController: _tabController,
            translationService: _translationService,
          ),
          body: SafeArea( // faqat body ni qoplaydi
            child: BlocConsumer<ChartBloc, ChartState>(
              listener: (context, state) {
                if (state is ChartError) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(state.message)),
                  );
                }
              },
            builder: (context, state) {
              if (state is ChartLoading) {
                return const Center(child: CircularProgressIndicator());
              } else if (state is ChartError) {
                return Center(child: Text(state.message));
              } else if (state is ChartLoaded) {
                final noPeriodError = _translationService.translate('no_period_data');

                UserSettings? settings;
                if (state.settings is UserSettingsModel) {
                  settings = _convertModelToEntity(state.settings as UserSettingsModel);
                } else if (state.settings is UserSettings) {
                  settings = state.settings as UserSettings;
                }

                if (settings?.lastPeriodDate == null) {
                  return Center(child: Text(noPeriodError));
                }

                return TabBarView(
                  controller: _tabController,
                  children: [
                    ChartTab(
                      symptoms: state.symptoms,
                      settings: settings!,
                      translationService: _translationService,
                    ),
                    HeatmapTab(symptoms: state.symptoms),
                  ],
                );
              }
              return Center(child: Text(_translationService.translate('loading_data')));
            },
          ),
        ),

    ));
  }

  UserSettings _convertModelToEntity(UserSettingsModel model) {
    return UserSettings(
      lastPeriodDate: model.lastPeriodDate,
      cycleLength: model.cycleLength,
      periodLength: model.periodLength,
      notificationsEnabled: model.notificationsEnabled,
      notificationTime: model.notificationTime,
      fertileDays: model.fertileDays,
      ovulationDate: model.ovulationDate,
      locale: model.locale,
    );
  }
}