import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../models/occasion.dart';

/// Slim strip at the top of home while an occasion is live.
///
/// It is one line tall on purpose: the hero number stays fully visible below
/// it, and it scrolls away with the page. It tints only itself, never the app
/// chrome, and it disappears on its own when the occasion ends because the
/// state stops reporting one.
class OccasionBanner extends StatelessWidget {
  const OccasionBanner({
    super.key,
    required this.occasion,
    required this.isArabic,
    required this.onDismiss,
  });

  final Occasion occasion;
  final bool isArabic;
  final VoidCallback onDismiss;

  Color get _tint {
    final hex = occasion.tintHex.replaceAll('#', '').trim();
    if (hex.length == 6) {
      final value = int.tryParse(hex, radix: 16);
      if (value != null) return Color(0xFF000000 | value);
    }
    return AppColors.accent;
  }

  @override
  Widget build(BuildContext context) {
    final tint = _tint;
    final message = occasion.message(isArabic).trim();
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 6, 8),
      decoration: BoxDecoration(
        color: tint.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppTheme.radiusChip),
        border: Border.all(color: tint.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Icon(Icons.auto_awesome_rounded, size: 16, color: tint),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message.isEmpty
                  ? occasion.name(isArabic)
                  : '${occasion.name(isArabic)} · $message',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.onSurface,
              ),
            ),
          ),
          InkResponse(
            onTap: onDismiss,
            radius: 18,
            child: const Padding(
              padding: EdgeInsets.all(6),
              child: Icon(Icons.close_rounded,
                  size: 16, color: AppColors.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}
