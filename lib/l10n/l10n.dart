import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'app_localizations.dart';

extension LocalizedContext on BuildContext {
  AppLocalizations get l10n =>
      AppLocalizations.of(this) ?? lookupAppLocalizations(const Locale('en'));

  String get fileListReadFailed =>
      switch (Localizations.localeOf(this).languageCode) {
        'ru' => 'Не удалось прочитать список файлов. Проверьте карту памяти камеры и повторите попытку.',
        'uk' => 'Не вдалося прочитати список файлів. Перевірте карту пам’яті камери та повторіть спробу.',
        'de' => 'Dateiliste konnte nicht gelesen werden. Prüfen Sie die Speicherkarte und versuchen Sie es erneut.',
        'fr' => 'Impossible de lire la liste des fichiers. Vérifiez la carte mémoire et réessayez.',
        'pl' => 'Nie można odczytać listy plików. Sprawdź kartę pamięci aparatu i spróbuj ponownie.',
        'cs' => 'Seznam souborů nelze načíst. Zkontrolujte paměťovou kartu a zkuste to znovu.',
        'sk' => 'Zoznam súborov sa nepodarilo načítať. Skontrolujte pamäťovú kartu a skúste to znova.',
        'ja' => 'ファイル一覧を読み込めません。カメラのメモリーカードを確認して再試行してください。',
        'zh' => '无法读取文件列表。请检查相机的存储卡后重试。',
        _ => 'Could not read the file list. Check the camera memory card and retry.',
      };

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
