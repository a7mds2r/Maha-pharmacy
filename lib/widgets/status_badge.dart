import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

enum BadgeType {
  rxRequired,
  inStock,
  outOfStock,
  chronicCare,
  coldChain,
  freeDelivery,
  verified,
}

class StatusBadge extends StatelessWidget {
  final BadgeType type;
  final String label;
  final IconData? icon;

  const StatusBadge({
    super.key,
    required this.type,
    required this.label,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    IconData defaultIcon;

    switch (type) {
      case BadgeType.rxRequired:
        bg = AppColors.tertiaryFixed;
        fg = AppColors.onTertiaryFixedVariant;
        defaultIcon = Icons.medical_services_rounded;
        break;
      case BadgeType.inStock:
        bg = AppColors.secondaryContainer;
        fg = AppColors.onSecondaryContainer;
        defaultIcon = Icons.check_circle_rounded;
        break;
      case BadgeType.outOfStock:
        bg = AppColors.errorContainer;
        fg = AppColors.onErrorContainer;
        defaultIcon = Icons.cancel_rounded;
        break;
      case BadgeType.chronicCare:
        bg = AppColors.secondaryFixed;
        fg = AppColors.onSecondaryFixed;
        defaultIcon = Icons.autorenew_rounded;
        break;
      case BadgeType.coldChain:
        bg = const Color(0xFFE0F2FE);
        fg = const Color(0xFF0369A1);
        defaultIcon = Icons.ac_unit_rounded;
        break;
      case BadgeType.freeDelivery:
        bg = AppColors.tertiaryFixed;
        fg = AppColors.onTertiaryFixed;
        defaultIcon = Icons.electric_bike_rounded;
        break;
      case BadgeType.verified:
        bg = AppColors.primaryFixed;
        fg = AppColors.onPrimaryFixed;
        defaultIcon = Icons.verified_user_rounded;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon ?? defaultIcon,
            size: 13,
            color: fg,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: fg,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}

