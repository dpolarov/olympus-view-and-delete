import 'package:flutter/material.dart';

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

  String _text(String en, String ru, String uk) {
    return switch (Localizations.localeOf(context).languageCode) {
      'ru' => ru,
      'uk' => uk,
      _ => en,
    };
  }

  String _filename(int id) => 'DEMO_000$id.JPG';

  void _toggle(int id) => setState(() {
        if (!_selected.remove(id)) _selected.add(id);
      });

  void _download() {
    setState(() {
      _downloaded.addAll(_selected);
      _selected.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(_text('Simulated download complete',
          'Имитация загрузки завершена', 'Імітацію завантаження завершено')),
    ));
  }

  Future<void> _delete() async {
    final ids = Set<int>.of(_selected);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_text('Delete demo files?', 'Удалить демофайлы?',
            'Видалити демофайли?')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(_text('Cancel', 'Отмена', 'Скасувати')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(_text('Delete', 'Удалить', 'Видалити')),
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
            size: 64,
          ),
        ),
      );

  void _preview(int id) {
    Navigator.of(context).push<void>(MaterialPageRoute<void>(
      builder: (context) => Scaffold(
        appBar: AppBar(title: Text(_filename(id))),
        body: Center(
          child: AspectRatio(aspectRatio: 4 / 3, child: _sample(id)),
        ),
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_text('Demo mode', 'Деморежим', 'Деморежим')),
        actions: [
          IconButton(
            tooltip: _text('Download', 'Скачать', 'Завантажити'),
            onPressed: _selected.isEmpty ? null : _download,
            icon: const Icon(Icons.download),
          ),
          IconButton(
            tooltip: _text('Delete', 'Удалить', 'Видалити'),
            onPressed: _selected.isEmpty ? null : _delete,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(_text(
              'Simulation only. No camera, network or real file changes.',
              'Только имитация. Без камеры, сети и изменения реальных файлов.',
              'Лише імітація. Без камери, мережі та змін реальних файлів.',
            )),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 220,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 0.9,
              ),
              itemCount: _files.length,
              itemBuilder: (context, index) {
                final id = _files[index];
                return Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () => _preview(id),
                          child: _sample(id),
                        ),
                      ),
                      CheckboxListTile(
                        dense: true,
                        value: _selected.contains(id),
                        onChanged: (_) => _toggle(id),
                        title: Text(_filename(id)),
                        secondary: _downloaded.contains(id)
                            ? const Icon(Icons.check_circle)
                            : null,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
