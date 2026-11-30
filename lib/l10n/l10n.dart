import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'app_localizations.dart';

extension LocalizedContext on BuildContext {
  AppLocalizations get l10n =>
      AppLocalizations.of(this) ?? lookupAppLocalizations(const Locale('en'));

  String downloadError(Object error) {
    if (error is PlatformException &&
        (error.code == 'camera_mismatch' ||
            error.code == 'camera_identity_unavailable')) {
      return l10n.originalCameraRequired;
    }
    return l10n.downloadRetry;
  }
}

class L10n {
  static const all = AppLocalizations.supportedLocales;
}

List<LocalizationsDelegate<dynamic>> get localizationsDelegates => const [
  AppLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
];
