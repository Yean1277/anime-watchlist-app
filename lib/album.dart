import 'dart:convert';
import 'catalog.dart';

const titleLimit = 240;
bool validTitle(String value) =>
    value.length <= titleLimit &&
    !value.contains(RegExp(r'[\r\n]')) &&
    keyOf(value).isNotEmpty;

class Stamp {
  const Stamp(this.id, this.title, this.date, this.art);
  final int id;
  final String title;
  final DateTime date;
  final int art;
  String get number => id.toString().padLeft(3, '0');
  String get day =>
      date.toIso8601String().substring(0, 10).replaceAll('-', '.');
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'date': date.toIso8601String(),
    'art': art,
  };
}

// IDs are permanent. Removing a stamp never renumbers the rest of the book.
class Album {
  Album._(Iterable<Stamp> items, this.next) : items = List.unmodifiable(items);
  Album.empty() : this._([], 1);
  final List<Stamp> items;
  final int next;
  late final keys = items.map((s) => identity(s.title)).toSet();
  bool contains(String title) => keys.contains(identity(title));
  Album add(Iterable<String> titles) {
    final seen = {...keys};
    final list = [...items];
    var id = next;
    final now = DateTime.now();
    for (final raw in titles) {
      final title = canonical(raw);
      if (!validTitle(title)) throw const FormatException('请检查片名长度和内容');
      if (seen.add(identity(title))) {
        list.add(Stamp(id++, title, now, artwork(title)));
      }
    }
    return Album._(list, id);
  }

  Album edit(int id, String text, int art) {
    final title = text.trim();
    if (!validTitle(title) || art < 0 || art >= 32) {
      throw const FormatException('请检查片名和票面');
    }
    if (items.any((s) => s.id != id && identity(s.title) == identity(title))) {
      throw const FormatException('这部已经在册里了');
    }
    return Album._(
      items.map((s) => s.id == id ? Stamp(id, title, s.date, art) : s),
      next,
    );
  }

  Album remove(int id) => Album._(items.where((s) => s.id != id), next);

  Album merge(Album other) {
    if (next == 1) return other;
    int id = next;
    final all = [...items];
    final seen = {...keys};
    for (final s in other.items) {
      if (seen.add(identity(s.title))) {
        all.add(Stamp(id++, s.title, s.date, s.art));
      }
    }
    return Album._(all, id);
  }

  String encode() => jsonEncode({'version': 1, 'next': next, 'items': items});
  factory Album.decode(String? data) {
    if (data == null) return Album.empty();
    final decoded = jsonDecode(data);
    if (decoded case {'version': 1, 'items': List rows, 'next': int next}) {
      final list = <Stamp>[];
      var previous = 0;
      for (final row in rows) {
        if (row case {
          'title': String title,
          'art': int art,
          'date': String date,
          'id': int id,
        }) {
          final day = DateTime.tryParse(date);
          if (day != null &&
              validTitle(title) &&
              art >= 0 &&
              art < 32 &&
              id > previous &&
              id < next) {
            list.add(Stamp(id, title, day, art));
            previous = id;
            continue;
          }
        }
        throw const FormatException('无效的收藏记录');
      }
      if (next > 0 && next < 9007199254740991) return Album._(list, next);
    }
    throw const FormatException('无法读取收藏册版本');
  }

  factory Album.import(String data) {
    if (!data.trimLeft().startsWith('[')) return Album.decode(data);
    final rows = jsonDecode(data) as List;
    final titles = <String>[];
    for (final row in rows) {
      if (row is! Map || row['status'] is! String) {
        throw const FormatException();
      }
      if (row['status'] != 'completed') continue;
      final anime = row['anime'] ?? row;
      if (anime is! Map || anime['title'] is! String) {
        throw const FormatException();
      }
      titles.add(anime['title'] as String);
    }
    return Album.empty().add(titles);
  }
}
