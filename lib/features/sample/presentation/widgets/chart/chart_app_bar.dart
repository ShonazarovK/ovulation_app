import 'package:flutter/material.dart';

import '../../../../../core/services/translation_service.dart';
import 'package:flutter/services.dart';


class ChartAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final TabController tabController;
  final TranslationService translationService;

  const ChartAppBar({
    super.key,
    required this.title,
    required this.tabController,
    required this.translationService,
  });

  @override
  Widget build(BuildContext context) {
    final tab1 = translationService.translate('chart');
    final tab2 = translationService.translate('calendar');
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Color(0xFFE91E63),
      statusBarIconBrightness: Brightness.dark,
    ));

    return AppBar(
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 18,
          color: Colors.white,
        ),
      ),
      centerTitle: true,
      backgroundColor: const Color(0xFFE91E63),
      systemOverlayStyle: const SystemUiOverlayStyle(
        statusBarColor: Color(0xFFE91E63),
        statusBarIconBrightness: Brightness.light,
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: Container(
          height: 48,
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: TabBar(
            controller: tabController,
            indicator: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            labelColor: const Color(0xFFE91E63),
            unselectedLabelColor: Colors.white70,
            labelStyle: const TextStyle(fontWeight: FontWeight.w600),
            tabs: [
              Tab(icon: const Icon(Icons.bar_chart, size: 20), text: tab1),
              Tab(icon: const Icon(Icons.calendar_today, size: 20), text: tab2),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 60);
}