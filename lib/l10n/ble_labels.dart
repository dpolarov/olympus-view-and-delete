import 'app_localizations.dart';

extension BleLabels on AppLocalizations {
  String wakeStage(String stage) => switch (stage) {
    'scan' => bleSearch,
    'warm' || 'rescan' || 'power' => bleWake,
    'connect' || 'auth' => bleConnect,
    'wifi' || 'settle' => bleStartWifi,
    _ => connecting,
  };

  String wakeFailure(String result) => switch (result) {
    'denied' || 'profile' => bleDenied,
    'skip' || 'connected' || 'accepted' => connectionFailed,
    'cancelled' => cannotConnect,
    _ => bleStandby,
  };
}
