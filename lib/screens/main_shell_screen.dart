import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/localization/app_localizations.dart';
import '../core/theme/app_colors.dart';
import '../state/app_state.dart';
import '../state/cart_state.dart';
import '../state/order_state.dart';
import '../widgets/app_top_header.dart';
import 'cart/cart_screen.dart';
import 'catalog/catalog_screen.dart';
import 'home/home_screen.dart';
import 'onboarding/onboarding_screen.dart';
import 'tracking/order_tracking_screen.dart';

class MainShellScreen extends StatelessWidget {
  const MainShellScreen({super.key});

  final List<Widget> _screens = const [
    HomeScreen(),
    CatalogScreen(),
    CartScreen(),
    OrderTrackingScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final cartState = context.watch<CartState>();
    final orderState = context.watch<OrderState>();
    final hasActiveOrder = orderState.activeOrder != null;

    // If first launch / onboarding not completed, present onboarding
    if (!appState.hasCompletedOnboarding) {
      return const OnboardingScreen();
    }

    final currentIndex = appState.currentTabIndex;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: AppColors.background,
      appBar: const AppTopHeader(),
      body: IndexedStack(
        index: currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest.withValues(alpha: 0.98),
          border: const Border(
            top: BorderSide(
              color: Color(0x1017231E),
              width: 1,
            ),
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x10105B45),
              blurRadius: 16,
              offset: Offset(0, -3),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(
                  context: context,
                  index: 0,
                  icon: Icons.home_outlined,
                  activeIcon: Icons.home_rounded,
                  label: context.tr('nav_home'),
                  isSelected: currentIndex == 0,
                  onTap: () => appState.setTab(0),
                ),
                _buildNavItem(
                  context: context,
                  index: 1,
                  icon: Icons.medical_services_outlined,
                  activeIcon: Icons.medical_services_rounded,
                  label: context.tr('nav_catalog'),
                  isSelected: currentIndex == 1,
                  onTap: () => appState.setTab(1),
                ),
                _buildNavItem(
                  context: context,
                  index: 2,
                  icon: Icons.shopping_bag_outlined,
                  activeIcon: Icons.shopping_bag_rounded,
                  label: context.tr('nav_cart'),
                  isSelected: currentIndex == 2,
                  badgeCount: cartState.totalItemCount,
                  onTap: () => appState.setTab(2),
                ),
                _buildNavItem(
                  context: context,
                  index: 3,
                  icon: Icons.assignment_outlined,
                  activeIcon: Icons.assignment_turned_in_rounded,
                  label: context.tr('nav_orders'),
                  isSelected: currentIndex == 3,
                  badgeCount: hasActiveOrder ? 1 : 0,
                  onTap: () => appState.setTab(3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required BuildContext context,
    required int index,
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    int badgeCount = 0,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(
          horizontal: isSelected ? 8 : 4,
          vertical: 5,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.brandMagenta.withValues(alpha: 0.12)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  isSelected ? activeIcon : icon,
                  size: 21,
                  color: isSelected ? AppColors.brandMagenta : AppColors.outline,
                ),
                if (badgeCount > 0)
                  Positioned(
                    top: -4,
                    right: -6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 1.5,
                      ),
                      decoration: BoxDecoration(
                        color: index == 3
                            ? const Color(0xFF25D366)
                            : AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 14,
                        minHeight: 14,
                      ),
                      child: Center(
                        child: index == 3
                            ? const Icon(Icons.check_rounded,
                                size: 9, color: Colors.white)
                            : Text(
                                badgeCount.toString(),
                                style: const TextStyle(
                                  color: AppColors.tertiaryFixed,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                      ),
                    ),
                  ),
              ],
            ),
            if (isSelected) ...[
              const SizedBox(width: 4),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.brandMagenta,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

