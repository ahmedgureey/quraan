import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

/// Flutter ships no Somali (`so`) Widgets/Material/Cupertino localizations
/// (verified against Flutter 3.47.7, risk R-03). Without these delegates the
/// framework widgets would fail to localize when the app locale is `so`.
///
/// They provide English framework strings (tooltips, dialog buttons, etc.) and
/// left-to-right direction for Somali. App strings are still Somali via
/// AppLocalizations. Replace with real Somali framework strings if needed.
const List<LocalizationsDelegate<Object>> somaliFallbackDelegates = [
  _SomaliWidgetsDelegate(),
  _SomaliMaterialDelegate(),
  _SomaliCupertinoDelegate(),
];

const Locale _english = Locale('en');

bool _isSomali(Locale locale) => locale.languageCode == 'so';

class _SomaliWidgetsDelegate
    extends LocalizationsDelegate<WidgetsLocalizations> {
  const _SomaliWidgetsDelegate();

  @override
  bool isSupported(Locale locale) => _isSomali(locale);

  @override
  Future<WidgetsLocalizations> load(Locale locale) =>
      GlobalWidgetsLocalizations.delegate.load(_english);

  @override
  bool shouldReload(_SomaliWidgetsDelegate old) => false;
}

class _SomaliMaterialDelegate
    extends LocalizationsDelegate<MaterialLocalizations> {
  const _SomaliMaterialDelegate();

  @override
  bool isSupported(Locale locale) => _isSomali(locale);

  @override
  Future<MaterialLocalizations> load(Locale locale) =>
      GlobalMaterialLocalizations.delegate.load(_english);

  @override
  bool shouldReload(_SomaliMaterialDelegate old) => false;
}

class _SomaliCupertinoDelegate
    extends LocalizationsDelegate<CupertinoLocalizations> {
  const _SomaliCupertinoDelegate();

  @override
  bool isSupported(Locale locale) => _isSomali(locale);

  @override
  Future<CupertinoLocalizations> load(Locale locale) =>
      GlobalCupertinoLocalizations.delegate.load(_english);

  @override
  bool shouldReload(_SomaliCupertinoDelegate old) => false;
}
