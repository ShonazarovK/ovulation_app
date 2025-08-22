import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import '../../../../../core/services/translation_service.dart';
import '../../bloc/settings/settings_bloc.dart';
import '../../bloc/settings/settings_state.dart';


class CustomHomeAppBar extends StatelessWidget implements PreferredSizeWidget {
  final TranslationService translationService;
  final Function(String) onChangeLanguage;

  const CustomHomeAppBar({
    super.key,
    required this.translationService,
    required this.onChangeLanguage,
  });

  void _showLanguageDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(translationService.translate('select_language')),
        actions: [
          TextButton(
            child: Text(translationService.translate('uzbek')),
            onPressed: () => onChangeLanguage('uz'),
          ),
          TextButton(
            child: Text(translationService.translate('english')),
            onPressed: () => onChangeLanguage('en'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      title: Text(
        translationService.translate('home'),
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 22,
        ),
      ),
      actions: [
        BlocBuilder<SettingsBloc, SettingsState>(
          builder: (context, state) {
            bool hasNotifications = false;
            if (state is SettingsLoaded) {
              hasNotifications = state.settings.notificationsEnabled;
            }
            return Stack(
              children: [
                IconButton(
                  icon: const Icon(Iconsax.notification, color: Colors.white, size: 22),
                  onPressed: () {
                  },
                ),
                if (hasNotifications)
                  Positioned(
                    right: 6,
                    top: 6,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 10,
                        minHeight: 10,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}