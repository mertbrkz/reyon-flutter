import 'package:flutter/material.dart';

ThemeData archiveTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final paper = Color(dark ? 0xff101a16 : 0xfff7f8f3);
  final panel = Color(dark ? 0xff1b2923 : 0xffffffff);
  final ink = Color(dark ? 0xfff2f2e9 : 0xff17202c);
  final blue = Color(dark ? 0xffa4dfae : 0xff175336);
  final rule = Color(dark ? 0xff374b40 : 0xffd5dfd5);
  final scheme = ColorScheme.fromSeed(seedColor: blue, brightness: brightness)
      .copyWith(
        primary: blue,
        onPrimary: dark ? const Color(0xff10251a) : Colors.white,
        surface: paper,
        onSurface: ink,
        surfaceContainer: panel,
        onSurfaceVariant: Color(dark ? 0xffb7c9bd : 0xff506158),
        outlineVariant: rule,
        secondaryContainer: dark
            ? const Color(0xff2b4936)
            : const Color(0xffdceede),
      );
  const shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(13)),
  );
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    fontFamily: 'Space Grotesk',
    colorScheme: scheme,
    scaffoldBackgroundColor: paper,
    dividerColor: rule,
    appBarTheme: AppBarTheme(
      backgroundColor: paper,
      foregroundColor: ink,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: panel,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(13),
        side: BorderSide(color: rule),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: shape,
        minimumSize: const Size(48, 48),
        textStyle: const TextStyle(
          fontFamily: 'Space Grotesk',
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: shape,
        foregroundColor: ink,
        side: BorderSide(color: rule),
        minimumSize: const Size(48, 48),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: shape,
      side: BorderSide(color: rule),
      backgroundColor: paper,
      selectedColor: scheme.secondaryContainer,
      labelStyle: TextStyle(color: ink, fontSize: 13),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: panel,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide(color: rule),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide(color: rule),
      ),
    ),
  );
}

extension ArchivePalette on BuildContext {
  ColorScheme get colors => Theme.of(this).colorScheme;
}
