import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

enum PharmacyLogoVariant {
  iconOnly,
  horizontal,
  vertical,
  brandOnly,
}

/// Official brand logo and emblem widget for Dr. Maha Ahmed Soliman Pharmacy.
/// Uses the custom brand assets (heart with mortar/pestle and leaves).
class PharmacyLogo extends StatelessWidget {
  final double size;
  final PharmacyLogoVariant variant;
  final bool isDark;
  final bool showSubtitle;

  const PharmacyLogo({
    super.key,
    this.size = 40.0,
    this.variant = PharmacyLogoVariant.horizontal,
    this.isDark = false,
    this.showSubtitle = true,
  });

  @override
  Widget build(BuildContext context) {
    // 1. Monochrome brand mark. The magenta artwork stays on the app icon and
    // the splash; inside the app the mark is a single calm tone so it sits on
    // a white header without reading as a heavy block.
    // The pharmacy's own artwork, used exactly as supplied: no tint, no
    // recolour, no crop to the mark. Only the corner radius is chrome.
    final emblem = ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.2),
      child: Image.asset(
        'assets/images/maha_pharmacy_official_artwork.jpg',
        width: size,
        height: size,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => Image.asset(
          'assets/images/maha_pharmacy_official_artwork.jpg',
          width: size,
          height: size,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => Icon(Icons.local_pharmacy_rounded,
              size: size * 0.8, color: AppColors.primary),
        ),
      ),
    );

    if (variant == PharmacyLogoVariant.iconOnly) {
      return SizedBox(
        width: size,
        height: size,
        child: emblem,
      );
    }

    if (variant == PharmacyLogoVariant.brandOnly) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.18),
        child: Image.asset(
          'assets/images/maha_pharmacy_official_artwork.jpg',
          width: size * 2.2,
          height: size * 2.2,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => Image.asset(
            'assets/images/maha_pharmacy_official_artwork.jpg',
            width: size * 2.2,
            height: size * 2.2,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => Image.asset(
              'assets/images/maha_pharmacy_brand_logo.png',
              width: size * 2.2,
              height: size * 2.2,
              fit: BoxFit.contain,
            ),
          ),
        ),
      );
    }

    if (variant == PharmacyLogoVariant.vertical) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(size * 0.18),
            child: Image.asset(
              'assets/images/maha_pharmacy_official_artwork.jpg',
              width: size * 2.2,
              height: size * 2.2,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => Image.asset(
                'assets/images/maha_pharmacy_official_artwork.jpg',
                width: size * 2.2,
                height: size * 2.2,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => Image.asset(
                  'assets/images/maha_pharmacy_brand_logo.png',
                  width: size * 2.2,
                  height: size * 2.2,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
          if (showSubtitle) ...[
            const SizedBox(height: 6),
            Text(
              'صيدلية د. مها سليمان',
              style: TextStyle(
                fontFamily: 'IBMPlexSansArabic',
                fontSize: size * 0.32,
                fontWeight: FontWeight.w800,
                color: isDark ? AppColors.primaryFixed : AppColors.primary,
                height: 1.15,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'قرية بساط كريم الدين',
              style: TextStyle(
                fontSize: size * 0.22,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white70 : AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ],
      );
    }

    final primaryTextColor = isDark ? Colors.white : AppColors.primary;
    final subtitleColor = isDark ? Colors.white70 : AppColors.onSurfaceVariant;

    final textColumn = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'صيدلية د. مها سليمان',
          style: TextStyle(
            fontFamily: 'IBMPlexSansArabic',
            fontSize: size * 0.34,
            fontWeight: FontWeight.w800,
            color: primaryTextColor,
            height: 1.15,
          ),
        ),
        if (showSubtitle) ...[
          const SizedBox(height: 2),
          Text(
            'قرية بساط كريم الدين',
            style: TextStyle(
              fontSize: size * 0.22,
              fontWeight: FontWeight.w600,
              color: subtitleColor,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ],
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        emblem,
        SizedBox(width: size * 0.25),
        textColumn,
      ],
    );
  }
}
