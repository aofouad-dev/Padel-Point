import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../models/court.dart';
import '../services/format_helper.dart';

// One court in a list
class CourtCard extends StatelessWidget {
  final Court court;
  final VoidCallback onTap;
  final Widget? trailing; // the admin passes edit / delete buttons here

  const CourtCard({
    super.key,
    required this.court,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: AppColors.light,
          child: const Icon(Icons.sports_tennis, color: AppColors.primary),
        ),
        title: Text(
          court.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('${court.city} - ${court.district}'),
        trailing: trailing ??
            Text(
              '${formatPrice(court.pricePerHour)}/hr',
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
      ),
    );
  }
}
