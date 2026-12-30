import 'package:flutter/material.dart';
import '../album.dart';
import '../theme.dart';
import '../widgets/stamp.dart';

class Detail extends StatefulWidget {
  const Detail(this.entry, this.album, this.save, {super.key});
  final Stamp entry;
  final Album album;
  final Future<void> Function(Album) save;
  @override
  State<Detail> createState() => _DetailState();
}

class _DetailState extends State<Detail> {
  Stamp get entry => widget.entry;
  late final field = TextEditingController(text: entry.title);
  late int art = entry.art;
  bool editing = false, busy = false;
  @override
  void dispose() {
    field.dispose();
    super.dispose();
  }

  Future<void> commit({bool remove = false}) async {
    if (busy) return;
    if (remove) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('移出这枚邮票？'),
          content: Text(
            entry.title,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('移出'),
            ),
          ],
        ),
      );
      if (ok != true || !mounted) return;
    }
    setState(() => busy = true);
    try {
      await widget.save(
        remove
            ? widget.album.remove(entry.id)
            : widget.album.edit(entry.id, field.text, art),
      );
      if (mounted) Navigator.pop(context);
    } on FormatException catch (e) {
      if (mounted) {
        setState(() => busy = false);
        notice(context, e.message);
      }
    } catch (_) {
      if (mounted) {
        setState(() => busy = false);
        notice(context, '没能保存，请检查存储空间。');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final preview = Stamp(entry.id, field.text, entry.date, art);
    return PopScope(
      canPop: !busy,
      child: Scaffold(
        appBar: AppBar(
          title: Text('第 ${entry.number} 枚'),
          actions: [
            if (editing)
              TextButton(
                onPressed: busy ? null : commit,
                child: const Text('保存'),
              ),
          ],
        ),
        body: SafeArea(
          child: PageWidth(
            ListView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              children: [
                if (!editing) ...[
                  const SizedBox(height: 16),
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Transform.rotate(
                        angle: -.036,
                        child: AspectRatio(
                          aspectRatio: 1.15,
                          child: StampView(preview),
                        ),
                      ),
                      Positioned(
                        right: 8,
                        bottom: -27,
                        child: Postmark(entry.day),
                      ),
                    ],
                  ),
                  const SizedBox(height: 46),
                  Text(
                    entry.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '收录于 ${entry.day}',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: context.colors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 26),
                  FilledButton.icon(
                    onPressed: busy
                        ? null
                        : () => setState(() => editing = true),
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('改片名或换票面'),
                  ),
                  const SizedBox(height: 6),
                  TextButton(
                    onPressed: busy ? null : () => commit(remove: true),
                    child: const Text('移出收藏册'),
                  ),
                ] else ...[
                  TextField(
                    controller: field,
                    maxLength: titleLimit,
                    decoration: const InputDecoration(labelText: '片名'),
                  ),
                  const Text(
                    '选择票面',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: 32,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                          childAspectRatio: 1.38,
                        ),
                    itemBuilder: (ctx, i) => Semantics(
                      button: true,
                      label: '票面 ${i + 1}',
                      selected: art == i,
                      child: GestureDetector(
                        onTap: () => setState(() => art = i),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Scene(i),
                            if (art == i)
                              ColoredBox(
                                color: Colors.black38,
                                child: Icon(
                                  Icons.check_circle,
                                  size: 32,
                                  color: context.colors.onPrimary,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            max: 480,
          ),
        ),
      ),
    );
  }
}
