import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

// Player / Admin switch at the top of the login form
class RoleToggle extends StatelessWidget {
  final String selectedRole; // 'player' or 'admin'
  final ValueChanged<String> onChanged;

  const RoleToggle({
    super.key,
    required this.selectedRole,
    required this.onChanged,
  });

  Widget _tab(String role, String label, IconData icon) {
    final isSelected = selectedRole == role;
    return Expanded(
      child: GestureDetector(
        onTap: () => onChanged(role),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: isSelected
                ? [const BoxShadow(color: Colors.black12, blurRadius: 4)]
                : [],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon,
                  size: 16,
                  color: isSelected ? AppColors.primary : AppColors.grey),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isSelected ? AppColors.text : AppColors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          _tab('player', 'Player', Icons.person_outline),
          _tab('admin', 'Admin', Icons.shield_outlined),
        ],
      ),
    );
  }
}
