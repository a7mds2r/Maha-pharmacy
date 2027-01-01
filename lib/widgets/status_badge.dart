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
      case BadgeType.verified:
      case BadgeType.freeDelivery:
        bg = AppColors.accent.withValues(alpha: 0.13);
        fg = AppColors.accent;
        defaultIcon = type == BadgeType.rxRequired
            ? Icons.medical_services_rounded
            : type == BadgeType.verified
                ? Icons.verified_user_rounded
                : Icons.electric_bike_rounded;
        break;
      case BadgeType.inStock:
        bg = AppColors.accent.withValues(alpha: 0.13);
        fg = AppColors.accent;
        defaultIcon = Icons.check_circle_rounded;
        break;
      case BadgeType.outOfStock:
        bg = AppColors.errorContainer;
        fg = AppColors.onErrorContainer;
        defaultIcon = Icons.cancel_rounded;
        break;
      case BadgeType.chronicCare:
      case BadgeType.coldChain:
        bg = AppColors.surfaceContainerHigh;
        fg = AppColors.onSurfaceVariant;
        defaultIcon = type == BadgeType.chronicCare
            ? Icons.autorenew_rounded
            : Icons.ac_unit_rounded;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: fg.withValues(alpha: 0.22)),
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

