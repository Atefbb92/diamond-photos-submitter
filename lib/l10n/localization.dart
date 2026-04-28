import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle; // Pour charger les fichiers .arb

class AppLocalizations {
  static const LocalizationsDelegate<AppLocalizations> delegate =
  _AppLocalizationsDelegate();

  final Locale locale;
  Map<String, String>? _localizedStrings;

  AppLocalizations(this.locale);

  static Future<AppLocalizations> load(Locale locale) async {
    AppLocalizations localizations = AppLocalizations(locale);
    String jsonString = await rootBundle.loadString(
        'lib/l10n/intl_${locale.languageCode}.arb'); // Ajustez le chemin si nécessaire
    localizations._localizedStrings = Map.from(json.decode(jsonString));
    return localizations;
  }

  static AppLocalizations of(BuildContext context) {
    final AppLocalizations? localizations =
    Localizations.of<AppLocalizations>(context, AppLocalizations);
    assert(localizations != null,
    'No AppLocalizations found in context');
    return localizations!;
  }

  String translate(String key) {
    return _localizedStrings![key] ?? key; // Renvoie la clé si la traduction n'est pas trouvée
  }
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['en', 'fr', 'de'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) => AppLocalizations.load(locale);

  @override
  bool shouldReload(LocalizationsDelegate<AppLocalizations> old) => false;
}
