import 'package:flutter/material.dart';

/// ═══════════════════════════════════════════════
/// App এর সব constant একজায়গায়
/// Category, Priority এর color, icon ইত্যাদি
/// ═══════════════════════════════════════════════

// ── Hive Box Names ──
class HiveBoxes {
  static const String tasks = 'tasks_box';
  static const String settings = 'settings_box';
}

// ── Settings Keys ──
class SettingsKeys {
  static const String isDarkMode = 'is_dark_mode';
}

// ── Categories ──
class AppCategories {
  static const List<String> all = [
    'Work',
    'Personal',
    'Shopping',
    'Health',
    'Study',
    'Other',
  ];
}

// ── Category Colors ──
class CategoryColors {
  static const Map<String, Color> colors = {
    'Work': Color(0xFF5B67CA),
    'Personal': Color(0xFFFF6B6B),
    'Shopping': Color(0xFF4ECDC4),
    'Health': Color(0xFF45B7D1),
    'Study': Color(0xFFF9CA24),
    'Other': Color(0xFF95A5A6),
  };

  static Color getColor(String category) {
    return colors[category] ?? const Color(0xFF95A5A6);
  }
}

// ── Category Icons ──
class CategoryIcons {
  static const Map<String, IconData> icons = {
    'Work': Icons.work_rounded,
    'Personal': Icons.person_rounded,
    'Shopping': Icons.shopping_cart_rounded,
    'Health': Icons.favorite_rounded,
    'Study': Icons.menu_book_rounded,
    'Other': Icons.more_horiz_rounded,
  };

  static IconData getIcon(String category) {
    return icons[category] ?? Icons.more_horiz_rounded;
  }
}

// ── Priority Colors ──
class PriorityColors {
  static const Color low = Color(0xFF4CAF50);
  static const Color medium = Color(0xFFFF9800);
  static const Color high = Color(0xFFE53935);
}