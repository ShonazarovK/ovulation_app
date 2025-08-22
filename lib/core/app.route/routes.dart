import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/sample/presentation/pages/charts_page.dart';
import '../../features/sample/presentation/pages/home_page.dart';
import '../../features/sample/presentation/pages/logsymptoms_page.dart';
import '../../features/sample/presentation/pages/settings_page.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    routes: [
      ShellRoute(
        builder: (context, state, child) => MainWrapper(child: child),
        routes: [
          GoRoute(path: '/', builder: (_, __) => const HomePage()),
          GoRoute(path: '/symptoms', builder: (_, __) => const LogSymptomsPage()),
          GoRoute(path: '/insights', builder: (_, __) => const ChartPage()),
          GoRoute(path: '/settings', builder: (_, __) => const SettingsPage()),
        ],
      ),
    ],
  );
}

class MainWrapper extends StatefulWidget {
  final Widget child;
  const MainWrapper({super.key, required this.child});

  @override
  State<MainWrapper> createState() => _MainWrapperState();
}

class _MainWrapperState extends State<MainWrapper> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: widget.child,
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  Widget _buildBottomNavBar() {
    final locale = Localizations.localeOf(context);
    final isUzbek = locale.languageCode == 'uz';

    return BottomNavigationBar(
      currentIndex: _currentIndex,
      onTap: (index) {
        setState(() => _currentIndex = index);
        switch (index) {
          case 0:
            context.go('/');
            break;
          case 1:
            context.go('/symptoms');
            break;
          case 2:
            context.go('/insights');
            break;
          case 3:
            context.go('/settings');
            break;
        }
      },
      type: BottomNavigationBarType.fixed,
      items: [
        BottomNavigationBarItem(
          icon: const Icon(Icons.home_outlined),
          activeIcon: const Icon(Icons.home),
          label: isUzbek ? 'Bosh sahifa' : 'Home',
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.health_and_safety_outlined),
          activeIcon: const Icon(Icons.health_and_safety),
          label: isUzbek ? 'Simptomlar' : 'Symptoms',
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.insights_outlined),
          activeIcon: const Icon(Icons.insights),
          label: isUzbek ? 'Tahlillar' : 'Insights',
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.settings_outlined),
          activeIcon: const Icon(Icons.settings),
          label: isUzbek ? 'Sozlamalar' : 'Settings',
        ),
      ],
    );
  }
}