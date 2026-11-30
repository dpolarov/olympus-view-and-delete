import 'dart:async';

import 'package:flutter/material.dart';

import '../constants.dart';
import '../services/background_download_service.dart';
import '../services/preview_download_queue.dart';
import '../theme/olympus_theme.dart';

/// Compact file-count progress indicator shared by preview and the home screen.
class PreviewDownloadProgress extends StatefulWidget {
  const PreviewDownloadProgress({super.key, this.queue});

  final PreviewDownloadQueue? queue;

  @override
  State<PreviewDownloadProgress> createState() => _PreviewDownloadProgressState();
}

class _PreviewDownloadProgressState extends State<PreviewDownloadProgress> {
  Timer? _timer;
  Map<String, dynamic> _native = {};

  @override
  void initState() {
    super.initState();
    if (widget.queue == null && BackgroundDownloadService.isSupported) {
      unawaited(_poll());
      _timer = Timer.periodic(const Duration(seconds: 1), (_) => unawaited(_poll()));
    }
  }

  Future<void> _poll() async {
    try {
      final status = await BackgroundDownloadService.status();
      if (mounted) setState(() => _native = status);
    } catch (_) {
      // Native channel is unavailable in some test embeddings.
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final downloads = widget.queue ?? PreviewDownloadQueue.instance;
    return ListenableBuilder(
      listenable: downloads,
      builder: (context, _) {
        final nativeRunning = _native['running'] == true;
        final recoverable = _native['recoverable'] == true;
        if (!downloads.isBusy && !nativeRunning && !recoverable) return const SizedBox.shrink();

        final language = Localizations.localeOf(context).languageCode;
        final done = (nativeRunning || recoverable) ? (_native['done'] as int? ?? 0) : downloads.finishedCount;
        final total = (nativeRunning || recoverable) ? (_native['total'] as int? ?? 0) : downloads.totalCount;
        final remaining = (nativeRunning || recoverable) ? total - done : downloads.queuedCount;
        final failed = nativeRunning ? (_native['failed'] as int? ?? 0) : downloads.failedCount;
        final title = switch (language) {
          'ru' => 'Загрузка: $done из $total · осталось $remaining',
          'uk' => 'Завантаження: $done із $total · залишилось $remaining',
          _ => 'Downloads: $done of $total · $remaining remaining',
        };
        final errorText = switch (language) {
          'ru' => 'Ошибок: $failed',
          'uk' => 'Помилок: $failed',
          _ => 'Failed: $failed',
        };
        final filename = nativeRunning ? _native['filename'] as String? : downloads.activeFilename;
        final current = switch (language) {
          'ru' => 'Сейчас: $filename',
          'uk' => 'Зараз: $filename',
          _ => 'Now: $filename',
        };

        return Container(
          decoration: const BoxDecoration(
            color: OlympusPalette.card,
            border: Border(
              top: BorderSide(color: OlympusPalette.border, width: 0.7),
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: OlympusPalette.text,
                        fontSize: 12,
                        fontWeight: FontWeight.w500),
                    ),
                  ),
                  if (failed > 0)
                    Text(
                      errorText,
                      style: const TextStyle(color: kErrorColor, fontSize: 12),
                    ),
                ],
              ),
              if (nativeRunning || recoverable)
                Wrap(
                  spacing: 8,
                  children: [
                    if (recoverable)
                      TextButton(
                        onPressed: () async {
                          try {
                            await BackgroundDownloadService.resumeQueue();
                            await _poll();
                          } catch (_) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Could not resume downloads')),
                              );
                            }
                          }
                        },
                        child: const Text('Resume downloads'),
                      ),
                    TextButton(
                      onPressed: () async {
                        await BackgroundDownloadService.cancelQueue();
                        await _poll();
                      },
                      child: const Text('Cancel downloads'),
                    ),
                  ],
                ),
              const SizedBox(height: 6),
              LinearProgressIndicator(
                value: total > 0 ? done / total : 0,
                minHeight: 4,
                backgroundColor: kBorderColor,
                valueColor: const AlwaysStoppedAnimation<Color>(kPrimaryColor),
              ),
              if (filename != null) ...[
                const SizedBox(height: 4),
                Text(
                  current,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: OlympusPalette.secondaryText, fontSize: 11),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
