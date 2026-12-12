import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../models/reservation.dart';
import 'status_chip.dart';

// One booking in a list
class ReservationTile extends StatelessWidget {
  final Reservation reservation;
  final bool showUserName; // the admin also sees who booked
  final VoidCallback onTap;

  const ReservationTile({
    super.key,
    required this.reservation,
    required this.onTap,
    this.showUserName = false,
  });

  @override
  Widget build(BuildContext context) {
    String subtitle =
        '${reservation.date}  |  ${reservation.startTime} - ${reservation.endTime}';
    if (showUserName) {
      subtitle += '\nBy ${reservation.userName}';
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        onTap: onTap,
        isThreeLine: showUserName,
        leading: CircleAvatar(
          backgroundColor: AppColors.light,
          child: const Icon(Icons.event, color: AppColors.primary),
        ),
        title: Text(
          reservation.courtName ?? 'Court',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(subtitle),
        trailing: StatusChip(status: reservation.status),
      ),
    );
  }
}
