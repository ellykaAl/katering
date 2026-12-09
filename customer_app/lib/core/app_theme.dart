import 'package:flutter/material.dart';
import 'app_background.dart';

// ---------- Palet warna ----------
const Color kCream = Color(0xFFF2F6FD);
const Color kSurface = Colors.white;
const Color kPrimary = Color(0xFF2F6BCB); // biru utama (tombol, harga, judul)
const Color kPrimaryLight = Color(0xFF5B93E8); // biru muda untuk gradasi
const Color kPrimaryDark = Color(0xFF1E4C9A);
const Color kSageLight = Color(0xFFDCE8FA); // biru sangat muda (latar ikon)
const Color kSage50 = Color(0xFFF0F5FD);
const Color kAccent = Color(0xFFD9607E); // pink, senada dengan latar
const Color kAccentLight = Color(0xFFFCE4EA);
const Color kTextDark = Color(0xFF252B3A);
const Color kTextMuted = Color(0xFF636B7D);
const Color kBorder = Color(0xFFE0E8F5);
const Color kBorderStrong = Color(0xFFC3D0E6);

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: kPrimary,
    brightness: Brightness.light,
  ).copyWith(
    primary: kPrimary,
    onPrimary: Colors.white,
    primaryContainer: kSageLight,
    onPrimaryContainer: kPrimaryDark,
    secondary: kAccent,
    onSecondary: Colors.white,
    secondaryContainer: kAccentLight,
    onSecondaryContainer: const Color(0xFF8A2846),
    surface: kSurface,
    onSurface: kTextDark,
    surfaceContainerLow: kSurface,
    surfaceContainerLowest: kSurface,
    outline: kBorderStrong,
    outlineVariant: kBorder,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    // Transparan supaya gambar latar (AppBackground) terlihat di semua halaman.
    scaffoldBackgroundColor: Colors.transparent,
    pageTransitionsTheme: PageTransitionsTheme(
      builders: {
        for (final platform in TargetPlatform.values)
          platform: const AppPageTransitionsBuilder(),
      },
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      foregroundColor: kTextDark,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: kTextDark,
        fontSize: 20,
        fontWeight: FontWeight.w700,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 48),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 48),
        foregroundColor: kPrimary,
        side: const BorderSide(color: kBorderStrong),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: kPrimary,
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ),
    chipTheme: const ChipThemeData(
      shape: StadiumBorder(),
      side: BorderSide(color: kBorder),
      backgroundColor: kSurface,
      selectedColor: kSageLight,
      labelStyle: TextStyle(color: kTextDark, fontWeight: FontWeight.w500),
      padding: EdgeInsets.symmetric(horizontal: 6),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: kSurface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: kSageLight,
      height: 68,
      labelTextStyle: WidgetStateProperty.resolveWith<TextStyle?>((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontSize: 12,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: selected ? kPrimaryDark : kTextMuted,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith<IconThemeData?>((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(color: selected ? kPrimaryDark : kTextMuted);
      }),
    ),
    navigationRailTheme: const NavigationRailThemeData(
      backgroundColor: kSurface,
      indicatorColor: kSageLight,
      selectedIconTheme: IconThemeData(color: kPrimaryDark),
      unselectedIconTheme: IconThemeData(color: kTextMuted),
      selectedLabelTextStyle: TextStyle(
        color: kPrimaryDark,
        fontSize: 12,
        fontWeight: FontWeight.w700,
      ),
      unselectedLabelTextStyle: TextStyle(
        color: kTextMuted,
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: kTextDark,
      contentTextStyle: const TextStyle(color: Colors.white),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    dividerTheme: const DividerThemeData(color: kBorder, space: 1),
    badgeTheme: const BadgeThemeData(
      backgroundColor: kAccent,
      textColor: Colors.white,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: kPrimary),
  );
}

OutlineInputBorder _inputBorder(Color color, [double width = 1]) {
  return OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: BorderSide(color: color, width: width),
  );
}

/// Gaya kolom isian yang seragam di seluruh aplikasi.
InputDecoration appInputDecoration({
  String? label,
  String? hint,
  IconData? icon,
  Widget? suffix,
}) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    prefixIcon: icon != null ? Icon(icon, size: 20) : null,
    suffixIcon: suffix,
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    border: _inputBorder(kBorderStrong),
    enabledBorder: _inputBorder(kBorderStrong),
    focusedBorder: _inputBorder(kPrimary, 1.6),
    errorBorder: _inputBorder(Colors.red.shade400),
    focusedErrorBorder: _inputBorder(Colors.red.shade400, 1.6),
  );
}