import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';

import 'album.dart';
import 'disk.dart' if (dart.library.js_interop) 'web_store.dart';
import 'store.dart';
import 'screens/book.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    for (final name in ['Outfit', 'NotoSansSC']) {
      yield LicenseEntryWithLineBreaks([
        name,
      ], await rootBundle.loadString('assets/fonts/$name-LICENSE.txt'));
    }
  });
  runApp(const Yoi(open: openStore));
}

class Yoi extends StatelessWidget {
  const Yoi({super.key, required this.open});
  final Future<Store> Function() open;
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: '映集',
    theme: bookTheme(Brightness.light),
    darkTheme: bookTheme(Brightness.dark),
    locale: const Locale('zh', 'CN'),
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    supportedLocales: const [Locale('zh', 'CN')],
    home: _Start(open),
  );
}

class _Start extends StatefulWidget {
  const _Start(this.open);
  final Future<Store> Function() open;
  @override
  State<_Start> createState() => _StartState();
}

class _StartState extends State<_Start> {
  late Store store;
  Album? album;
  bool failed = false;
  bool saving = false;
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      store = await widget.open();
      final loaded = Album.decode(await store.read());
      if (mounted) setState(() => album = loaded);
    } catch (_) {
      if (mounted) setState(() => failed = true);
    }
  }

  Future<void> save(Album updated) async {
    if (saving) throw StateError('Save already in progress');
    saving = true;
    try {
      await store.write(updated.encode());
      if (mounted) setState(() => album = updated);
    } finally {
      saving = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (album != null) return Book(album!, save);
    return Scaffold(
      body: Center(
        child: failed
            ? Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('暂时读不到本机收藏。原记录已保留，请检查存储空间后重试。'),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: () {
                        setState(() => failed = false);
                        load();
                      },
                      child: const Text('重新读取'),
                    ),
                  ],
                ),
              )
            : const CircularProgressIndicator(),
      ),
    );
  }
}
