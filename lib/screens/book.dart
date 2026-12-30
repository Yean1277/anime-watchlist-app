import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../album.dart';
import '../catalog.dart';
import '../theme.dart';
import '../widgets/stamp.dart';
import 'collect.dart';
import 'detail.dart';

class Book extends StatefulWidget {
  const Book(this.album, this.save, {super.key});
  final Album album;
  final Future<void> Function(Album) save;
  @override
  State<Book> createState() => _BookState();
}

class _BookState extends State<Book> {
  static const perPage = 6;
  late int page = pages - 1;
  late final pager = PageController(initialPage: page);
  final query = TextEditingController();
  bool overview = false, searching = false, busy = false;
  int get count => widget.album.items.length;
  int get pages => math.max(1, (count / perPage).ceil());
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final lost = await recoverPhoto();
      if (mounted &&
          lost != null &&
          ModalRoute.of(context)?.isCurrent == true) {
        collect(lost);
      }
    });
  }

  @override
  void didUpdateWidget(Book oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (page >= pages) page = pages - 1;
  }

  @override
  void dispose() {
    pager.dispose();
    query.dispose();
    super.dispose();
  }

  void go(int index) {
    if (!pager.hasClients) return;
    if (context.still || (index - page).abs() > 1) {
      pager.jumpToPage(index);
    } else {
      pager.animateToPage(
        index,
        duration: const Duration(milliseconds: 230),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void openPage(int index) {
    setState(() => overview = false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) go(index);
    });
  }

  void showNewest() {
    setState(() {
      overview = searching = false;
      query.clear();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) go(pages - 1);
    });
  }

  Future<void> collect([String? path]) async {
    final added = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => Collect(widget.album, widget.save, path: path),
      ),
    );
    if (mounted && added == true) showNewest();
  }

  Future<void> detail(Stamp stamp) async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => Detail(stamp, widget.album, widget.save),
      ),
    );
    if (mounted && count == 0) showNewest();
  }

  Future<void> backup(bool restore) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      if (!restore) {
        final path = await FilePicker.platform.saveFile(
          fileName: 'yoi-${DateTime.now().millisecondsSinceEpoch}.json',
          bytes: utf8.encode(widget.album.encode()),
        );
        if (mounted && (path != null || kIsWeb)) {
          notice(context, kIsWeb ? '已请求下载备份' : '备份已保存');
        }
        return;
      }
      final result = await FilePicker.platform.pickFiles(withData: true);
      if (result == null || !mounted) return;
      final bytes = result.files.single.bytes;
      if (bytes == null || bytes.length > 8 * 1024 * 1024) {
        throw const FormatException();
      }
      final merged = widget.album.merge(Album.import(utf8.decode(bytes)));
      final n = merged.items.length - count;
      if (n == 0) {
        notice(context, '没有可新增的作品');
        return;
      }
      final yes = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('合并 $n 部动漫？'),
          content: const Text('已有收藏和票面都会保留，重复片名会跳过。'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('合并'),
            ),
          ],
        ),
      );
      if (yes != true || !mounted) return;
      await widget.save(merged);
      if (mounted) {
        showNewest();
        notice(context, '已收下 $n 部');
      }
    } on FormatException {
      if (mounted) notice(context, '无法读取，请选用映集导出的 JSON 备份');
    } catch (_) {
      if (mounted) notice(context, '操作未完成，请检查文件和存储空间');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> menu() async {
    final action = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
          children: [
            const ListTile(
              title: Text(
                '我的收藏册',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 21),
              ),
              subtitle: Text(
                kIsWeb
                    ? '收藏保存在这个浏览器里。清除网站数据前请导出备份。'
                    : '收藏保存在这台设备上。换手机或卸载前请导出备份。',
              ),
            ),
            ListTile(
              leading: const Icon(Icons.file_download_outlined),
              title: const Text('导出备份'),
              enabled: count > 0,
              onTap: () => Navigator.pop(ctx, 1),
            ),
            ListTile(
              leading: const Icon(Icons.file_upload_outlined),
              title: const Text('导入并合并'),
              onTap: () => Navigator.pop(ctx, 2),
            ),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('关于映集'),
              onTap: () => Navigator.pop(ctx, 3),
            ),
          ],
        ),
      ),
    );
    if (action == null || !mounted) return;
    if (action == 3) {
      showAboutDialog(
        context: context,
        applicationName: '映集',
        applicationVersion: '2.0.0',
        children: [const Text('一本只收看过的动漫的邮票册。票面是原创插画，日期是收录日。点开邮票可以换图和更改片名。')],
      );
    } else {
      backup(action == 2);
    }
  }

  Widget header() {
    if (searching) {
      return Row(
        children: [
          IconButton(
            tooltip: '退出搜索',
            icon: const Icon(Icons.arrow_back),
            onPressed: closeSearch,
          ),
          Expanded(
            child: TextField(
              controller: query,
              autofocus: true,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(hintText: '搜收藏里的片名'),
            ),
          ),
        ],
      );
    }
    return Row(
      children: [
        Transform.rotate(
          angle: -.08,
          child: Container(
            alignment: Alignment.center,
            width: 37,
            height: 39,
            decoration: BoxDecoration(
              color: context.colors.primary,
              borderRadius: BorderRadius.circular(7),
            ),
            child: Text(
              '映',
              textScaler: TextScaler.noScaling,
              style: TextStyle(
                color: context.colors.onPrimary,
                fontSize: 25,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            '映集',
            maxLines: 1,
            style: TextStyle(
              fontSize: context.large ? 22 : 27,
              fontWeight: FontWeight.w900,
              letterSpacing: 2,
            ),
          ),
        ),
        if (count > 0)
          IconButton(
            tooltip: '搜索收藏',
            onPressed: () => setState(() => searching = true),
            icon: const Icon(Icons.search_rounded, size: 27),
          ),
        if (count > 0)
          IconButton(
            tooltip: overview ? '翻页看' : '整册总览',
            onPressed: () => setState(() => overview = !overview),
            icon: Icon(
              overview ? Icons.menu_book_rounded : Icons.grid_view_rounded,
            ),
          ),
        IconButton(
          tooltip: '备份与关于',
          onPressed: busy ? null : menu,
          icon: const Icon(Icons.more_horiz),
        ),
      ],
    );
  }

  void closeSearch() {
    setState(() {
      query.clear();
      searching = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.album.items;
    final result = searching
        ? items.where((s) => matches(s.title, query.text)).toList()
        : items;
    return PopScope(
      canPop: !searching && !overview,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          if (searching) {
            closeSearch();
          } else {
            setState(() => overview = false);
          }
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: PageWidth(
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 10, 8),
                  child: header(),
                ),
                if (busy) const LinearProgressIndicator(),
                if (count > 0)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 21),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            searching ? '找到 ${result.length} 部' : '看过 $count 部',
                            style: TextStyle(
                              fontSize: context.large ? 16 : 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (!searching && !overview) ...[
                          IconButton(
                            tooltip: '上一页',
                            onPressed: page > 0 ? () => go(page - 1) : null,
                            icon: const Icon(Icons.chevron_left),
                          ),
                          Text(
                            '${math.min(page + 1, pages)} / $pages',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: context.colors.primary,
                            ),
                          ),
                          IconButton(
                            tooltip: '下一页',
                            onPressed: page + 1 < pages
                                ? () => go(page + 1)
                                : null,
                            icon: const Icon(Icons.chevron_right),
                          ),
                        ] else if (!context.large)
                          Text(
                            overview && !searching
                                ? (pages > 1 ? '点选一页放大' : '整册总览')
                                : '我的收藏',
                            style: TextStyle(
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                if (count > 0)
                  const Divider(height: 14, indent: 22, endIndent: 22),
                Expanded(
                  child: CustomPaint(
                    painter: PaperGrid(context.colors.onSurface),
                    child: count == 0
                        ? const _Welcome()
                        : Stack(
                            fit: StackFit.expand,
                            children: [
                              // Keep the live page position while the index or search
                              // covers it, including after imports change the page count.
                              Offstage(
                                offstage: searching || overview,
                                child: PageView.builder(
                                  controller: pager,
                                  itemCount: pages,
                                  onPageChanged: (n) =>
                                      setState(() => page = n),
                                  itemBuilder: (context, index) => _Spread(
                                    items
                                        .skip(index * perPage)
                                        .take(perPage)
                                        .toList(),
                                    detail,
                                  ),
                                ),
                              ),
                              if (searching && result.isEmpty)
                                const Center(child: Text('收藏册里还没有这部'))
                              else if (overview && !searching && pages > 1)
                                _Index(items, openPage)
                              else if (searching || overview)
                                _Spread(
                                  result,
                                  detail,
                                  mini: overview && !searching,
                                ),
                            ],
                          ),
                  ),
                ),
                if (!searching)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                    child: SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: busy ? null : () => collect(),
                        icon: const Icon(Icons.add_rounded, size: 25),
                        label: Text(count == 0 ? '收下第一部' : '收录动漫'),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Spread extends StatelessWidget {
  const _Spread(this.items, this.detail, {this.mini = false});
  final List<Stamp> items;
  final ValueChanged<Stamp> detail;
  final bool mini;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      if (items.length == 1 && !mini) {
        final entry = items.single;
        final w = math.min(364.0, c.maxWidth - 60);
        return Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 14),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Transform.rotate(
                  angle: -.045,
                  child: SizedBox(
                    width: w,
                    height: w * .87,
                    child: StampView(entry, onTap: () => detail(entry)),
                  ),
                ),
                Positioned(bottom: -22, right: -4, child: Postmark(entry.day)),
              ],
            ),
          ),
        );
      }
      final cols = mini
          ? (c.maxWidth / 56).floor().clamp(2, 10)
          : context.large && c.maxWidth < 400
          ? 1
          : c.maxWidth >= 540
          ? 3
          : 2;
      final width =
          (c.maxWidth - (mini ? 24 : 40) - (cols - 1) * (mini ? 5 : 16)) / cols;
      final height = mini
          ? width * .82
          : width * .70 + MediaQuery.textScalerOf(context).scale(29);
      return GridView.builder(
        padding: EdgeInsets.symmetric(vertical: 16, horizontal: mini ? 12 : 20),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: cols,
          crossAxisSpacing: mini ? 5 : 16,
          mainAxisSpacing: mini ? 6 : 18,
          mainAxisExtent: math.max(48, height),
        ),
        itemCount: items.length,
        itemBuilder: (ctx, i) => Transform.rotate(
          angle: mini ? 0 : [-.017, .019, .013, -.018, .021, -.012][i % 6],
          child: StampView(items[i], mini: mini, onTap: () => detail(items[i])),
        ),
      );
    },
  );
}

// A full hundred fits in seventeen touchable groups instead of a hundred
// tiny buttons. Each group opens the corresponding six-stamp page.
class _Index extends StatelessWidget {
  const _Index(this.items, this.open);
  final List<Stamp> items;
  final ValueChanged<int> open;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      const perPage = _BookState.perPage;
      final pages = (items.length / perPage).ceil();
      final cols = pages <= 4
          ? 2
          : pages <= 9
          ? 3
          : pages <= 16
          ? 4
          : 5;
      final width = (c.maxWidth - 32 - (cols - 1) * 8) / cols;
      final height = math.max(
        55.0,
        math.min(
          width * 1.45,
          (c.maxHeight - 60) / (math.min(17, pages) / cols).ceil(),
        ),
      );
      return GridView.builder(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: cols,
          mainAxisExtent: height,
          crossAxisSpacing: 8,
          mainAxisSpacing: 10,
        ),
        itemCount: pages,
        itemBuilder: (ctx, i) {
          final group = items.skip(i * perPage).take(perPage).toList();
          void visit() => open(i);
          return Semantics(
            label: '打开第 ${i + 1} 页',
            button: true,
            excludeSemantics: true,
            onTap: visit,
            child: GestureDetector(
              onTap: visit,
              behavior: HitTestBehavior.opaque,
              child: Column(
                children: [
                  for (int r = 0; r < 3; r++)
                    Expanded(
                      child: Row(
                        children: [
                          for (int k = 2 * r; k < 2 * r + 2; k++)
                            Expanded(
                              child: k < group.length
                                  ? Padding(
                                      padding: const EdgeInsets.all(.6),
                                      child: StampView(group[k], mini: true),
                                    )
                                  : const SizedBox(),
                            ),
                        ],
                      ),
                    ),
                  if (height > 74)
                    Text(
                      '${i + 1}',
                      textScaler: TextScaler.noScaling,
                      style: TextStyle(
                        color: context.colors.onSurfaceVariant,
                        fontSize: 12,
                        height: 1.3,
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

class _Welcome extends StatelessWidget {
  const _Welcome();
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final w = math.min(360.0, c.maxWidth - 24);
      return SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: c.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: double.infinity,
                height: w * .79,
                child: Center(
                  child: SizedBox(
                    width: w,
                    child: Stack(
                      alignment: Alignment.center,
                      clipBehavior: Clip.none,
                      children: [
                        for (final (i, art) in [1, 5, 0].indexed)
                          Transform.translate(
                            offset: Offset(
                              [-w * .15, w * .15, 0.0][i],
                              [-w * .068, -w * .056, w * .044][i],
                            ),
                            child: Transform.rotate(
                              angle: [-.32, .29, -.075][i],
                              child: SizedBox(
                                width: w * .6,
                                height: w * .49,
                                child: ExcludeSemantics(
                                  child: StampView(
                                    Stamp(
                                      0,
                                      ['星空', '春日', '沿 海 列 车'][i],
                                      DateTime(2000),
                                      art,
                                    ),
                                    specimen: true,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        Positioned(
                          right: w * .053,
                          bottom: 6,
                          child: const Postmark('YOI POST'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                '我的动漫邮票册',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  '每看过一部，就多一枚邮票。\n从你记得的第一部开始吧。',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    height: 1.75,
                    fontSize: 16,
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      );
    },
  );
}
