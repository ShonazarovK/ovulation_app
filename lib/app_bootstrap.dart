import 'package:flutter/material.dart';
import 'package:flutter_phoenix/flutter_phoenix.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';

import 'app.dart';
import 'core/utils/symptom_model_adapter.dart';
import 'core/utils/time_of_day_adapter.dart';
import 'error_app.dart';
import 'features/sample/data/models/user_settings_model.dart';
import 'hive_service.dart';
import 'injection.dart';

Future<void> bootstrapApp() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    try {
      await Hive.close();
    } catch (e) {
      print("Hive reset error: $e");
    }

    final appDir = await getApplicationDocumentsDirectory();
    Hive.init(appDir.path);

    Hive.registerAdapter(TimeOfDayAdapter());
    Hive.registerAdapter(UserSettingsModelAdapter());
    Hive.registerAdapter(SymptomModelAdapter());

    await HiveService.openBoxes();
    await configureDependencies();

    runApp(
      Phoenix(
        child: const MyApp(),
      ),
    );
  } catch (e) {
    print("App initialization error: $e");
    runApp(const ErrorApp());
  }
}