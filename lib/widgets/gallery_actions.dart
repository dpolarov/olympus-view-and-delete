import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../services/camera_api.dart';
import '../services/file_type_filter.dart';
import '../services/gallery_library.dart';

Future<List<CameraFile>?> chooseOriginals(
  BuildContext context,
  GalleryLibrary library,
  List<CameraFile> files,
) async {
  final choice = await showDialog<FileTypeFilter>(
    context: context,
    builder: (ctx) => SimpleDialog(
      title: Text(ctx.l10n.downloadFiles),
      children: [
        for (final type in [FileTypeFilter.jpg, FileTypeFilter.raw, FileTypeFilter.both])
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, type),
            child: Text(switch (type) {
              FileTypeFilter.jpg => ctx.l10n.jpgOnly,
              FileTypeFilter.raw => ctx.l10n.rawOnly,
              FileTypeFilter.both => 'RAW + JPEG',
            }),
          ),
      ],
    ),
  );
  return choice == null ? null : library.expand(files, choice);
}

Future<void> showCameraTools(BuildContext context, CameraApi api) {
  final source = api.source;
  final commands = source?.commands;
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(ctx.l10n.cameraTools),
      content: SingleChildScrollView(
        child: SelectableText([
          'Wi-Fi · ${source?.mode ?? '—'}   SD ${source?.slot ?? '—'}',
          'ID · ${source?.identified == true ? '✓' : '?'}',
          '',
          for (final name in [
            'exec_erase', 'get_rsvimglist', 'get_playtargetslot',
            'set_playtargetslot', 'get_movfileinfo', 'get_exif', 'set_timeout',
          ])
            '${commands == null ? '?' : commands.contains(name) ? '✓' : '–'}  $name',
          '',
          api.lastOperation,
        ].join('\n')),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: Text(MaterialLocalizations.of(ctx).closeButtonLabel),
        ),
      ],
    ),
  );
}

Future<void> showFileDetails(
  BuildContext context,
  CameraApi api,
  CameraFile file,
  GalleryLibrary library,
) {
  final pair = library.pairs[file.fullPath];
  final extra = isVideoCameraFile(file.filename) &&
      file.source?.commands?.contains('get_movfileinfo') == true
      ? api.movieInfo(file)
      : null;
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    useSafeArea: true,
    builder: (ctx) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 0, 22, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(ctx.l10n.fileDetails, style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: 12),
            SelectableText([
              file.fullPath,
              '${file.sizeHuman}  ·  ${file.size} B',
              file.date.toIso8601String().replaceFirst('T', ' ').split('.').first,
              if (file.source?.slot case final int slot) 'SD $slot',
              if (file.isProtected) '🔒 ${ctx.l10n.lockedShots}',
              if (library.starred(file)) '★ ${ctx.l10n.favoriteShots}',
              if (library.shared.contains(file.fullPath)) 'Share Order',
              if (pair != null) '+ ${pair.filename} · ${pair.sizeHuman}',
            ].join('\n')),
            if (extra != null)
              FutureBuilder<Map<String, String>>(
                future: extra,
                builder: (_, snapshot) => Text(
                  snapshot.data?.entries.map((e) => '${e.key} · ${e.value}').join('\n') ?? '…',
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

String eraseWarnings(BuildContext context, List<CameraFile> files, Set<String> history) {
  final count = files.where((f) => !history.contains(f.downloadHistoryKey)).length;
  final slot = files.first.source?.slot;
  return [
    if (slot != null) '\nSD $slot',
    if (count > 0) '\n⚠ ${context.l10n.missingCopy} · $count',
  ].join();
}
