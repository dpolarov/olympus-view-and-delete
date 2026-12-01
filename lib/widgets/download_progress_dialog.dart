import 'package:flutter/material.dart';

import '../constants.dart';
import '../l10n/l10n.dart';
import '../services/app_logger.dart';
import '../services/camera_api.dart';
import '../services/download_history.dart';
import '../theme/olympus_theme.dart';

class DownloadProgressDialog extends StatefulWidget {
  final CameraApi api;
  final List<CameraFile> files;
  final String saveDirPath;

  const DownloadProgressDialog({
    super.key,
    required this.api,
    required this.files,
    required this.saveDirPath,
  });

  @override
  State<DownloadProgressDialog> createState() => _DownloadProgressDialogState();
}

class _DownloadProgressDialogState extends State<DownloadProgressDialog> {
  int _done = 0;
  int _total = 0;
  String _currentFile = '';

  @override
  void initState() {
    super.initState();
    _total = widget.files.length;
    _startDownload();
  }

  Future<void> _startDownload() async {
    ({int success, int failed, List<String> savedPaths})? result;
    try {
      result = await widget.api.downloadFiles(
        widget.files,
        widget.saveDirPath,
        onFileSaved: (file, _) => DownloadHistory.mark(file.downloadHistoryKey),
        onProgress: (done, total, filename) {
          if (mounted) {
            setState(() {
              _done = done;
              _total = total;
              _currentFile = filename;
            });
          }
        },
      );
    } catch (e, st) {
      AppLogger.warning(
        'batch download failed',
        name: 'download_dialog',
        error: e,
        stackTrace: st,
      );
      // result stays null, dialog pops in finally. Caller shows a generic
      // snackbar when result is null.
    } finally {
      if (mounted) {
        Navigator.of(context).pop(result);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = _total > 0 ? _done / _total : 0.0;

    return AlertDialog(
      backgroundColor: kBackgroundColor,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          SizedBox(
            width: 60,
            height: 60,
            child: CircularProgressIndicator(
              value: progress,
              strokeWidth: 4,
              color: kPrimaryColor,
              backgroundColor: OlympusPalette.raised,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            context.l10n.downloading,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            '$_done / $_total',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: OlympusPalette.success,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _currentFile,
            style: TextStyle(fontSize: 13, color: Colors.grey[500]),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
