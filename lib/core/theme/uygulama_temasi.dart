import 'package:flutter/material.dart';

abstract final class UygulamaRenkleri {
  static const ana = Color(0xFF176B5B);
  static const ikincil = Color(0xFF4F7C73);
  static const vurgu = Color(0xFFF1A85B);
  static const arkaPlan = Color(0xFFF7F8F5);
  static const hata = Color(0xFFB3261E);
}

abstract final class UygulamaTemasi {
  static ThemeData get acik {
    final renkSemasi = ColorScheme.fromSeed(
      seedColor: UygulamaRenkleri.ana,
      primary: UygulamaRenkleri.ana,
      secondary: UygulamaRenkleri.ikincil,
      error: UygulamaRenkleri.hata,
      surface: Colors.white,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: renkSemasi,
      scaffoldBackgroundColor: UygulamaRenkleri.arkaPlan,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFD7DED9)),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      appBarTheme: const AppBarTheme(centerTitle: false),
    );
  }
}
