import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../album.dart';
import '../catalog.dart';
import '../theme.dart';
import '../widgets/stamp.dart';

bool get canScan =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

Future<String?> recoverPhoto() async {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return null;
  try {
    final lost = await ImagePicker().retrieveLostData();
    return lost.files?.firstOrNull?.path;
  } catch (_) {
    return null;
  }
}

class Collect extends StatefulWidget {
  const Collect(this.album, this.save, {super.key, this.path});
  final Album album;
  final Future<void> Function(Album) save;
  final String? path;
  @override
  State<Collect> createState() => _CollectState();
}

class _CollectState extends State<Collect> {
  final field = TextEditingController();
  final scroll = ScrollController();
  final selected = <String>{};
  List<String>? candidates;
  List<String> otherLines = const [];
  bool saveFailed = false;
  String? message;
  bool busy = false;
  bool chosenOnly = false;
  bool get keyboard => MediaQuery.viewInsetsOf(context).bottom > 0;
  @override
  void initState() {
    super.initState();
    if (widget.path != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) scan(null);
      });
    }
  }

  @override
  void dispose() {
    focus.dispose();
    field.dispose();
    scroll.dispose();
    super.dispose();
  }

  void resetScroll() {
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  void change(String input) {
    resetScroll();
    setState(() {
      chosenOnly = false;
      candidates = null;
      otherLines = const [];
      saveFailed = false;
      message = null;
      final names = batch(input);
      if (input.contains(RegExp(r'[\n\r、；;，]')) &&
          names.length > 1 &&
          !catalog.any((t) => t.aliases.contains(keyOf(input)))) {
        showCandidates(names, '已跳过重复片名，请核对后收下。');
      }
    });
  }

  void showCandidates(List<String> names, String hint, {bool check = true}) {
    field.clear();
    FocusScope.of(context).unfocus();
    candidates = names;
    chosenOnly = false;
    message = hint;
    if (check) {
      selected.addAll(
        names.where((t) => validTitle(t) && !widget.album.contains(t)),
      );
    }
  }

  Future<void> scan(ImageSource? source) async {
    if (busy) return;
    FocusScope.of(context).unfocus();
    setState(() => busy = true);
    try {
      final path = source == null
          ? widget.path
          : (await ImagePicker().pickImage(
              source: source,
              maxWidth: 1920,
              maxHeight: 1920,
              requestFullMetadata: false,
            ))?.path;
      if (path == null || !mounted) return;
      final lines =
          await const MethodChannel(
            'yoi/poster',
          ).invokeListMethod<String>('read', path) ??
          [];
      if (!mounted) return;
      final hits = matchesForScan(lines);
      final raw = lines.map((line) => line.trim()).where(validTitle).toSet();
      resetScroll();
      setState(() {
        if (hits.isNotEmpty) {
          showCandidates(hits, '匹配到 ${hits.length} 部，请核对片名。', check: false);
          otherLines = raw.where((s) => !hits.contains(canonical(s))).toList();
          selected.addAll(hits.where((t) => !widget.album.contains(t)));
        } else if (raw.isNotEmpty) {
          showCandidates(raw.toList(), '没匹配到片库。请勾选片名，或点铅笔修正。', check: false);
        } else {
          message = '没读到片名。请拍清晰的标题，或在上方输入。';
        }
      });
    } catch (_) {
      if (mounted) setState(() => message = '未能读取图片，请检查相机或相册权限，也可以直接输入片名。');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  void toggle(String name) {
    setState(() {
      if (!selected.remove(name)) selected.add(name);
      if (selected.isEmpty) chosenOnly = false;
    });
  }

  void revise(String title) {
    selected.remove(title);
    field.text = title;
    field.selection = TextSelection(baseOffset: 0, extentOffset: title.length);
    change('');
    focus.requestFocus();
  }

  final focus = FocusNode();
  Future<void> submit() async {
    if (busy || selected.isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() => busy = true);
    try {
      final updated = widget.album.add(selected);
      await widget.save(updated);
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        setState(() {
          busy = false;
          saveFailed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final input = field.text.trim();
    final names = chosenOnly ? selected.toList() : candidates ?? search(input);
    final custom =
        !chosenOnly &&
        candidates == null &&
        validTitle(input) &&
        !names.contains(canonical(input));
    if (custom) names.add(input);
    final big = context.large;
    final compact = keyboard || MediaQuery.sizeOf(context).height < 500;
    return PopScope(
      canPop: !busy,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('收录动漫'),
          actions: [
            if (selected.isNotEmpty)
              TextButton(
                onPressed: busy
                    ? null
                    : () {
                        resetScroll();
                        setState(() => chosenOnly = !chosenOnly);
                      },
                child: Text(chosenOnly ? '继续选' : '已选 ${selected.length}'),
              ),
          ],
        ),
        body: SafeArea(
          child: PageWidth(
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
                  child: TextField(
                    controller: field,
                    focusNode: focus,
                    enabled: !busy,
                    maxLines: 2,
                    minLines: 1,
                    onChanged: change,
                    autocorrect: false,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (value) {
                      final name = canonical(value);
                      if (validTitle(name) && !widget.album.contains(name)) {
                        selected.add(name);
                        field.clear();
                        change('');
                      }
                    },
                    decoration: InputDecoration(
                      hintText: big ? '输入片名' : '搜片名，或粘贴多行片单',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: input.isEmpty
                          ? null
                          : IconButton(
                              tooltip: '清空输入',
                              icon: const Icon(Icons.close),
                              onPressed: () {
                                field.clear();
                                change('');
                              },
                            ),
                    ),
                  ),
                ),
                if (busy) const LinearProgressIndicator(),
                if (canScan && !compact && !chosenOnly && candidates == null)
                  Wrap(
                    alignment: WrapAlignment.center,
                    children: [
                      TextButton.icon(
                        onPressed: busy ? null : () => scan(ImageSource.camera),
                        icon: const Icon(Icons.document_scanner_outlined),
                        label: const Text('拍海报'),
                      ),
                      TextButton.icon(
                        onPressed: busy
                            ? null
                            : () => scan(ImageSource.gallery),
                        icon: const Icon(Icons.photo_library_outlined),
                        label: const Text('选截图'),
                      ),
                    ],
                  ),
                if (saveFailed)
                  Text(
                    '没能保存，请检查可用空间后重试。',
                    style: TextStyle(color: context.colors.error),
                  ),
                if (!compact && !chosenOnly)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 4, 14, 6),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            message ??
                                (input.isEmpty
                                    ? '离线片库 · 连续勾选看过的作品'
                                    : '点选片名，或补录新作品'),
                            style: TextStyle(
                              color: context.colors.onSurfaceVariant,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        if (candidates != null)
                          TextButton(
                            onPressed: () => change(''),
                            child: const Text('回片库'),
                          ),
                      ],
                    ),
                  ),
                const Divider(height: 1),
                Expanded(
                  child: names.isEmpty
                      ? Center(
                          child: Text(
                            input.length > titleLimit
                                ? '片名太长，请缩短至 240 字以内'
                                : '请输入有效片名',
                          ),
                        )
                      : ListView.builder(
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          controller: scroll,
                          itemCount:
                              names.length +
                              (!chosenOnly && otherLines.isNotEmpty ? 1 : 0),
                          itemBuilder: (context, i) {
                            if (i == names.length) {
                              return TextButton(
                                onPressed: () => setState(() {
                                  candidates = [...names, ...otherLines];
                                  otherLines = const [];
                                }),
                                child: const Text('查看图中其他文字'),
                              );
                            }
                            final title = names[i];
                            final exists = widget.album.contains(title);
                            final checked = selected.contains(title);
                            final invalid = !validTitle(title);
                            return ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 4,
                              ),
                              leading: big
                                  ? null
                                  : ClipRRect(
                                      borderRadius: BorderRadius.circular(6),
                                      child: SizedBox(
                                        width: 56,
                                        height: 42,
                                        child: Scene(artwork(title)),
                                      ),
                                    ),
                              title: Text(
                                title,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: exists
                                  ? const Text('已收录')
                                  : invalid
                                  ? const Text('请缩短片名')
                                  : custom && i == names.length - 1
                                  ? const Text('按输入的片名收录')
                                  : null,
                              enabled: !busy && !exists && !invalid,
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if ((candidates != null || chosenOnly) &&
                                      !exists)
                                    IconButton(
                                      tooltip: '修正片名',
                                      onPressed: busy
                                          ? null
                                          : () => revise(title),
                                      icon: const Icon(
                                        Icons.edit_outlined,
                                        size: 20,
                                      ),
                                    ),
                                  Icon(
                                    exists
                                        ? Icons.done_all
                                        : checked
                                        ? Icons.check_circle
                                        : Icons.add_circle_outline,
                                    color: exists
                                        ? context.colors.onSurfaceVariant
                                        : checked
                                        ? context.colors.primary
                                        : context.colors.outline,
                                  ),
                                ],
                              ),
                              selected: checked,
                              selectedTileColor: context.colors.primary
                                  .withValues(alpha: .06),
                              onTap: () => toggle(title),
                            );
                          },
                        ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(16, 8, 16, compact ? 4 : 14),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: busy || selected.isEmpty ? null : submit,
                      child: Text(
                        selected.isEmpty
                            ? '选择看过的动漫'
                            : '收下 ${selected.length} 部',
                      ),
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
