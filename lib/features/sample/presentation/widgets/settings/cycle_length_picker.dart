import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/settings/settings_bloc.dart';
import '../../bloc/settings/settings_state.dart';

class CycleLengthPicker extends StatefulWidget {
  final int initialLength;
  final String currentLanguage;
  final Color primaryColor;
  final Function(int) onSave;

  const CycleLengthPicker({
    super.key,
    required this.initialLength,
    required this.currentLanguage,
    required this.primaryColor,
    required this.onSave,
  });

  @override
  State<CycleLengthPicker> createState() => _CycleLengthPickerState();
}

class _CycleLengthPickerState extends State<CycleLengthPicker> {
  late int _tempCycleLength;

  @override
  void initState() {
    super.initState();
    _tempCycleLength = widget.initialLength;
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.currentLanguage == 'uz'
        ? 'Sikl Davomiyligi'
        : 'Cycle Length';
    final saveButton = widget.currentLanguage == 'uz' ? 'Saqlash' : 'Save';
    final savedMessage = widget.currentLanguage == 'uz'
        ? 'Sikl davomiyligi saqlandi'
        : 'Cycle length saved';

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

          Slider(
            value: _tempCycleLength.toDouble(),
            min: 21,
            max: 45,
            divisions: 24,
            activeColor: widget.primaryColor,
            inactiveColor: widget.primaryColor.withOpacity(0.2),
            thumbColor: Colors.white,
            label: '$_tempCycleLength',
            onChanged: (value) {
              setState(() {
                _tempCycleLength = value.toInt();
              });
            },
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('21',
                    style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 12)),
                Text('45',
                    style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 12)),
              ],
            ),
          ),

          const SizedBox(height: 24),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF0F5),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFFFC0CB)),
            ),
            child: Center(
              child: Text(
                '$_tempCycleLength ${widget.currentLanguage == 'uz' ? 'kun' : 'days'}',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFE91E63),
                ),
              ),
            ),),
            const SizedBox(height: 24),

            BlocBuilder<SettingsBloc, SettingsState>(
              builder: (context, state) {
                return ElevatedButton(
                  onPressed: state is SettingsSaving
                      ? null
                      : () {
                    widget.onSave(_tempCycleLength);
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