import 'titles.dart';

final _noise = RegExp(r'[^\p{L}\p{N}]', unicode: true);
String keyOf(String title) => title.toLowerCase().replaceAll(_noise, '');

class TitleCard {
  TitleCard(List<String> fields)
    : art = int.parse(fields.first),
      title = fields[1],
      aliases = fields.skip(1).map(keyOf).toSet();
  final int art;
  final String title;
  final Set<String> aliases;
}

final catalog = titles
    .trim()
    .split('\n')
    .map((line) => TitleCard(line.trim().split('|')))
    .toList();
final _lookup = {
  for (final t in catalog)
    for (final key in t.aliases) key: t,
};
String canonical(String value) => _lookup[keyOf(value)]?.title ?? value.trim();
String identity(String title) => keyOf(canonical(title));
int artwork(String title) =>
    _lookup[keyOf(title)]?.art ??
    title.runes.fold<int>(0, (n, c) => (n * 31 + c) % 32);

bool matches(String title, String query) {
  final key = keyOf(title);
  final term = keyOf(query);
  return key.contains(term) ||
      (_lookup[key]?.aliases.any((s) => s.contains(term)) ?? false);
}

List<String> search(String query) {
  final term = keyOf(query);
  if (term.isEmpty) return [for (final item in catalog) item.title];
  final exact = _lookup[term]?.title;
  return [
    if (exact != null) exact,
    for (final item in catalog)
      if (item.title != exact && item.aliases.any((s) => s.contains(term)))
        item.title,
  ];
}

List<String> batch(String input) {
  final seen = <String>{};
  final result = <String>[];
  for (final row in input.split(RegExp(r'[\r\n]+'))) {
    final line = row.trim().replaceFirst(
      RegExp(r'^(?:[-*•]\s+|\d+(?:[.)]\s+|、\s*))'),
      '',
    );
    final parts = _lookup.containsKey(keyOf(line))
        ? [line]
        : line.split(RegExp(r'[、；;，]+'));
    for (final part in parts) {
      final title = canonical(part);
      final key = keyOf(title);
      if (key.isNotEmpty && seen.add(key)) result.add(title);
    }
  }
  return result;
}

// Only for OCR. Never autocorrect typed titles or merge different seasons.
String? _nearTitle(String key) {
  if (key.length < 5 || key.contains(RegExp(r'[0-9季]'))) return null;
  String? match;
  for (final alias in _lookup.keys) {
    if (alias.length != key.length || alias.contains(RegExp(r'[0-9季]'))) {
      continue;
    }
    var differences = 0;
    for (var i = 0; i < key.length; i++) {
      if (key[i] != alias[i] && ++differences > 1) break;
    }
    if (differences != 1) continue;
    final title = _lookup[alias]!.title;
    if (match != null && title != match) return null;
    match = title;
  }
  return match;
}

List<String> matchesForScan(List<String> lines) {
  final result = <String>{};
  final keys = lines.map(keyOf).where((s) => s.length > 1).toList();
  for (var i = 0; i < keys.length; i++) {
    final key = keys[i];
    final exact = _lookup[key]?.title;
    if (exact != null) {
      result.add(exact);
      continue;
    }
    if (i + 1 < keys.length) {
      final joined = _lookup[key + keys[i + 1]];
      if (joined != null) {
        result.add(joined.title);
        continue;
      }
    }
    if (key.contains(RegExp(r'[0-9季]'))) continue;
    final near = _nearTitle(key);
    if (near != null) {
      result.add(near);
      continue;
    }
    for (final alias in _lookup.keys) {
      if (alias.length >= 4 && key.contains(alias)) {
        result.add(_lookup[alias]!.title);
      }
    }
  }
  return result.toList();
}
