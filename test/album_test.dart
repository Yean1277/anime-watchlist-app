import 'dart:io';
import 'dart:convert';
import 'package:anime_watchlist_app/album.dart';
import 'package:anime_watchlist_app/disk.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'a hundred stamps survive cold start, ids survive removal and restore',
    () async {
      final dir = Directory.systemTemp.createTempSync('yoi-test');
      addTearDown(() => dir.deleteSync(recursive: true));
      final store = DiskStore(dir);
      final initial = Album.empty().add([
        for (int i = 1; i <= 100; i++) '剧集 $i',
      ]);
      await store.write(initial.encode());
      final saved = Album.decode(await store.read());
      expect(saved.items, hasLength(100));
      expect(saved.items.last.title, '剧集 100');
      final edited = saved.remove(100).add(['海贼王', 'ONE PIECE']);
      expect(edited.items.last.id, 101);
      final renamed = edited.edit(101, '未来', 2);
      expect(renamed.items.last.title, '未来');
      expect(renamed.items.last.art, 2);
      expect(renamed.items.last.date, edited.items.last.date);
      expect(() => renamed.edit(101, '剧集 1', 0), throwsFormatException);
      final merged = renamed.merge(Album.decode(initial.encode()));
      expect(merged.items, hasLength(101));
      expect(merged.items.last.id, 102);
      expect(merged.items[99].title, '未来');
      expect(Album.decode(renamed.encode()).items.last.art, 2);
    },
  );
  test('malformed local records never silently become a blank album', () {
    for (final raw in [
      '{}',
      '{"version":1,"items":[null]}',
      'not json',
      '{"version":4,"items":[]}',
    ]) {
      expect(() => Album.decode(raw), throwsFormatException);
    }
    expect(() => Album.empty().add(['a' * 241]), throwsFormatException);
  });
  test('legacy joined rows import only completed titles', () {
    final backup = jsonEncode([
      {
        'status': 'watching',
        'anime': {'title': 'Naruto'},
      },
      {
        'status': 'completed',
        'anime': {'title': 'Your Name'},
      },
      {
        'status': 'plan_to_watch',
        'anime': {'title': 'Bleach'},
      },
    ]);
    expect(Album.import(backup).items.single.title, '你的名字。');
  });
}
