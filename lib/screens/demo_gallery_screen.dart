import 'package:flutter/material.dart';

import '../l10n/l10n.dart';

/// Offline simulation. This route never receives a CameraApi, file saver,
/// download service, or connection history.
class DemoGalleryScreen extends StatefulWidget {
  const DemoGalleryScreen({super.key});

  @override
  State<DemoGalleryScreen> createState() => _DemoGalleryScreenState();
}

class _DemoGalleryScreenState extends State<DemoGalleryScreen> {
  final _files = <int>[1, 2, 3, 4, 5, 6];
  final _selected = <int>{};
  final _downloaded = <int>{};

  bool _grid = true;
  String _type = 'both';
  int? _day;

  bool _raw(int id) => id.isEven;
  int _date(int id) => (id - 1) ~/ 2 + 1;
  String _filename(int id) => 'DEMO_000$id.${_raw(id) ? 'ORF' : 'JPG'}';

  List<int> get _visible => _files.where((id) =>
      (_type == 'both' || (_type == 'raw') == _raw(id)) &&
      (_day == null || _date(id) == _day)).toList();

  void _filter(String type, int? day) => setState(() {
    _type = type;
    _day = day;
    _selected.retainAll(_visible);
  });

  void _toggle(int id) => setState(() {
    if (!_selected.remove(id)) _selected.add(id);
  });

  void _download() {
    setState(() {
      _downloaded.addAll(_selected);
      _selected.clear();
    });
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.l10n.demoDownloadComplete)));
  }

  Future<void> _delete() async {
    final ids = Set<int>.of(_selected);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.demoDeleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.deleteTooltip),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    setState(() {
      _files.removeWhere(ids.contains);
      _selected.removeAll(ids);
      _downloaded.removeAll(ids);
    });
  }

  Widget _sample(int id) => ColoredBox(
    color: Theme.of(context).colorScheme.surfaceContainerHighest,
    child: Center(
      child: Icon(
        [Icons.landscape, Icons.wb_sunny, Icons.forest][id % 3],
        size: 48,
      ),
    ),
  );

  void _preview(int id) {
    final ids = _visible;
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => _DemoPreview(
          ids: ids,
          initialIndex: ids.indexOf(id),
          filename: _filename,
          sample: _sample,
        ),
      ),
    );
  }

  Widget _tile(int id) => Card(
    clipBehavior: Clip.antiAlias,
    child: _grid
        ? Column(
            children: [
              Expanded(
                child: InkWell(onTap: () => _preview(id), child: _sample(id)),
              ),
              CheckboxListTile(
                dense: true,
                value: _selected.contains(id),
                onChanged: (_) => _toggle(id),
                title: Text(_filename(id)),
                secondary: _downloaded.contains(id)
                    ? const Icon(Icons.check_circle) : null,
              ),
            ],
          )
        : ListTile(
            leading: SizedBox(width: 56, height: 48, child: _sample(id)),
            title: Text(_filename(id)),
            subtitle: Text('2026-12-0${_date(id)}'),
            onTap: () => _preview(id),
            trailing: Checkbox(
              value: _selected.contains(id),
              onChanged: (_) => _toggle(id),
            ),
            selected: _downloaded.contains(id),
          ),
  );

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.demoMode),
        actions: [
          IconButton(
            tooltip: context.l10n.downloadTooltip,
            onPressed: _selected.isEmpty ? null : _download,
            icon: const Icon(Icons.download),
          ),
          IconButton(
            tooltip: context.l10n.deleteTooltip,
            onPressed: _selected.isEmpty ? null : _delete,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(context.l10n.demoExplanation),
          ),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            children: [
              IconButton(
                tooltip: _grid ? context.l10n.listView : context.l10n.gridView,
                onPressed: () => setState(() => _grid = !_grid),
                icon: Icon(_grid ? Icons.view_list : Icons.grid_view),
              ),
              PopupMenuButton<String>(
                tooltip: context.l10n.showRaw,
                initialValue: _type,
                onSelected: (value) => _filter(value, _day),
                itemBuilder: (_) => [
                  PopupMenuItem(value: 'both', child: Text(context.l10n.showRaw)),
                  PopupMenuItem(value: 'jpg', child: Text(context.l10n.jpgOnly)),
                  PopupMenuItem(value: 'raw', child: Text(context.l10n.rawOnly)),
                ],
                child: const Padding(
                  padding: EdgeInsets.all(12),
                  child: Icon(Icons.filter_alt_outlined),
                ),
              ),
              PopupMenuButton<int>(
                tooltip: context.l10n.filterByDate,
                initialValue: _day ?? 0,
                onSelected: (value) => _filter(_type, value == 0 ? null : value),
                itemBuilder: (_) => [
                  PopupMenuItem(value: 0, child: Text(context.l10n.allDates)),
                  for (final day in [1, 2, 3])
                    PopupMenuItem(value: day, child: Text('2026-12-0$day')),
                ],
                child: const Padding(
                  padding: EdgeInsets.all(12),
                  child: Icon(Icons.calendar_today),
                ),
              ),
            ],
          ),
          Expanded(
            child: _visible.isEmpty
                ? Center(child: Text(context.l10n.noFilesFound))
                : _grid
                    ? GridView.builder(
                        padding: const EdgeInsets.all(12),
                        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 220,
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                          childAspectRatio: 0.9 / textScale,
                        ),
                        itemCount: _visible.length,
                        itemBuilder: (_, index) => _tile(_visible[index]),
                      )
                    : ListView.builder(
                        itemCount: _visible.length,
                        itemBuilder: (_, index) => _tile(_visible[index]),
                      ),
          ),
        ],
      ),
    );
  }
}

class _DemoPreview extends StatefulWidget {
  const _DemoPreview({
    required this.ids,
    required this.initialIndex,
    required this.filename,
    required this.sample,
  });

  final List<int> ids;
  final int initialIndex;
  final String Function(int) filename;
  final Widget Function(int) sample;

  @override
  State<_DemoPreview> createState() => _DemoPreviewState();
}

class _DemoPreviewState extends State<_DemoPreview> {
  late final _controller = PageController(initialPage: widget.initialIndex);
  late int _index = widget.initialIndex;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.filename(widget.ids[_index]))),
    body: PageView.builder(
      controller: _controller,
      itemCount: widget.ids.length,
      onPageChanged: (index) => setState(() => _index = index),
      itemBuilder: (_, index) => Center(
        child: AspectRatio(
          aspectRatio: 4 / 3,
          child: widget.sample(widget.ids[index]),
        ),
      ),
    ),
  );
}
