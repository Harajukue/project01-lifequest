import 'package:flutter/material.dart';

const kCategories = ['Health', 'Study', 'Fitness', 'Personal', 'Finance', 'Other'];

const kCategoryIcons = {
  'Health': Icons.favorite_outline,
  'Study': Icons.menu_book_outlined,
  'Fitness': Icons.fitness_center,
  'Personal': Icons.self_improvement,
  'Finance': Icons.savings_outlined,
  'Other': Icons.star_outline,
};

const kPaletteColors = [
  '#E53935', '#D81B60', '#8E24AA', '#3949AB',
  '#1E88E5', '#00ACC1', '#00897B', '#43A047',
  '#F4511E', '#FB8C00', '#FDD835', '#6D4C41',
];

const kFrequencyDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const kWeekdayAbbr    = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'];

Color hexToColor(String hex) {
  final h = hex.replaceAll('#', '');
  return Color(int.parse('FF$h', radix: 16));
}

String todayIso() {
  final now = DateTime.now();
  return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
}

String dayAbbr(DateTime dt) {
  const abbrs = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  return abbrs[dt.weekday - 1];
}
