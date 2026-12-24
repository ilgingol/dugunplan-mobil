import 'package:flutter/material.dart';

/// P01 renk çekirdeği ve P-3.7 bileşen temaları.
abstract final class Palette {
  static const ivory = Color(0xfffcf9f6);
  static const burgundy = Color(0xff652e42);
  static const ink = Color(0xff282428);
  static const muted = Color(0xff6b6266);
  static const gold = Color(0xffb88b4c);
  static const card = Color(0xffffffff);
  static const cardLine = Color(0xffece3e6);
  static const fieldFill = Color(0xfff6f1ef);
  static const fieldIcon = Color(0xff8a6f78);
  static const error = Color(0xffa32d2d);
  static const errorBox = Color(0xfffbeeee);
  static const errorText = Color(0xff791f1f);
  static const noteBox = Color(0xfff7efe3);
  static const noteText = Color(0xff6e5226);
  static const chipBox = Color(0xfff3e7d4);
  static const selectedBox = Color(0xfffbf4f6);
  static const divider = Color(0xfff0e8ea);

  // P-4.7
  static const success = Color(0xff3b6d11);
  static const skeleton = Color(0xfff1ebe9);
  static const lockedLine = Color(0xffd9cfd2);

  // P-5.6
  static const softIcon = Color(0xffb9aeb2);
  static const soonBox = Color(0xffefeaec);
  static const nextLine = Color(0xffe6d3b3);
  static const nextTint = Color(0xfffffbf4);
  static const dueText = Color(0xff8a5a1e);
  static const lateLine = Color(0xffebc9c9);
  static const lateTint = Color(0xfffff7f7);
  static const declined = Color(0xffc98a8a);

  // P-6.5: kategori renkleri (Mekân burgundy, Yemek gold, Kıyafet declined).
  static const catPhoto = Color(0xff5e7c8a);
  static const catMusic = Color(0xff8a6f9e);
  static const catFlowers = Color(0xff7a9a6a);
  static const catInvitation = Color(0xffd9b88f);
  static const catOther = Color(0xff9a8f94);

  // P-6.12: yalnız S08 özet kartının geçişli zemini.
  static const heroTop = Color(0xff7a3a52);
  static const heroBottom = Color(0xff4f2234);

  // P-7.5: "Geliyor" zemini; heroYes ve heroNo yalnız S10 özet kartında.
  static const yesBox = Color(0xffeaf2e3);
  static const heroYes = Color(0xffa9cc8c);
  static const heroNo = Color(0xffe3a9a9);
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: Palette.burgundy)
      .copyWith(primary: Palette.burgundy, error: Palette.error);
  const pill = StadiumBorder();
  const minSize = Size(double.infinity, 48);
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: Palette.ivory,
    colorScheme: scheme,
    appBarTheme: const AppBarTheme(
      backgroundColor: Palette.ivory,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      elevation: 0,
      foregroundColor: Palette.ink,
      titleTextStyle: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w500,
        color: Palette.ink,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Palette.fieldFill,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      prefixIconColor: Palette.fieldIcon,
      suffixIconColor: Palette.fieldIcon,
      helperStyle: const TextStyle(fontSize: 12, color: Palette.muted),
      errorStyle: const TextStyle(fontSize: 12, color: Palette.error),
      helperMaxLines: 3,
      errorMaxLines: 3,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Palette.burgundy, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Palette.error, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Palette.error, width: 1.5),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(minSize),
        shape: const WidgetStatePropertyAll(pill),
        textStyle: const WidgetStatePropertyAll(
          TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
        foregroundColor: const WidgetStatePropertyAll(Colors.white),
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? Palette.burgundy.withValues(alpha: .5)
              : Palette.burgundy,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(minSize),
        shape: const WidgetStatePropertyAll(pill),
        textStyle: const WidgetStatePropertyAll(
          TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? Palette.burgundy.withValues(alpha: .5)
              : Palette.burgundy,
        ),
        side: WidgetStateProperty.resolveWith(
          (states) => BorderSide(
            color: states.contains(WidgetState.disabled)
                ? Palette.burgundy.withValues(alpha: .5)
                : Palette.burgundy,
          ),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
        textStyle: const WidgetStatePropertyAll(
          TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? Palette.burgundy.withValues(alpha: .5)
              : Palette.burgundy,
        ),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Palette.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      titleTextStyle: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w500,
        color: Palette.ink,
      ),
    ),
  );
}
