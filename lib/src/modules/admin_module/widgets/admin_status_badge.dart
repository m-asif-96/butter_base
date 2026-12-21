import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

/// Order / payment status pill matching shopify-custom status-badge component.
class AdminStatusBadge extends StatelessWidget {
  const AdminStatusBadge({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    switch (status.toLowerCase()) {
      case 'paid':
      case 'delivered':
      case 'confirmed':
        bg = AppColors.successSoft;
        fg = AppColors.success;
        break;
      case 'baking':
      case 'pending':
        bg = AppColors.warningSoft;
        fg = AppColors.warning;
        break;
      case 'cancelled':
      case 'unpaid':
        bg = AppColors.errorSoft;
        fg = AppColors.error;
        break;
      default:
        bg = AppColors.surfaceCream;
        fg = AppColors.textSecondary;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
          color: fg,
        ),
      ),
    );
  }
}
