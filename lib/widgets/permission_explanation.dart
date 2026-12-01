import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../l10n/l10n.dart';

Future<void> explainPermission(BuildContext context) async {
  if ((await Permission.nearbyWifiDevices.status).isGranted ||
      !context.mounted) {
    return;
  }
  final accepted = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(context.l10n.permissionTitle),
      content: Text(context.l10n.nearbyExplanation),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(context.l10n.continueAction),
        ),
      ],
    ),
  );
  if (accepted != true) throw StateError('permission_denied');
}
