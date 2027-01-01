import 'package:shared_preferences/shared_preferences.dart';

import 'camera_api.dart';
import 'file_type_filter.dart';

/// File identities stay independent even when two originals share a tile.
class GalleryLibrary {
  static const _key = 'gallery_stars_v2';
  final stars = <String>{};
  final pairs = <String, CameraFile>{};
  Set<String> shared = {};
  bool favoritesOnly = false;
  bool shareOnly = false;
  bool group = true;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    stars
      ..clear()
      ..addAll(prefs.getStringList(_key) ?? []);
    group = prefs.getBool('gallery_pairs') ?? true;
  }

  Future<void> toggleGrouping() async {
    final prefs = await SharedPreferences.getInstance();
    group = !group;
    await prefs.setBool('gallery_pairs', group);
  }

  String _stem(CameraFile f) =>
      '${f.source?.prefix ?? ''}${f.directory}/${f.filename.split('.').first.toUpperCase()}';

  void index(List<CameraFile> files) {
    pairs.clear();
    final byStem = <String, List<CameraFile>>{};
    for (final f in files) {
      if (!isJpgCameraFile(f.filename) && !isRawCameraFile(f.filename)) continue;
      if (f.filename.split('.').length != 2) continue;
      (byStem[_stem(f)] ??= []).add(f);
    }
    for (final group in byStem.values) {
      if (group.length != 2 ||
          isRawCameraFile(group.first.filename) ==
              isRawCameraFile(group.last.filename)) continue;
      pairs[group.first.fullPath] = group.last;
      pairs[group.last.fullPath] = group.first;
    }
  }

  bool starred(CameraFile f) => stars.contains(f.downloadHistoryKey) ||
      stars.contains(pairs[f.fullPath]?.downloadHistoryKey);

  Future<void> toggleStar(CameraFile file) async {
    final prefs = await SharedPreferences.getInstance();
    final remove = starred(file);
    final pair = pairs[file.fullPath];
    for (final f in [file, ?pair]) {
      if (remove) {
        stars.remove(f.downloadHistoryKey);
      } else {
        stars.add(f.downloadHistoryKey);
      }
    }
    await prefs.setStringList(_key, stars.toList());
  }

  bool visible(CameraFile f, FileTypeFilter type) {
    if (favoritesOnly && !starred(f)) return false;
    if (shareOnly && !shared.contains(f.fullPath)) return false;
    if (!fileMatchesTypeFilter(f.filename, type)) return false;
    return !(type == FileTypeFilter.both && group && !shareOnly &&
        pairs.containsKey(f.fullPath) && isRawCameraFile(f.filename));
  }

  CameraFile? rawFor(CameraFile file) {
    if (isRawCameraFile(file.filename)) return file;
    final pair = pairs[file.fullPath];
    return pair != null && isRawCameraFile(pair.filename) ? pair : null;
  }

  List<CameraFile> expand(List<CameraFile> selection, FileTypeFilter choice) {
    final files = <String, CameraFile>{};
    for (final file in selection) {
      final pair = pairs[file.fullPath];
      for (final f in [file, ?pair]) {
        if (pair == null || fileMatchesTypeFilter(f.filename, choice)) {
          files[f.fullPath] = f;
        }
      }
    }
    return files.values.toList();
  }
}
