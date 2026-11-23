import "package:eloquent/core/extensions/build_context_extension.dart";
import "package:eloquent/core/theme/app_spacing.dart";
import "package:go_router/go_router.dart";
import "package:material_ui/material_ui.dart";

import "../../features/dictation/presentation/pages/dictation_page.dart";
import "../../shared/presentation/widgets/layouts/app_scaffold.dart";
import "../configs/env.dart";
import "index.dart";

// Shell navigator key pour la bottom navigation bar
// final _shellNavigatorKey = GlobalKey<NavigatorState>(debugLabel: "shell");

GoRouter router() => GoRouter(
  initialLocation: AppRoutes.root,
  navigatorKey: AppNavigatorKey.instance,
  debugLogDiagnostics: Env.enableLogging,
  errorBuilder: (context, state) => const _RouterErrorPage(),
  routes: [
    // ── Racine ────────────────────────────────────────────────────────────
    // L'accueil provisoire ouvre la dictée ; l'onboarding prendra le relais ici
    // au premier lancement.
    GoRoute(
      path: AppRoutes.root,
      redirect: (context, state) => AppRoutes.dictation,
    ),

    // ── Onboarding (1er lancement) ───────────────────────────────────────────
    GoRoute(
      path: AppRoutes.onboarding,
      pageBuilder: (context, state) => AppTransitions.fade(
        context: context,
        state: state,
        child: const _Placeholder(
          title: "Bienvenue",
          subtitle: "Dictée vocale on-device",
        ),
      ),
      routes: [
        GoRoute(
          path: "language",
          pageBuilder: (context, state) => AppTransitions.slide(
            context: context,
            state: state,
            child: const _Placeholder(title: "Langue de dictée"),
          ),
        ),
        GoRoute(
          path: "tier",
          pageBuilder: (context, state) => AppTransitions.slide(
            context: context,
            state: state,
            child: const _Placeholder(title: "Profil matériel"),
          ),
        ),
        GoRoute(
          path: "download",
          pageBuilder: (context, state) => AppTransitions.slide(
            context: context,
            state: state,
            child: const _Placeholder(title: "Téléchargement des modèles"),
          ),
        ),
      ],
    ),

    // ── Onglets principaux ───────────────────────────────────────────────────
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          AppShell(navigationShell: navigationShell),
      branches: [
        // ── Accueil / Dictée ──────────────────────────────────────────────────
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.dictation,
              pageBuilder: (context, state) => AppTransitions.fade(
                context: context,
                state: state,
                child: const DictationPage(),
              ),
            ),
          ],
        ),

        // ── Historique ──────────────────────────────
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.history,
              pageBuilder: (context, state) => AppTransitions.fade(
                context: context,
                state: state,
                child: const _Placeholder(title: "Historique"),
              ),
              routes: [
                GoRoute(
                  path: ":id",
                  pageBuilder: (context, state) => AppTransitions.slide(
                    context: context,
                    state: state,
                    child: _Placeholder(
                      title: "Session",
                      subtitle: state.pathParameters["id"] ?? "",
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),

        // ── Dictionnaire personnalisé ───────────────
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.dictionary,
              pageBuilder: (context, state) => AppTransitions.fade(
                context: context,
                state: state,
                child: const _Placeholder(
                  title: "Dictionnaire",
                  subtitle: "Mots et termes personnalisés",
                ),
              ),
            ),
          ],
        ),

        // ── Paramètres ──────────────────────────────
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.settings,
              pageBuilder: (context, state) => AppTransitions.fade(
                context: context,
                state: state,
                child: const _Placeholder(title: "Paramètres"),
              ),
              routes: [
                GoRoute(
                  path: "models",
                  pageBuilder: (context, state) => AppTransitions.slide(
                    context: context,
                    state: state,
                    child: const _Placeholder(title: "Gestion des modèles"),
                  ),
                ),
                GoRoute(
                  path: "language",
                  pageBuilder: (context, state) => AppTransitions.slide(
                    context: context,
                    state: state,
                    child: const _Placeholder(title: "Langue de dictée"),
                  ),
                ),
                GoRoute(
                  path: "dictionary",
                  pageBuilder: (context, state) => AppTransitions.slide(
                    context: context,
                    state: state,
                    child: const _Placeholder(
                      title: "Dictionnaire personnalisé",
                    ),
                  ),
                ),
                GoRoute(
                  path: "cloud",
                  pageBuilder: (context, state) => AppTransitions.slide(
                    context: context,
                    state: state,
                    child: const _Placeholder(title: "Mode cloud (Gemini API)"),
                  ),
                ),
                GoRoute(
                  path: "about",
                  pageBuilder: (context, state) => AppTransitions.slide(
                    context: context,
                    state: state,
                    child: const _Placeholder(
                      title: "À propos / Confidentialité",
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  ],
);

/// Écran placeholder réutilisable — affiche le titre et sous-titre.
class _Placeholder extends StatelessWidget {
  const _Placeholder({
    required this.title,
    this.subtitle,
  });

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppScaffold(
      appBar: AppBar(title: Text(title), elevation: 0),
      padding: AppSpacing.insetZero,
      body: Center(
        child: Padding(
          padding: AppSpacing.screenPaddingH,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.construction_rounded,
                size: 48,
                color: theme.colorScheme.primary,
              ),
              AppSpacing.gapVMd,
              Text(
                title,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              if (subtitle != null) ...[
                AppSpacing.gapVSm,
                Text(
                  subtitle!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              AppSpacing.gapVMd,
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer.withValues(
                    alpha: 0.5,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  context.l10n.routerComingSoon,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


/// Écran d'erreur du routeur (page 404).
class _RouterErrorPage extends StatelessWidget {
  const _RouterErrorPage();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.routerErrorAppBarTitle)),
      body: Center(
        child: Padding(
          padding: AppSpacing.screenPaddingH,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline_rounded,
                size: 48,
                color: theme.colorScheme.error,
              ),
              AppSpacing.gapVMd,
              Text(
                context.l10n.routerErrorTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              AppSpacing.gapVSm,
              Text(
                context.l10n.routerErrorSubtitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
