import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:olympus_tg6_manager/services/camera_api.dart';
import 'package:olympus_tg6_manager/services/file_type_filter.dart';
import 'package:olympus_tg6_manager/services/gallery_library.dart';
import 'package:shared_preferences/shared_preferences.dart';

CameraFile photo(CameraSource source, String name) => CameraFile(
  source: source,
  directory: '/DCIM/100OMSYS',
  filename: name,
  size: 4000,
  attributes: 32,
  dateRaw: 22960,
  timeRaw: 123,
  date: DateTime(2026, 12, 1),
);

void main() {
  test('incomplete command lists are unknown, not unsupported', () {
    expect(CameraSource.parseCommands('<oishare><cgi name="a"/>'), isNull);
    final commands = CameraSource.parseCommands(
      '<oishare><cgi name="get_imglist"><cmd1 name="exec_erase"/></cgi></oishare>',
    );
    expect(commands, {'get_imglist'});
    expect(CameraSource(network: 'n', commands: commands).canErase, isFalse);
  });

  test('pair, share and favorite filtering keep card identities separate', () async {
    SharedPreferences.setMockInitialValues({});
    final source = CameraSource(serial: 'A', slot: 1);
    final jpg = photo(source, 'P1.JPG');
    final raw = photo(source, 'P1.ORF');
    final other = photo(CameraSource(serial: 'A', slot: 2), 'P1.JPG');
    final otherCamera = photo(CameraSource(serial: 'B', slot: 1), 'P1.JPG');
    final library = GalleryLibrary()..index([raw, jpg]);
    expect(library.visible(raw, FileTypeFilter.both), isFalse);
    expect(library.visible(jpg, FileTypeFilter.both), isTrue);
    expect(library.expand([jpg], FileTypeFilter.both), [jpg, raw]);
    expect(library.expand([jpg], FileTypeFilter.raw), [raw]);
    await library.toggleStar(jpg);
    final restored = GalleryLibrary();
    await restored.load();
    expect(restored.starred(raw), isTrue);
    expect(restored.starred(other), isFalse);
    expect(restored.starred(otherCamera), isFalse);
    library.shareOnly = true;
    library.shared.add(raw.fullPath);
    expect(library.visible(jpg, FileTypeFilter.both), isFalse);
    expect(library.visible(raw, FileTypeFilter.both), isTrue);
  });

  test('a dual-slot body with an unreadable active slot blocks deletion', () async {
    final api = CameraApi(client: MockClient((req) async {
      if (req.url.path == '/switch_cammode.cgi') return http.Response('OK', 200);
      return http.Response('', 404);
    }));
    final source = await api.discover({
      'DoubleslotSupport': 'available',
      'Serial1': 'camera-private-id',
    });
    expect(source.dual, isTrue);
    expect(source.slot, isNull);
    expect(source.canErase, isFalse);
    expect(source.diagnostics.toString(), isNot(contains('camera-private-id')));
  });

  test('file information uses advertised metadata and excludes private tags', () async {
    final api = CameraApi(client: MockClient((req) async {
      expect(req.url.path, '/get_exif.cgi');
      return http.Response(
        '<data><ISO>400</ISO><FNumber>2.8</FNumber><Serial1>ID</Serial1></data>',
        200,
      );
    }));
    final source = CameraSource(network: 'test', commands: {'get_exif'});
    api.networkIdentity = () async => 'test';
    final file = photo(source, 'P1.JPG');
    expect(await api.mediaInfo(file, video: false), {'ISO': '400', 'ƒ': '2.8'});
  });

  test('slot switch is verified and stale files cannot be erased', () async {
    var slot = 1;
    var erased = false;
    final api = CameraApi(client: MockClient((req) async {
      switch (req.url.path) {
        case '/get_playtargetslot.cgi':
          return http.Response('<targetslot>$slot</targetslot>', 200);
        case '/set_playtargetslot.cgi':
          slot = int.parse(req.url.queryParameters['targetslot'] ?? '0');
        case '/exec_erase.cgi':
          erased = true;
        case '/get_rsvimglist.cgi':
          return http.Response('VER100\n/DCIM/100OMSYS,P1.JPG,4000,32,22960,123', 200);
      }
      return http.Response('OK', 200);
    }));
    final source = CameraSource(
      network: 'test',
      slot: 1,
      commands: {'get_playtargetslot', 'set_playtargetslot', 'exec_erase'},
    );
    api.source = source;
    api.networkIdentity = () async => 'test';
    final file = photo(source, 'P1.JPG');
    expect(await api.shareOrder([file]), {file.fullPath});
    expect(await api.selectSlot(2), isTrue);
    expect(await api.deleteFile(file), isFalse);
    expect(erased, isFalse);
  });
}
