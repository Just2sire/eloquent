import "package:flutter/services.dart" show SystemUiOverlayStyle;
import "package:material_ui/material_ui.dart";

import "../../../../../core/extensions/build_context_extension.dart";
import "../../../../../core/theme/app_spacing.dart";
import "../others/app_gradient_background.dart";

/// Structure de page commune à tous les écrans.
///
/// Centralise la zone de statut, les insets système, le padding, le scroll et
/// le pull-to-refresh. Le bandeau hors-ligne est optionnel : il s'affiche
/// quand l'appareil n'a plus aucune interface réseau active.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    this.onPopInvokedWithResult,
    this.canPop = true,
    this.bottomNavigationBar,
    this.body,
    this.padding = AppSpacing.screenPadding,
    this.appBar,
    this.color,
    this.statusBarColor,
    this.bottomSafeArea = true,
    this.extendBody = false,
    this.resizeToAvoidBottomInset = false,
    this.scrollable = false,
    this.scrollReverse = false,
    this.floatingActionButton,
    this.floatingActionButtonLocation,
    this.backgroundBuilder,
    this.ambientBackground = true,
    this.onRefresh,
    this.showOfflineBanner = false,
  });

  // ---------------------------------------------------------------------------
  // Navigation / Pop
  // ---------------------------------------------------------------------------

  final void Function(bool, Object?)? onPopInvokedWithResult;
  final bool canPop;

  // ---------------------------------------------------------------------------
  // Layout
  // ---------------------------------------------------------------------------

  final Widget? body;
  final Widget? bottomNavigationBar;
  final EdgeInsetsGeometry padding;
  final PreferredSizeWidget? appBar;
  final Color? color;
  final Color? statusBarColor;
  final bool bottomSafeArea;
  final bool extendBody;
  final bool resizeToAvoidBottomInset;
  final bool scrollable;
  final bool scrollReverse;

  // ---------------------------------------------------------------------------
  // FAB
  // ---------------------------------------------------------------------------

  final Widget? floatingActionButton;
  final FloatingActionButtonLocation? floatingActionButtonLocation;

  // ---------------------------------------------------------------------------
  // Background
  // ---------------------------------------------------------------------------

  final Widget Function(Widget child)? backgroundBuilder;

  /// Peint le dégradé ambiant plein écran derrière l'écran. Désactivé quand une
  /// couleur de fond explicite est fournie via [color].
  final bool ambientBackground;

  // ---------------------------------------------------------------------------
  // Refresh
  // ---------------------------------------------------------------------------

  /// Wraps scrollable content in a [RefreshIndicator].
  /// Implies [scrollable] — no need to set both.
  final Future<void> Function()? onRefresh;

  /// Affiche un bandeau hors-ligne en haut de l'écran quand l'appareil n'a
  /// plus aucune interface réseau active.
  final bool showOfflineBanner;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = context.isDarkMode;

    // Le dégradé ambiant ne s'applique que si aucune couleur de fond n'est
    // imposée par l'appelant.
    final useAmbient = ambientBackground && color == null;

    final overlayStyle = SystemUiOverlayStyle(
      // Transparent derrière le dégradé pour qu'il monte jusqu'à la barre de
      // statut ; sinon on garde le fond de scaffold.
      statusBarColor:
          statusBarColor ??
          (useAmbient ? Colors.transparent : theme.scaffoldBackgroundColor),
      statusBarIconBrightness: isDarkMode
          ? Brightness.light
          : Brightness.dark, // Android
      statusBarBrightness: isDarkMode
          ? Brightness.dark
          : Brightness.light, // iOS
    );

    final isScrollable = scrollable || onRefresh != null;

    final scaffoldBackground =
        color ??
        (useAmbient ? Colors.transparent : theme.scaffoldBackgroundColor);

    final scaffold = Scaffold(
      appBar: appBar,
      extendBody: extendBody,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      backgroundColor: scaffoldBackground,
      bottomNavigationBar: bottomNavigationBar,
      floatingActionButton: floatingActionButton,
      floatingActionButtonLocation: floatingActionButtonLocation,

      body: SafeArea(
        bottom: bottomSafeArea && !extendBody,
        child: Builder(
          builder: (context) {
            final resolvedPadding = padding.resolve(Directionality.of(context));

            // The SafeArea already handled the system insets, so we only
            // apply the caller's decorative padding here. Behind a bottom
            // bar (extendBody) we drop the bottom padding.
            final effectivePadding = extendBody
                ? resolvedPadding.copyWith(bottom: 0)
                : resolvedPadding;

            Widget content;

            if (isScrollable) {
              // ─── Scrollable ──────────────────────────────────────────
              // AlwaysScrollablePhysics lets the RefreshIndicator trigger
              // even when the content is shorter than the viewport.
              content = SingleChildScrollView(
                physics: onRefresh != null
                    ? const AlwaysScrollableScrollPhysics()
                    : null,
                reverse: scrollReverse,
                child: Padding(
                  // The scroll view already gives full width; no need to
                  // force `size.width`.
                  padding: effectivePadding,
                  child: body,
                ),
              );

              if (onRefresh != null) {
                content = RefreshIndicator(
                  onRefresh: onRefresh!,
                  child: content,
                );
              }
            } else {
              // ─── Non-scrollable ──────────────────────────────────────
              content = Container(
                constraints: const BoxConstraints.expand(),
                color: color,
                padding: effectivePadding,
                child: body,
              );
            }

            if (backgroundBuilder != null && body != null) {
              content = backgroundBuilder!(content);
            }

            // if (showOfflineBanner) {
            //   content = _OfflineBanner(child: content);
            // }

            return content;
          },
        ),
      ),
    );

    final decorated = useAmbient
        ? AppGradientBackground(child: scaffold)
        : scaffold;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: PopScope(
        canPop: canPop,
        onPopInvokedWithResult: onPopInvokedWithResult,
        child: decorated,
      ),
    );
  }
}
