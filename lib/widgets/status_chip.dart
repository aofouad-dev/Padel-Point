import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../services/format_helper.dart';

// Coloured label for a booking status
class StatusChip extends StatelessWidget {
  final String status;

  const StatusChip({super.key, required this.status});

  Color get _color {
    if (status == 'confirmed') return AppColors.primary;
    if (status == 'cancelled') return Colors.red;
    return Colors.orange; // pending
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _color.withAlpha(30),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _color),
      ),
      child: Text(
        capitalize(status),
        style: TextStyle(color: _color, fontWeight: FontWeight.bold),
      ),
    );
  }
}
