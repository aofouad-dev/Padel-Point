import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

// The PadelPoint logo. onDark = white text for dark green backgrounds.
class PadelLogo extends StatelessWidget {
  final bool onDark;

  const PadelLogo({super.key, this.onDark = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(9),
          ),
          child: const Icon(Icons.sports_tennis, color: Colors.white, size: 20),
        ),
        const SizedBox(width: 8),
        Text(
          'PadelPoint',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: onDark ? Colors.white : AppColors.dark,
          ),
        ),
      ],
    );
  }
}
