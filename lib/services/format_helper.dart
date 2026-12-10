import 'package:flutter/material.dart';

// Small helpers to show dates, times and prices the same way everywhere

// 2026-12-08
String formatDate(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

// 18:00
String formatTime(TimeOfDay time) {
  final hour = time.hour.toString().padLeft(2, '0');
  final minute = time.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}

// EGP 150
String formatPrice(double price) {
  return 'EGP ${price.toStringAsFixed(0)}';
}

// pending -> Pending
String capitalize(String text) {
  if (text.isEmpty) return text;
  return text[0].toUpperCase() + text.substring(1);
}

const List<String> weekDayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const List<String> monthNames = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
];

// Thu, 10 Dec 2026
String formatLongDate(DateTime date) {
  return '${weekDayNames[date.weekday - 1]}, ${date.day} '
      '${monthNames[date.month - 1]} ${date.year}';
}
