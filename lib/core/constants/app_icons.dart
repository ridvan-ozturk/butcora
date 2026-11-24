import 'package:flutter/material.dart';

/// Veritabanında ikonlar string anahtar olarak saklanır (IconData kaydetmek
/// release derlemesinde ikon tree-shaking'ini bozar).
class AppIcons {
  AppIcons._();

  static const Map<String, IconData> all = {
    'wallet': Icons.account_balance_wallet_rounded,
    'bank': Icons.account_balance_rounded,
    'card': Icons.credit_card_rounded,
    'cart': Icons.shopping_cart_rounded,
    'restaurant': Icons.restaurant_rounded,
    'bus': Icons.directions_bus_rounded,
    'receipt': Icons.receipt_long_rounded,
    'home': Icons.home_rounded,
    'movie': Icons.movie_rounded,
    'health': Icons.favorite_rounded,
    'clothes': Icons.checkroom_rounded,
    'subscriptions': Icons.subscriptions_rounded,
    'work': Icons.work_rounded,
    'laptop': Icons.laptop_mac_rounded,
    'tv': Icons.live_tv_rounded,
    'music': Icons.music_note_rounded,
    'gym': Icons.fitness_center_rounded,
    'cloud': Icons.cloud_rounded,
    'beach': Icons.beach_access_rounded,
    'shield': Icons.shield_rounded,
  };

  static IconData of(String key) => all[key] ?? Icons.category_rounded;
}
