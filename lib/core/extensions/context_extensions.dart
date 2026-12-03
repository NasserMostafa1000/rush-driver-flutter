import 'package:flutter/material.dart';

import '../localization/generated/app_localizations.dart';

extension BuildContextX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  /// Resolve l10n from an explicit locale (avoids stale Localizations race).
  AppLocalizations l10nFor(Locale locale) => lookupAppLocalizations(locale);

  ThemeData get theme => Theme.of(this);

  TextTheme get textTheme => theme.textTheme;

  ColorScheme get colors => theme.colorScheme;

  ColorScheme get colorScheme => theme.colorScheme;

  MediaQueryData get mq => MediaQuery.of(this);

  bool get isRtl => Directionality.of(this) == TextDirection.rtl;
}
