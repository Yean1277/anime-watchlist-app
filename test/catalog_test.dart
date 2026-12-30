import 'package:anime_watchlist_app/catalog.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('pasted aliases and punctuation collapse, seasons stay separate', () {
    expect(
      batch('1. 鬼灭之刃\n2. 鬼滅の刃、Demon Slayer; 你的名字。\nYour Name\n鬼灭之刃 第2季\n🎞️'),
      ['鬼灭之刃', '你的名字。', '鬼灭之刃 第2季'],
    );
    expect(batch('One Piece\n海贼王\nONE　PIECE\n孤独摇滚！'), ['海贼王', '孤独摇滚！']);
    expect(batch('自创作品\n 自创作品  \n另一个作品'), ['自创作品', '另一个作品']);
  });
  test('partial aliases and initials find titles offline', () {
    expect(search('frieren'), contains('葬送的芙莉莲'));
    expect(search('j j d j r'), contains('进击的巨人'));
    expect(search('排球'), contains('排球少年！！'));
  });
  test('only catalog hits are suggested from a noisy screenshot', () {
    expect(
      matchesForScan([
        '4月上映',
        '君 の 名 は 。',
        'S P Y × F A M I L Y',
        'SPY FAMILY',
        'HD 2025',
      ]),
      ['你的名字。', '间谍过家家'],
    );
    expect(matchesForScan(['进击的', '巨人', '上映中']), contains('进击的巨人'));
    expect(matchesForScan(['HD 原声', '导演']), isEmpty);
  });
  test(
    'a single OCR substitution can suggest one clear long title, but never changes typed titles',
    () {
      expect(matchesForScan(['葬送的美莉莲', '葬送的美和蓮']), ['葬送的芙莉莲']);
      expect(matchesForScan(['鬼滅の刀', '葬送的美和蓮', '进击的巨人2']), isEmpty);
      expect(canonical('葬送的美莉莲'), '葬送的美莉莲');
    },
  );
  test(
    'batch retains punctuation inside known titles and numbered seasons',
    () {
      expect(batch('Steins;Gate\n通往夏天的隧道，再见的出口\n1、火影忍者\n2、火影忍者 第二季'), [
        '命运石之门',
        '通往夏天的隧道，再见的出口',
        '火影忍者',
        '火影忍者 第二季',
      ]);
    },
  );
  test('the offline index never assigns one alias to two shows', () {
    for (final item in catalog) {
      for (final key in item.aliases) {
        expect(canonical(key), item.title, reason: key);
      }
      expect(item.art, inInclusiveRange(0, 31));
    }
  });
}
