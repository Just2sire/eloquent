import "package:go_router/go_router.dart";
import "package:material_ui/material_ui.dart";

import "../../shared/presentation/widgets/others/app_gradient_background.dart";
import "../extensions/build_context_extension.dart";

/// Coquille commune aux quatre onglets principaux.
///
/// C'est le seul écran qui compose sa propre [Scaffold] : les pages qu'elle
/// héberge utilisent `AppScaffold` et gardent leur propre barre d'application.
class AppShell extends StatelessWidget {
  const AppShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AppGradientBackground(
      child: Scaffold(
        // Transparent : les onglets et la barre de navigation partagent le même
        // dégradé ambiant, continu d'un écran à l'autre.
        backgroundColor: Colors.transparent,
        body: navigationShell,
        bottomNavigationBar: NavigationBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: _onDestinationSelected,
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.mic_none_rounded),
              selectedIcon: const Icon(Icons.mic_rounded),
              label: l10n.navDictation,
            ),
            NavigationDestination(
              icon: const Icon(Icons.history_rounded),
              selectedIcon: const Icon(Icons.history_rounded),
              label: l10n.navHistory,
            ),
            NavigationDestination(
              icon: const Icon(Icons.menu_book_outlined),
              selectedIcon: const Icon(Icons.menu_book_rounded),
              label: l10n.navDictionary,
            ),
            NavigationDestination(
              icon: const Icon(Icons.settings_outlined),
              selectedIcon: const Icon(Icons.settings_rounded),
              label: l10n.navSettings,
            ),
          ],
        ),
      ),
    );
  }

  /// Réappuyer sur l'onglet actif doit ramener à sa racine, pas seulement
  /// réafficher la dernière sous-page visitée.
  void _onDestinationSelected(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }
}
