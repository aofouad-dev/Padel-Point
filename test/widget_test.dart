import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:padel_point/services/format_helper.dart';

// Simple tests for the helper functions
void main() {
  test('formatDate adds leading zeros', () {
    expect(formatDate(DateTime(2026, 3, 7)), '2026-03-07');
  });

  test('formatTime adds leading zeros', () {
    expect(formatTime(const TimeOfDay(hour: 9, minute: 5)), '09:05');
  });

  test('formatPrice shows EGP', () {
    expect(formatPrice(150), 'EGP 150');
  });

  test('capitalize', () {
    expect(capitalize('pending'), 'Pending');
  });
}
