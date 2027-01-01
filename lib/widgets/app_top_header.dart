import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/localization/app_localizations.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/whatsapp_helper.dart';
import '../screens/profile/profile_settings_screen.dart';
import '../state/app_state.dart';
import 'pharmacy_logo.dart';

/// Switch this single constant back to the magenta logo asset to revert.
const String _whiteMarkAsset =
    'assets/images/maha_pharmacy_mark_white.png';

/// Brand bar: the mark and the name, nothing else. No greeting line.
class AppTopHeader extends StatelessWidget implements PreferredSizeWidget {
  final bool showBackButton;
  final Widget? trailing;

  const AppTopHeader({
    super.key,
    this.showBackButton = false,
    this.trailing,
  });

  @override
  Size get preferredSize => const Size.fromHeight(62);

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(bottom: BorderSide(color: AppColors.hairline)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 16, 8),
          child: Row(
            children: [
              if (showBackButton)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 10),
                  child: _CircleButton(
                    icon: Icons.arrow_back_rounded,
                    onTap: () => Navigator.of(context).maybePop(),
                  ),
                ),
              // One colour inside the app: the mark is white here. The magenta
              // original stays on the launcher icon and the splash screen.
              SizedBox(
                width: 28,
                height: 28,
                child: Image.asset(
                  _whiteMarkAsset,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  context.tr('app_name'),
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                    color: AppColors.onSurface,
                    height: 1.1,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (trailing != null)
                trailing!
              else ...[
                _CircleButton(
                  icon: Icons.chat_bubble_outline_rounded,
                  onTap: () => WhatsAppHelper.showContactChoiceModal(context),
                ),
                const SizedBox(width: 10),
                _AvatarButton(
                  initial: _initialOf(appState),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const ProfileSettingsScreen(),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _initialOf(AppState appState) {
    final name = appState.userName.trim();
    if (name.isEmpty) return 'م';
    return name.substring(0, 1);
  }
}

class _CircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CircleButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceContainerLowest,
      shape: const CircleBorder(side: BorderSide(color: AppColors.hairline)),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 38,
          height: 38,
          child: Icon(icon, size: 17, color: AppColors.onSurface),
        ),
      ),
    );
  }
}

class _AvatarButton extends StatelessWidget {
  final String initial;
  final VoidCallback onTap;

  const _AvatarButton({required this.initial, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceContainerHigh,
      shape: const CircleBorder(side: BorderSide(color: AppColors.hairline)),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 38,
          height: 38,
          child: Center(
            child: Text(
              initial,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
