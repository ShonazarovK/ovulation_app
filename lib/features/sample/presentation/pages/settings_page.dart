import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../app.dart';
import '../../../../main.dart';
import '../../domain/entities/user_settings.dart';
import '../bloc/settings/settings_bloc.dart';
import '../bloc/settings/settings_event.dart';
import '../bloc/settings/settings_state.dart';
import '../widgets/settings/cycle_length_picker.dart';
import '../widgets/settings/data_picker.dart';
import '../widgets/settings/notification_settings.dart';
import '../widgets/settings/period_length_picker.dart';
import '../widgets/settings/profile_clipper.dart';
import '../widgets/settings/settings_card.dart';


class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  DateTime _lastPeriodDate = DateTime.now();
  int _cycleLength = 28;
  int _periodLength = 4;
  bool _notificationsEnabled = true;
  TimeOfDay _notificationTime = const TimeOfDay(hour: 9, minute: 0);
  bool _isInitialized = false;
  String _currentLanguage = 'uz';

  final Color primaryColor = const Color(0xFFE91E63);
  final Color backgroundColor = const Color(0xFFF5F5F5);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInitialized) {
      _initializeFromBlocState();
      _isInitialized = true;
    }
  }

  void _initializeFromBlocState() async {
    final blocState = context.read<SettingsBloc>().state;
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _currentLanguage = prefs.getString('language') ?? 'uz';
    });

    if (blocState is SettingsLoaded) {
      _initFromState(blocState.settings);
    } else {
      if (blocState is! SettingsLoading) {
        context.read<SettingsBloc>().add(LoadSettingsEvent());
      }
    }
  }

  void _initFromState(UserSettings settings) {
    setState(() {
      _lastPeriodDate = settings.lastPeriodDate;
      _cycleLength = settings.cycleLength;
      _periodLength = settings.periodLength;
      _notificationsEnabled = settings.notificationsEnabled;
      _notificationTime = settings.notificationTime;
    });
  }

  Future<void> _changeLanguage(String langCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', langCode);

    final myAppState = context.findRootAncestorStateOfType<MyAppState>();
    if (myAppState != null) {
      myAppState.changeLanguage(langCode);
    }

    setState(() {
      _currentLanguage = langCode;
    });
  }

  @override
  Widget build(BuildContext context) {
    final languageName = _currentLanguage == 'uz' ? "O'zbekcha" : "English";

    return Scaffold(
      backgroundColor: backgroundColor,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200.0,
            floating: false,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              centerTitle: true,
              title: Text(
                _currentLanguage == 'uz' ? 'Sozlamalar' : 'Settings',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              background: ClipPath(
                clipper: ProfileClipper(),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        primaryColor.withOpacity(0.8),
                        primaryColor,
                      ],
                    ),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.settings,
                      size: 60,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),

          ),

          SliverList(
            delegate: SliverChildListDelegate([
              const SizedBox(height: 16),
              SettingCard(
                title: _currentLanguage == 'uz' ? 'Ilova tili' : 'App Language',
                value: languageName,
                icon: Icons.language,
                showArrow: true,
                primaryColor: primaryColor,
                onTap: () => _showLanguageDialog(context),
              ),
              const SizedBox(height: 12),
              SettingCard(
                title: _currentLanguage == 'uz' ? 'Oxirgi period sanasi' : 'Last period date',
                value: DateFormat('dd MMM yyyy').format(_lastPeriodDate),
                icon: Icons.calendar_today,
                showArrow: true,
                primaryColor: primaryColor,
                onTap: () => _showLastPeriodDatePicker(context),
              ),
              const SizedBox(height: 12),
              SettingCard(
                title: _currentLanguage == 'uz' ? 'Sikl davomiyligi' : 'Cycle length',
                value: '$_cycleLength ${_currentLanguage == 'uz' ? 'kun' : 'days'}',
                icon: Icons.cyclone,
                showArrow: true,
                primaryColor: primaryColor,
                onTap: () => _showCycleLengthPicker(context),
              ),
              const SizedBox(height: 12),
              SettingCard(
                title: _currentLanguage == 'uz' ? "Period davomiyligi" : "Period length",
                value: '$_periodLength ${_currentLanguage == 'uz' ? 'kun' : 'days'}',
                icon: Icons.bloodtype,
                showArrow: true,
                primaryColor: primaryColor,
                onTap: () => _showPeriodLengthPicker(context),
              ),
              const SizedBox(height: 12),
              SettingCard(
                title: _currentLanguage == 'uz' ? "Xabarnomalar" : "Notifications",
                icon: Icons.notifications,
                showArrow: true,
                primaryColor: primaryColor,
                onTap: () => _showNotificationSettings(context),
              ),
              const SizedBox(height: 24),
            ]),
          ),
        ],
      ),
    );
  }

  void _showLanguageDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_currentLanguage == 'uz' ? 'Tilni tanlang' : 'Select language'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text("O'zbekcha"),
              onTap: () {
                _changeLanguage('uz');
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('English'),
              onTap: () {
                _changeLanguage('en');
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showLastPeriodDatePicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return LastPeriodPicker(
          initialDate: _lastPeriodDate,
          currentLanguage: _currentLanguage,
          primaryColor: primaryColor,
          onSave: (newDate) {
            setState(() {
              _lastPeriodDate = newDate;
            });
            context.read<SettingsBloc>().add(UpdateLastPeriodDateEvent(newDate));
            context.read<SettingsBloc>().add(SaveSettingsEvent());
          },
        );
      },
    );
  }

  void _showCycleLengthPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return CycleLengthPicker(
          initialLength: _cycleLength,
          currentLanguage: _currentLanguage,
          primaryColor: primaryColor,
          onSave: (newLength) {
            setState(() {
              _cycleLength = newLength;
            });
            context.read<SettingsBloc>().add(UpdateCycleLengthEvent(newLength));
            context.read<SettingsBloc>().add(SaveSettingsEvent());
          },
        );
      },
    );
  }

  void _showPeriodLengthPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return PeriodLengthPicker(
          initialLength: _periodLength,
          currentLanguage: _currentLanguage,
          primaryColor: primaryColor,
          onSave: (newLength) {
            setState(() {
              _periodLength = newLength;
            });
            context.read<SettingsBloc>().add(UpdatePeriodLengthEvent(newLength));
            context.read<SettingsBloc>().add(SaveSettingsEvent());
          },
        );
      },
    );
  }

  void _showNotificationSettings(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return NotificationSettings(
          initialEnabled: _notificationsEnabled,
          initialTime: _notificationTime,
          currentLanguage: _currentLanguage,
          primaryColor: primaryColor,
          onSave: (enabled, time) {
            setState(() {
              _notificationsEnabled = enabled;
              _notificationTime = time;
            });
            context.read<SettingsBloc>().add(UpdateNotificationSettingsEvent(enabled, time));
            context.read<SettingsBloc>().add(SaveSettingsEvent());
          },
        );
      },
    );
  }
}