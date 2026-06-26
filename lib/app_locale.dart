import 'package:flutter/material.dart';

/// App-wide locale (synced from Profile / Firestore where applicable).
final ValueNotifier<Locale> pathifyLocale = ValueNotifier(const Locale('en'));

Locale pathifyResolveLocale(Locale? locale, Iterable<Locale> supported) {
  if (locale != null) {
    for (final l in supported) {
      if (l.languageCode == locale.languageCode) {
        return Locale(locale.languageCode);
      }
    }
  }
  return supported.first;
}
