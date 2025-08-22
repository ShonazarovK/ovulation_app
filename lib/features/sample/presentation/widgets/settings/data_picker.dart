import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../bloc/settings/settings_bloc.dart';
import '../../bloc/settings/settings_state.dart';

class LastPeriodPicker extends StatefulWidget {
  final DateTime initialDate;
  final String currentLanguage;
  final Color primaryColor;
  final Function(DateTime) onSave;

  const LastPeriodPicker({
    super.key,
    required this.initialDate,
    required this.currentLanguage,
    required this.primaryColor,
    required this.onSave,
  });

  @override
  State<LastPeriodPicker> createState() => _LastPeriodPickerState();
}

class _LastPeriodPickerState extends State<LastPeriodPicker> {
  late DateTime _tempDate;

  @override
  void initState() {
    super.initState();
    _tempDate = widget.initialDate;
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.currentLanguage == 'uz'
        ? 'Oxirgi Period Sanasi'
        : 'Last Period Date';
    final selectButton = widget.currentLanguage == 'uz'
        ? 'Sana Tanlash'
        : 'Select Date';
    final saveButton = widget.currentLanguage == 'uz' ? 'Saqlash' : 'Save';
    final savedMessage = widget.currentLanguage == 'uz'
        ? 'Sana muvaffaqiyatli saqlandi'
        : 'Date saved successfully';
    final selectedDateText = widget.currentLanguage == 'uz'
        ? 'Tanlangan sana:'
        : 'Selected date:';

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
              const SizedBox(height: 16),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF0F5),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFFC0CB)),
                ),
                child: Column(
                  children: [
                    Text(
                      selectedDateText,
                      style: const TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      DateFormat('dd MMM yyyy').format(_tempDate),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFE91E63),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              ElevatedButton.icon(
                onPressed: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: _tempDate,
                    firstDate: DateTime.now().subtract(const Duration(days: 365)),
                    lastDate: DateTime.now(),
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

                  if (date != null) {
                    setState(() {
                      _tempDate = DateTime(date.year, date.month, date.day);
                    });
                  }
                },
                icon: const Icon(Icons.calendar_today),
                label: Text(selectButton),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: const Color(0xFFE91E63),
                  foregroundColor: Colors.white,
                ),
              ),
              const SizedBox(height: 16),

              BlocBuilder<SettingsBloc, SettingsState>(
                builder: (context, state) {
                  return ElevatedButton(
                    onPressed: state is SettingsSaving
                        ? null
                        : () {
                      widget.onSave(_tempDate);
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