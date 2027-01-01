import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/localization/app_localizations.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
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
        decoration: const BoxDecoration(
          color: AppColors.background,
          border: Border(top: BorderSide(color: AppColors.hairline)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 62,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(
                  icon: Icons.home_outlined,
                  label: context.tr('nav_home'),
                  selected: currentIndex == 0,
                  onTap: () => appState.setTab(0),
                ),
                _NavItem(
                  icon: Icons.grid_view_outlined,
                  label: context.tr('nav_catalog'),
                  selected: currentIndex == 1,
                  onTap: () => appState.setTab(1),
                ),
                _NavItem(
                  icon: Icons.shopping_bag_outlined,
                  label: context.tr('nav_cart'),
                  selected: currentIndex == 2,
                  badge: cartState.totalItemCount,
                  onTap: () => appState.setTab(2),
                ),
                _NavItem(
                  icon: Icons.receipt_long_outlined,
                  label: context.tr('nav_orders'),
                  selected: currentIndex == 3,
                  badge: hasActiveOrder ? 1 : 0,
                  onTap: () => appState.setTab(3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int badge;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.badge = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      selected: selected,
      button: true,
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(
                    icon,
                    size: 22,
                    color: selected
                        ? AppColors.onSurface
                        : AppColors.onSurfaceVariant,
                  ),
                  if (badge > 0)
                    Positioned(
                      top: -3,
                      right: -6,
                      child: Container(
                        constraints:
                            const BoxConstraints(minWidth: 14, minHeight: 14),
                        padding:
                            const EdgeInsets.symmetric(horizontal: 3.5),
                        decoration: const BoxDecoration(
                          color: AppColors.accent,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            '$badge',
                            style: const TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              color: AppColors.onAccent,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: selected ? 4 : 0,
                height: 4,
                decoration: BoxDecoration(
                  color: selected
                      ? AppColors.onSurface
                      : Colors.transparent,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
