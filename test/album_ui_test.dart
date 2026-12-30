import 'package:anime_watchlist_app/main.dart';
import 'package:anime_watchlist_app/album.dart';
import 'package:anime_watchlist_app/store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class MemoryStore implements Store {
  String? data;
  bool fail = false;
  @override
  Future<String?> read() async => data;
  @override
  Future<void> write(String value) async {
    if (fail) throw Exception('full');
    data = value;
  }
}

void main() {
  late MemoryStore store;
  setUp(() => store = MemoryStore());
  Future<void> launch(
    WidgetTester tester, {
    Size size = const Size(360, 760),
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(Yoi(open: () async => store));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets(
    'first launch, batch from aliases, retries full disk and survives restart',
    (tester) async {
      await launch(tester, size: const Size(320, 568));
      expect(find.text('收下第一部'), findsOneWidget);
      await tap(tester, find.text('收下第一部'));
      await tester.enterText(find.byType(TextField), 'Your Name\n你的名字\n海贼王');
      await tester.pumpAndSettle();
      store.fail = true;
      await tap(tester, find.text('收下 2 部'));
      expect(find.textContaining('没能保存'), findsOneWidget);
      expect(store.data, isNull);
      store.fail = false;
      await tap(tester, find.text('收下 2 部'));
      expect(Album.decode(store.data).items, hasLength(2));
      await tester.pumpWidget(const SizedBox());
      await launch(tester);
      expect(find.text('你的名字。'), findsOneWidget);
      await tap(tester, find.text('海贼王'));
      await tap(tester, find.text('移出收藏册'));
      await tap(tester, find.text('移出'));
      expect(Album.decode(store.data).items.single.title, '你的名字。');
    },
  );
  testWidgets(
    'catalog supports repeated taps and search without overwriting choices',
    (tester) async {
      await launch(tester);
      await tap(tester, find.text('收下第一部'));
      await tap(tester, find.text('葬送的芙莉莲'));
      await tester.enterText(find.byType(TextField), 'jjdjr');
      await tester.pumpAndSettle();
      await tap(tester, find.text('进击的巨人'));
      await tap(tester, find.text('收下 2 部'));
      expect(Album.decode(store.data).items.map((s) => s.title), [
        '葬送的芙莉莲',
        '进击的巨人',
      ]);
    },
  );
  testWidgets(
    'hundredth entry can be found by alias in dark mode with large text',
    (tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      tester.platformDispatcher.textScaleFactorTestValue = 1.8;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      store.data = Album.empty().add([
        for (var i = 0; i < 99; i++) '测试长标题 $i',
        '千与千寻',
      ]).encode();
      await launch(tester, size: const Size(320, 568));
      await tap(tester, find.byTooltip('整册总览'));
      await tap(tester, find.byTooltip('搜索收藏'));
      await tester.enterText(find.byType(TextField), 'Spirited Away');
      await tester.pumpAndSettle();
      expect(find.text('千与千寻'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('broken storage is visible and never overwritten on launch', (
    tester,
  ) async {
    store.data = 'broken';
    await launch(tester);
    expect(find.text('重新读取'), findsOneWidget);
    expect(store.data, 'broken');
  });
  testWidgets('overview fits a hundred stamps and opens the tapped spread', (
    tester,
  ) async {
    store.data = Album.empty().add([
      for (var i = 1; i <= 100; i++) '回忆 $i',
    ]).encode();
    await launch(tester);
    await tap(tester, find.byTooltip('整册总览'));
    expect(find.bySemanticsLabel('打开第 17 页').hitTestable(), findsOneWidget);
    await tap(tester, find.bySemanticsLabel('打开第 1 页'));
    expect(find.text('回忆 1'), findsOneWidget);
    await tap(tester, find.byTooltip('下一页'));
    expect(find.text('回忆 7'), findsOneWidget);
    await tap(tester, find.byTooltip('搜索收藏'));
    await tap(tester, find.byTooltip('退出搜索'));
    expect(find.text('回忆 7'), findsOneWidget);
    expect(find.text('2 / 17'), findsOneWidget);
  });
  testWidgets(
    'a single stamp is shown large, can be renamed and has a permanent number',
    (tester) async {
      store.data = Album.empty().add(['千与千寻']).encode();
      await launch(tester);
      expect(
        tester.getSize(find.bySemanticsLabel('第 1 枚，千与千寻')).width,
        greaterThan(240),
      );
      await tap(tester, find.text('千与千寻'));
      await tap(tester, find.text('改片名或换票面'));
      await tester.enterText(find.byType(TextField), '我的第一部');
      await tap(tester, find.bySemanticsLabel('票面 2'));
      await tap(tester, find.text('保存'));
      final updated = Album.decode(store.data).items.single;
      expect(updated.title, '我的第一部');
      expect(updated.art, 1);
      expect(updated.id, 1);
    },
  );
  testWidgets(
    'selecting the first page after adding other pages resets both counter and content',
    (tester) async {
      store.data = Album.empty().add(['海贼王']).encode();
      await launch(tester);
      await tap(tester, find.text('收录动漫'));
      await tester.enterText(
        find.byType(TextField),
        [for (var i = 1; i <= 12; i++) '作品 $i'].join('\n'),
      );
      await tester.pumpAndSettle();
      await tap(tester, find.text('收下 12 部'));
      expect(find.text('3 / 3'), findsOneWidget);
      await tap(tester, find.byTooltip('整册总览'));
      await tap(tester, find.bySemanticsLabel('打开第 1 页'));
      expect(find.text('海贼王'), findsOneWidget);
      expect(find.text('1 / 3'), findsOneWidget);
    },
  );
}
