import 'dart:io';
import 'package:csv/csv.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/services/translation_service.dart';
import '../../../../core/widgets/wave_painter.dart';
import '../../domain/entities/symptom_entity.dart';
import '../bloc/symptom/symptom_bloc.dart';
import '../bloc/symptom/symptom_event.dart';
import '../bloc/symptom/symptom_state.dart';
import '../widgets/symptoms/notes_card.dart';
import '../widgets/symptoms/save_button.dart' show SaveButton;
import '../widgets/symptoms/spotting_card.dart';
import '../widgets/symptoms/symptom_card.dart';
import '../widgets/symptoms/temperature_card.dart' show TemperatureCard;

class LogSymptomsPage extends StatefulWidget {
  const LogSymptomsPage({super.key});

  @override
  State<LogSymptomsPage> createState() => _LogSymptomsPageState();
}

class _LogSymptomsPageState extends State<LogSymptomsPage> with TickerProviderStateMixin {
  final TextEditingController _bbtController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  String? _selectedSpotting;
  String? _selectedSymptom;
  bool _showSymptomOptions = false;
  bool _showSpottingOptions = false;
  List<String> symptoms = [];
  List<String> spottingOptions = [];
  late AnimationController _waveController;
  late Animation<double> _waveAnimation;
  late TranslationService _translationService;
  String _currentLanguage = 'uz';
  bool _isExporting = false;

  @override
  void initState() {
    super.initState();
    _translationService = TranslationService();
    _loadLanguage();
    _initializeWaveAnimation();
  }

  void _initializeWaveAnimation() {
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    _waveAnimation = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(
      parent: _waveController,
      curve: Curves.easeInOut,
    ));
  }

  Future<void> _loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _currentLanguage = prefs.getString('language') ?? 'uz';
      _loadSymptomsBasedOnLocale();
    });
    await _translationService.load(Locale(_currentLanguage));
  }

  void _loadSymptomsBasedOnLocale() {
    symptoms = _currentLanguage == 'uz'
        ? ['Bosh og\'rig\'i', 'Qorin og\'rig\'i', 'Isitma', 'Diareya', 'Hosilalar']
        : ['Headache', 'Abdominal pain', 'Fever', 'Diarrhea', 'Rashes'];

    spottingOptions = _currentLanguage == 'uz'
        ? ['Lekeli qon ketish yo\'q', 'Ortacha', 'Kuchli']
        : ['No spotting', 'Moderate', 'Heavy'];
  }

  @override
  void dispose() {
    _bbtController.dispose();
    _notesController.dispose();
    _waveController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final translations = {
      'title': _translationService.translate('log_symptoms'),
      'bbtLabel': _translationService.translate('basal_body_temperature'),
      'symptomLabel': _translationService.translate('symptoms'),
      'symptomHint': _translationService.translate('select_a_symptom'),
      'spottingLabel': _translationService.translate('spotting'),
      'spottingHint': _translationService.translate('select_spotting_level'),
      'notesLabel': _translationService.translate('additional_notes_optional'),
      'saveButton': _translationService.translate('save'),
      'savedMessage': _translationService.translate('symptoms_saved_successfully'),
      'bbtError': _translationService.translate('please_enter_basal_body_temperature'),
      'formatError': _translationService.translate('invalid_temperature_format'),
    };

    return Scaffold(
      extendBodyBehindAppBar: true,
      body: BlocConsumer<SymptomBloc, SymptomState>(
        listener: (context, state) => _handleBlocState(context, state, translations),
        builder: (context, state) {
          return Stack(
            children: [
              AnimatedBuilder(
                animation: _waveAnimation,
                builder: (context, child) {
                  return Positioned.fill(
                    child: CustomPaint(
                      painter: WavePainter(animationValue: _waveAnimation.value),
                    ),
                  );
                },
              ),
              Column(
                children: [
                  AppBar(
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                    centerTitle: true,
                    title: Text(
                      translations['title']!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 22,
                        shadows: [
                          Shadow(
                            blurRadius: 4,
                            color: Colors.black26,
                            offset: Offset(1, 1),
                          )
                        ],
                      ),
                    ),

                    actions: [
                      IconButton(
                        icon: const Icon(Icons.file_download, color: Colors.white),
                        onPressed: _exportToCsv,
                      ),
                    ],
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 20),
                          TemperatureCard(
                            controller: _bbtController,
                            label: translations['bbtLabel']!,
                          ),
                          const SizedBox(height: 16),
                          SymptomCard(
                            title: translations['symptomLabel']!,
                            hint: translations['symptomHint']!,
                            options: symptoms,
                            selectedSymptom: _selectedSymptom,
                            showOptions: _showSymptomOptions,
                            onToggle: () => setState(() {
                              _showSymptomOptions = !_showSymptomOptions;
                              _showSpottingOptions = false;
                            }),
                            onSelect: (symptom) => setState(() {
                              _selectedSymptom = symptom;
                              _showSymptomOptions = false;
                            }),
                          ),
                          const SizedBox(height: 16),
                          SpottingCard(
                            title: translations['spottingLabel']!,
                            hint: translations['spottingHint']!,
                            options: spottingOptions,
                            selectedSpotting: _selectedSpotting,
                            showOptions: _showSpottingOptions,
                            onToggle: () => setState(() {
                              _showSpottingOptions = !_showSpottingOptions;
                              _showSymptomOptions = false;
                            }),
                            onSelect: (spotting) => setState(() {
                              _selectedSpotting = spotting;
                              _showSpottingOptions = false;
                            }),
                          ),
                          const SizedBox(height: 16),
                          NotesCard(
                            controller: _notesController,
                            label: translations['notesLabel']!,
                          ),
                          const SizedBox(height: 30),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20),
                    child: SaveButton(
                      state: state,
                      text: translations['saveButton']!,
                      onPressed: () => _saveSymptoms(
                        translations['bbtError']!,
                        translations['formatError']!,
                        translations['savedMessage']!,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  void _handleBlocState(BuildContext context, SymptomState state, Map<String, String> translations) {
    if (state is SymptomLogged) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(translations['savedMessage']!),
          backgroundColor: const Color(0xFFE91E63),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      );
      setState(() {
        _bbtController.clear();
        _notesController.clear();
        _selectedSpotting = null;
      });
    } else if (state is SymptomError) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(state.message),
          backgroundColor: const Color(0xFFE91E63),
        ),
      );
    } else if (state is SymptomsLoaded && _isExporting) {
      _performExport(state.symptoms);
      setState(() => _isExporting = false);
    }
  }

  void _saveSymptoms(String bbtError, String formatError, String savedMessage) {
    if (_bbtController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(bbtError),
          backgroundColor: const Color(0xFFE91E63),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      );
      return;
    }

    if (double.tryParse(_bbtController.text) == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(formatError),
          backgroundColor: const Color(0xFFE91E63),
        ),
      );
      return;
    }

    final symptom = SymptomEntity(
      date: DateTime.now(),
      bbt: double.parse(_bbtController.text),
      cervicalMucus: _selectedSymptom ?? '',
      hasIntercourse: false,
      hasSpotting: _selectedSpotting != null &&
          (_selectedSpotting != 'Lekeli qon ketish yo\'q' && _selectedSpotting != 'No spotting'),
      notes: _notesController.text,
    );

    context.read<SymptomBloc>().add(LogSymptomEvent(symptom));
  }

  void _exportToCsv() {
    setState(() => _isExporting = true);
    context.read<SymptomBloc>().add(LoadSymptomsEvent(
      start: DateTime(1970),
      end: DateTime.now().add(const Duration(days: 1)),
    ));
  }

  Future<void> _performExport(List<SymptomEntity> symptoms) async {
    try {
      List<List<dynamic>> data = [
        ['Date', 'BBT', 'Cervical Mucus', 'Has Intercourse', 'Has Spotting', 'Notes'],
      ];

      for (var symptom in symptoms) {
        data.add([
          symptom.date.toIso8601String(),
          symptom.bbt,
          symptom.cervicalMucus,
          symptom.hasIntercourse,
          symptom.hasSpotting,
          symptom.notes ?? '',
        ]);
      }

      String csvString = const ListToCsvConverter().convert(data);

      final directory = await getApplicationDocumentsDirectory();
      final path = '${directory.path}/symptoms.csv';
      final file = File(path);
      await file.writeAsString(csvString);

      await Share.shareXFiles([XFile(path)], text: 'Exported symptoms CSV');
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Export failed: $e')),
      );
    }
  }
}