import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../cubit/nav/nav_cubit.dart';
import '../../l10n/app_localizations.dart';
import '../catalog/catalog_screen.dart';
import '../goals/goals_screen.dart';
import '../library/library_screen.dart';
import '../profile/profile_screen.dart';

/// Главный экран: NavigationBar с четырьмя вкладками.
/// IndexedStack сохраняет состояние каждой вкладки (поиск, фильтры, прокрутка).
class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NavCubit, int>(
      builder: (context, index) => Scaffold(
        body: IndexedStack(
          index: index,
          children: const [LibraryScreen(), CatalogScreen(), GoalsScreen(), ProfileScreen()],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: index,
          onDestinationSelected: context.read<NavCubit>().select,
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.menu_book_outlined),
              selectedIcon: const Icon(Icons.menu_book),
              label: context.tr('nav_library'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.travel_explore_outlined),
              selectedIcon: const Icon(Icons.travel_explore),
              label: context.tr('nav_catalog'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.flag_outlined),
              selectedIcon: const Icon(Icons.flag),
              label: context.tr('nav_goals'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.person_outline),
              selectedIcon: const Icon(Icons.person),
              label: context.tr('nav_profile'),
            ),
          ],
        ),
      ),
    );
  }
}
