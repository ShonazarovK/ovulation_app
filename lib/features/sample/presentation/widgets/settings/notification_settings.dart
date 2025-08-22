import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/settings/settings_bloc.dart';
import '../../bloc/settings/settings_state.dart';

import '../../bloc/settings/settings_bloc.dart';
import '../../bloc/settings/settings_state.dart';

class NotificationSettings extends StatefulWidget {
  final bool initialEnabled;
  final TimeOfDay initialTime;
  final String currentLanguage;
  final Color primaryColor;
  final Function(bool, TimeOfDay) onSave;

  const NotificationSettings({
    super.key,
    required this.initialEnabled,
    required this.initialTime,
    required this.currentLanguage,
    required this.primaryColor,
    required this.onSave,
  });

  @override
  State<NotificationSettings> createState() => _NotificationSettingsState();
}

class _NotificationSettingsState extends State<NotificationSettings> {
  late bool _tempNotificationsEnabled;
  late TimeOfDay _tempNotificationTime;

  @override
  void initState() {
    super.initState();
    _tempNotificationsEnabled = widget.initialEnabled;
    _tempNotificationTime = widget.initialTime;
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.currentLanguage == 'uz'
        ? 'Xabarnoma Sozlamalari'
        : 'Notification Settings';
    final saveButton = widget.currentLanguage == 'uz' ? 'Saqlash' : 'Save';
    final savedMessage = widget.currentLanguage == 'uz'
        ? 'Xabarnoma sozlamalari saqlandi'
        : 'Notification settings saved';
    final notificationsTitle = widget.currentLanguage == 'uz'
        ? 'Xabarnomalarni yoqish'
        : 'Enable notifications';
    final timeTitle = widget.currentLanguage == 'uz'
        ? 'Xabarnoma vaqti'
        : 'Notification time';

    return StatefulBuilder(
      builder: (context, setState) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: widget.primaryColor,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              SwitchListTile(
                title: Text(
                  notificationsTitle,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                activeColor: widget.primaryColor,
                inactiveTrackColor: Colors.grey[300],
                value: _tempNotificationsEnabled,
                onChanged: (value) {
                  setState(() {
                    _tempNotificationsEnabled = value;
                  });
                },
              ),

              if (_tempNotificationsEnabled) ...[
                const SizedBox(height: 16),

                ListTile(
                  title: Text(
                    timeTitle,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  subtitle: Text(
                    _tempNotificationTime.format(context),
                    style: const TextStyle(fontSize: 16),
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                  onTap: () async {
                    final time = await showTimePicker(
                      context: context,
                      initialTime: _tempNotificationTime,
                      builder: (context, child) {
                        return Theme(
                          data: Theme.of(context).copyWith(
                            colorScheme: const ColorScheme.light(
                              primary: Color(0xFFE91E63),
                              onPrimary: Colors.white,
                              onSurface: Colors.black,
                            ),
                            textButtonTheme: TextButtonThemeData(
                              style: TextButton.styleFrom(
                                foregroundColor: const Color(0xFFE91E63),
                              ),
                            ),
                          ),
                          child: child!,
                        );
                      },
                    );
                    if (time != null) {
                      setState(() {
                        _tempNotificationTime = time;
                      });
                    }
                  },
                ),
              ],

              const SizedBox(height: 24),

              BlocBuilder<SettingsBloc, SettingsState>(
                builder: (context, state) {
                  return ElevatedButton(
                    onPressed: state is SettingsSaving
                        ? null
                        : () {
                      widget.onSave(_tempNotificationsEnabled, _tempNotificationTime);
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(savedMessage),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: widget.primaryColor,
                    ),
                    child: state is SettingsSaving
                        ? const CircularProgressIndicator(color: Colors.white)
                        : Text(
                      saveButton,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}