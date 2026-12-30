import 'package:flutter/material.dart';

const ink = Color(0xff222e39);
const vermilion = Color(0xffb63b28);
const paper = Color(0xfff5f0e5);
const cream = Color(0xfffffcf2);
const muted = Color(0xff666256);

ThemeData bookTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final colors =
      ColorScheme.fromSeed(
        seedColor: vermilion,
        brightness: brightness,
      ).copyWith(
        surface: dark ? const Color(0xff202327) : paper,
        onSurface: dark ? paper : ink,
        onSurfaceVariant: dark ? const Color(0xffcec6b7) : muted,
        primary: dark ? const Color(0xffffaa91) : vermilion,
        onPrimary: dark ? ink : cream,
        outline: dark ? const Color(0xffaeaa9e) : const Color(0xff858075),
        outlineVariant: dark
            ? const Color(0xff494c4c)
            : const Color(0xffd7d0c0),
      );
  return ThemeData(
    fontFamily: 'Outfit',
    fontFamilyFallback: const ['NotoSC'],
    colorScheme: colors,
    scaffoldBackgroundColor: colors.surface,
    appBarTheme: AppBarTheme(
      centerTitle: false,
      backgroundColor: colors.surface,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        fontFamily: 'NotoSC',
        color: colors.onSurface,
        fontWeight: FontWeight.w700,
        fontSize: 21,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      filled: true,
      fillColor: dark ? const Color(0xff2e3236) : cream,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 54),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          fontFamily: 'NotoSC',
        ),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(minimumSize: const Size.square(48)),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
    ),
    dividerColor: colors.outlineVariant,
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}

extension PaperColors on BuildContext {
  ColorScheme get colors => Theme.of(this).colorScheme;
  bool get still => MediaQuery.disableAnimationsOf(this);
  bool get large => MediaQuery.textScalerOf(this).scale(16) > 21;
}

class PageWidth extends StatelessWidget {
  const PageWidth(this.child, {super.key, this.max = 650});
  final Widget child;
  final double max;
  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: max),
      child: child,
    ),
  );
}

void notice(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(SnackBar(content: Text(text)));
}
