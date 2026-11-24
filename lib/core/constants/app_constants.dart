import 'package:flutter/material.dart';

class AppConstants {
  AppConstants._();

  static const appName = 'BUTCORA';
  static const locale = 'tr_TR';
  static const currencySymbol = '₺';

  static const fontFamily = 'Poppins'; // assets/fonts altında gömülü
  static const radius = 16.0;
}

class AppColors {
  AppColors._();

  static const primary = Color(0xFF0F766E); // koyu zümrüt yeşili
  static const accent = Color(0xFFF59E0B); // altın
  static const income = Color(0xFF16A34A);
  static const expense = Color(0xFFDC2626);
  static const warning = Color(0xFFF97316); // bütçe %80

  /// Hesap ve kategori renk seçenekleri (ARGB).
  static const palette = <int>[
    0xFF0F766E, 0xFF22C55E, 0xFF14B8A6, 0xFF0EA5E9, 0xFF3B82F6, 0xFF6366F1,
    0xFF8B5CF6, 0xFFEC4899, 0xFFEF4444, 0xFFF97316, 0xFFF59E0B, 0xFFEAB308,
    0xFF64748B, 0xFF78716C,
  ];
}
