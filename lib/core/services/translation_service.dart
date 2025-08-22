import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';

class TranslationService {
  Map<String, dynamic> _localizedStrings = {};

  Future<void> load(Locale locale) async {
    String jsonString = await rootBundle.loadString('assets/lang/${locale.languageCode}.json');
    _localizedStrings = json.decode(jsonString);
  }

  String translate(String key) => _localizedStrings[key] ?? key;

  static const List<Locale> supportedLocales = [
    Locale('uz', 'UZ'),
    Locale('en', 'US'),
  ];
}