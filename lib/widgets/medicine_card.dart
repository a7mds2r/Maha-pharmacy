import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/localization/app_localizations.dart';
import '../../core/constants/app_constants.dart';
import '../core/theme/app_colors.dart';
import '../models/medicine.dart';
import '../screens/product_details/product_details_screen.dart';
import '../state/app_state.dart';
import '../state/cart_state.dart';
import 'status_badge.dart';

class MedicineCard extends StatelessWidget {
  final Medicine medicine;

  const MedicineCard({
    super.key,
    required this.medicine,
  });

  @override
  Widget build(BuildContext context) {
    final isArabic = context.watch<AppState>().isArabic;
    final cartState = context.watch<CartState>();
    final currentQty = cartState.getQuantity(medicine.id);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0x1217231E),
          width: 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A105B45),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ProductDetailsScreen(medicine: medicine),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Badges Wrap (Prevents any horizontal overflow on narrow screens)
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: [
                    if (medicine.isRxRequired)
                      StatusBadge(
                        type: BadgeType.rxRequired,
                        label: isArabic ? 'وصفة Rx' : 'Rx',
                      ),
                    StatusBadge(
                      type: medicine.inStock
                          ? BadgeType.inStock
                          : BadgeType.outOfStock,
                      label: medicine.inStock
                          ? (isArabic ? 'متوفر' : 'In Stock')
                          : (isArabic ? 'غير متوفر' : 'Out'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Product Image with Hero Transition
                Expanded(
                  child: Center(
                    child: Hero(
                      tag: 'med-img-${medicine.id}',
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: const Color(0x1417231E),
                          ),
                        ),
                        // One consistent package drawing for every product:
                        // no brand, no lettering, same framing and palette, so
                        // the grid reads evenly.
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.asset(
                            medicine.cardImage,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => const Center(
                              child: Icon(
                                Icons.medication_rounded,
                                size: 48,
                                color: AppColors.secondary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Manufacturer Tag
                Text(
                  medicine.manufacturer,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppColors.outline,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),

                // Trade Name
                Text(
                  medicine.localizedName(isArabic),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface,
                    height: 1.25,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),

                // Scientific Molecule
                Text(
                  medicine.localizedMolecule(isArabic),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                    color: AppColors.onSurfaceVariant,
                    height: 1.2,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),

                // Pricing
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      medicine.price.money,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 3),
                    Text(
                      context.tr('currency'),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    if (medicine.oldPrice != null) ...[
                      const SizedBox(width: 6),
                      Text(
                        medicine.oldPrice!.money,
                        style: const TextStyle(
                          fontSize: 11,
                          decoration: TextDecoration.lineThrough,
                          color: AppColors.outline,
                        ),
                      ),
                    ],
                  ],
                  ),
                ),
                const SizedBox(height: 8),

                // Interactive Add / Stepper
                if (currentQty > 0)
                  Container(
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildCircleBtn(
                          icon: Icons.remove,
                          onTap: () => cartState.decrementQuantity(medicine.id),
                          isPrimary: false,
                        ),
                        Text(
                          currentQty.toString(),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.onSurface,
                          ),
                        ),
                        _buildCircleBtn(
                          icon: Icons.add,
                          onTap: () => cartState.incrementQuantity(medicine.id),
                          isPrimary: true,
                        ),
                      ],
                    ),
                  )
                else
                  SizedBox(
                    height: 36,
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brandMagenta,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.zero,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () {
                        cartState.addToCart(medicine);
                        ScaffoldMessenger.of(context).hideCurrentSnackBar();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: AppColors.primary,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            content: Row(
                              children: [
                                const Icon(
                                  Icons.check_circle_rounded,
                                  color: Colors.white,
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    '${medicine.localizedName(isArabic)} - ${context.tr('item_added_to_cart')}',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.add_shopping_cart_rounded,
                            color: Colors.white,
                            size: 16,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            context.tr('add_to_order'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCircleBtn({
    required IconData icon,
    required VoidCallback onTap,
    required bool isPrimary,
  }) {
    return Material(
      color: isPrimary ? AppColors.primary : AppColors.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(8),
      elevation: isPrimary ? 0 : 0.5,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: SizedBox(
          width: 28,
          height: 28,
          child: Icon(
            icon,
            size: 16,
            color: isPrimary ? AppColors.onPrimary : AppColors.onSurface,
          ),
        ),
      ),
    );
  }
}

