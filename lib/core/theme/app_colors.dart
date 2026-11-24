import "package:material_ui/material_ui.dart"
    show BuildContext, Brightness, Color, MaterialColor, Theme;

/// Palette EloquentDroid — achromatic (noir / blanc / gris neutres).
/// Inspirée de Google AI Edge Gallery et Google AI Eloquent :
/// blanc pur en mode clair, noir profond en mode sombre,
/// avec un accent bleu-gris très discret pour le focus et la sélection.
///
/// Sans suffixe → mode clair. Suffixe `Dark` → mode sombre.
class AppColors {
  const AppColors._();

  // ── Ramp noir/blanc pure ────────────────────────────────────────────────────

  static const Color white = Color(0xFFFFFFFF);
  // noir doux, moins agressif que #000
  static const Color black = Color(0xFF0A0A0A);

  static const MaterialColor neutralScale = MaterialColor(0xFF0A0A0A, {
    50: Color(0xFFF7F7F7),
    100: Color(0xFFEFEFEF),
    200: Color(0xFFDCDCDC),
    300: Color(0xFFB8B8B8),
    400: Color(0xFF929292),
    500: Color(0xFF6E6E6E),
    600: Color(0xFF545454),
    700: Color(0xFF3A3A3A),
    800: Color(0xFF242424),
    900: Color(0xFF141414),
    950: Color(0xFF0A0A0A),
  });

  // ── Accent focus — bleu-gris froid (uniquement pour ring / focus) ───────────
  // Très discret : n'est visible que sur les champs et les sélections actives.

  // mode clair
  static const Color accent = Color(0xFF5B7FBF);
  // mode sombre (plus lumineux)
  static const Color accentDark = Color(0xFF8AAEE8);

  // ── Primary (mode clair) — noir ────────────────────────────────────────────

  static const Color primary = black;
  static const Color primaryHover = Color(0xFF242424);
  static const Color primaryPressed = Color(0xFF3A3A3A);
  static const Color primarySubtle = Color(0xFFEFEFEF); // fond chips, badges
  static const Color primarySubtleBorder = Color(0xFFDCDCDC);
  static const Color onPrimary = white; // texte blanc sur fond noir
  static const Color onPrimarySubtle = Color(0xFF242424);

  // ── Primary (mode sombre) — blanc ──────────────────────────────────────────

  static const Color primaryDark = white;
  static const Color primaryHoverDark = Color(0xFFEFEFEF);
  static const Color primaryPressedDark = Color(0xFFDCDCDC);
  static const Color primarySubtleDark = Color(0xFF242424);
  static const Color primarySubtleBorderDark = Color(0xFF3A3A3A);
  static const Color onPrimaryDark = black; // texte noir sur fond blanc
  static const Color onPrimarySubtleDark = Color(0xFFEFEFEF);

  // ── Secondary — gris moyen (actions secondaires, chips, tags) ──────────────

  static const Color secondary = Color(0xFF545454);
  static const Color secondaryHover = Color(0xFF3A3A3A);
  static const Color secondaryPressed = Color(0xFF242424);
  static const Color secondarySubtle = Color(0xFFEFEFEF);
  static const Color secondarySubtleBorder = Color(0xFFDCDCDC);
  static const Color onSecondary = white;
  static const Color onSecondarySubtle = Color(0xFF545454);

  static const Color secondaryDark = Color(0xFFB8B8B8);
  static const Color secondaryHoverDark = Color(0xFFDCDCDC);
  static const Color secondaryPressedDark = Color(0xFFEFEFEF);
  static const Color secondarySubtleDark = Color(0xFF3A3A3A);
  static const Color secondarySubtleBorderDark = Color(0xFF545454);
  static const Color onSecondaryDark = black;
  static const Color onSecondarySubtleDark = Color(0xFFB8B8B8);

  // ── Texte (mode clair) ─────────────────────────────────────────────────────

  static const Color textPrimary = Color(0xFF0A0A0A); // quasi-noir
  static const Color textSecondary = Color(0xFF3A3A3A);
  static const Color textTertiary = Color(0xFF6E6E6E);
  static const Color textDisabled = Color(0xFF929292);
  static const Color textInverse = Color(0xFFF7F7F7);

  // ── Texte (mode sombre) ────────────────────────────────────────────────────

  static const Color textPrimaryDark = Color(0xFFF7F7F7); // quasi-blanc
  static const Color textSecondaryDark = Color(0xFFB8B8B8);
  static const Color textTertiaryDark = Color(0xFF6E6E6E);
  static const Color textDisabledDark = Color(0xFF545454);
  static const Color textInverseDark = Color(0xFF0A0A0A);

  // ── Surfaces (mode clair) ──────────────────────────────────────────────────

  static const Color surfacePage = white; // fond principal blanc
  static const Color surfaceCard = white; // cartes blanches
  static const Color surfaceRaised = Color(0xFFF7F7F7); // légèrement surélevé
  static const Color surfaceSunken = Color(0xFFEFEFEF); // inputs, insets
  static const Color surfaceInverse = black; // tooltips, snackbars
  static const Color surfaceNav = white; // bottom nav / nav rail

  // ── Surfaces (mode sombre) ─────────────────────────────────────────────────

  static const Color surfacePageDark = black; // fond #0A0A0A
  // cartes légèrement plus claires
  static const Color surfaceCardDark = Color(0xFF141414);
  static const Color surfaceRaisedDark = Color(0xFF242424);
  static const Color surfaceSunkenDark = Color(0xFF080808);
  static const Color surfaceInverseDark = Color(0xFFF7F7F7);
  static const Color surfaceNavDark = Color(0xFF0A0A0A);

  // ── Bordures (mode clair) ──────────────────────────────────────────────────

  static const Color borderHairline = Color(0xFFEFEFEF); // séparateurs subtils
  static const Color borderDefault = Color(0xFFDCDCDC); // bordures standard
  static const Color borderStrong = Color(0xFF929292); // bordures marquées
  static const Color borderFocus = accent; // focus ring bleu-gris

  // ── Bordures (mode sombre) ─────────────────────────────────────────────────

  static const Color borderHairlineDark = Color(0xFF1E1E1E);
  static const Color borderDefaultDark = Color(0xFF2E2E2E);
  static const Color borderStrongDark = Color(0xFF545454);
  static const Color borderFocusDark = accentDark;

  // ── Sémantique (mode clair) ────────────────────────────────────────────────

  static const Color semanticSuccess = Color(0xFF059669);
  static const Color semanticSuccessBg = Color(0xFFD1FAE5);
  static const Color semanticSuccessBorder = Color(0xFFA7F3D0);

  static const Color semanticWarning = Color(0xFFD97706);
  static const Color semanticWarningBg = Color(0xFFFEF3C7);
  static const Color semanticWarningBorder = Color(0xFFFDE68A);

  static const Color semanticError = Color(0xFFDC2626);
  static const Color semanticErrorBg = Color(0xFFFEE2E2);
  static const Color semanticErrorBorder = Color(0xFFFCA5A5);

  static const Color semanticInfo = Color(0xFF2563EB);
  static const Color semanticInfoBg = Color(0xFFEFF6FF);
  static const Color semanticInfoBorder = Color(0xFFBFDBFE);

  // ── Sémantique (mode sombre) ───────────────────────────────────────────────

  static const Color semanticSuccessDark = Color(0xFF34D399);
  static const Color semanticSuccessBgDark = Color(0xFF064E3B);
  static const Color semanticSuccessBorderDark = Color(0xFF065F46);

  static const Color semanticWarningDark = Color(0xFFFBBF24);
  static const Color semanticWarningBgDark = Color(0xFF451A03);
  static const Color semanticWarningBorderDark = Color(0xFF78350F);

  static const Color semanticErrorDark = Color(0xFFF87171);
  static const Color semanticErrorBgDark = Color(0xFF450A0A);
  static const Color semanticErrorBorderDark = Color(0xFF7F1D1D);

  static const Color semanticInfoDark = Color(0xFF93C5FD);
  static const Color semanticInfoBgDark = Color(0xFF1E3A5F);
  static const Color semanticInfoBorderDark = Color(0xFF1D4ED8);

  // ── Diff de dictée (brut → nettoyé) ───────────────────────────────────────
  // Vert pour le texte ajouté par le nettoyage, rouge barré pour le retiré.

  static const Color diffAdded = Color(0xFF0F7A3D);
  static const Color diffAddedBg = Color(0xFFD7EEDD);
  static const Color diffRemoved = Color(0xFFC2402F);

  static const Color diffAddedDark = Color(0xFF6ED79A);
  static const Color diffAddedBgDark = Color(0xFF123524);
  static const Color diffRemovedDark = Color(0xFFF08C7E);

  // ── Ombres ────────────────────────────────────────────────────────────────

  static const Color shadowSm = Color(0x0A0A0A0A); // 4 % noir
  static const Color shadowMd = Color(0x1A0A0A0A); // 10 % noir
  static const Color shadowLg = Color(0x290A0A0A); // 16 % noir
  static const Color shadowFloating = Color(0x1A0A0A0A); // FAB — subtil
  static const Color shadowFloatingDark = Color(0x66000000); // 40 %

  // ── Ramp gris neutres (purement achromatique) ────────────────────────────

  static const Color neutral50 = Color(0xFFF7F7F7);
  static const Color neutral100 = Color(0xFFEFEFEF);
  static const Color neutral200 = Color(0xFFDCDCDC);
  static const Color neutral300 = Color(0xFFB8B8B8);
  static const Color neutral400 = Color(0xFF929292);
  static const Color neutral500 = Color(0xFF6E6E6E);
  static const Color neutral600 = Color(0xFF545454);
  static const Color neutral700 = Color(0xFF3A3A3A);
  static const Color neutral800 = Color(0xFF242424);
  static const Color neutral900 = Color(0xFF141414);
  static const Color neutral950 = Color(0xFF0A0A0A);

  // ── Gradients définis comme stops ─────────────────────────────────────────
  // Utilisés par les widgets décoratifs (waveform, onboarding, FAB halo…).

  /// Dégradé subtil fond blanc → gris très clair (mode clair).
  static const List<Color> subtleGradientLight = [white, Color(0xFFF7F7F7)];

  /// Dégradé fond sombre → légèrement surélevé (mode sombre).
  static const List<Color> subtleGradientDark = [black, Color(0xFF141414)];

  /// Halo du bouton dictée en mode clair (cercle d'énergie).
  static const List<Color> dictationHaloLight = [
    Color(0x200A0A0A),
    Color(0x000A0A0A),
  ];

  /// Halo du bouton dictée en mode sombre.
  static const List<Color> dictationHaloDark = [
    Color(0x40FFFFFF),
    Color(0x00FFFFFF),
  ];

  // ── Fond ambiant de page (style Google AI Edge) ───────────────────────────
  // Dégradé vertical teinté très doux posé derrière tous les écrans. Les
  // cartes restent blanches/nettes par-dessus. Peint par `AppGradientBackground`.

  /// Dégradé vertical de page, mode clair : lavande → blanc cassé → mint froid.
  static const List<Color> pageAmbientLight = [
    Color(0xFFEDEBF7),
    Color(0xFFF6F5FB),
    Color(0xFFEAF1F3),
  ];

  /// Dégradé vertical de page, mode sombre : bleu-violet profond → noir doux.
  static const List<Color> pageAmbientDark = [
    Color(0xFF101019),
    Color(0xFF0C0C12),
    Color(0xFF0A0A0A),
  ];

  /// Halo radial supérieur (lavande) posé sur le fond clair, très discret.
  static const Color glowTopLight = Color(0x26C9B8F0);

  /// Halo radial inférieur (mint) posé sur le fond clair, très discret.
  static const Color glowBottomLight = Color(0x24B7E4CB);

  /// Halo radial supérieur (violet) posé sur le fond sombre.
  static const Color glowTopDark = Color(0x332A2250);

  /// Halo radial inférieur (bleu) posé sur le fond sombre.
  static const Color glowBottomDark = Color(0x2219314F);
}

/// Couleurs sémantiques résolues selon le mode (clair/sombre).
extension AppSemanticColors on BuildContext {
  bool get _dark => Theme.of(this).brightness == Brightness.dark;

  Color get primaryText => Theme.of(this).colorScheme.primary;
  Color get primarySoft => Theme.of(this).colorScheme.primaryContainer;

  Color get danger => Theme.of(this).colorScheme.error;
  Color get dangerSoft => Theme.of(this).colorScheme.errorContainer;

  Color get success =>
      _dark ? AppColors.semanticSuccessDark : AppColors.semanticSuccess;
  Color get successSoft =>
      _dark ? AppColors.semanticSuccessBgDark : AppColors.semanticSuccessBg;

  Color get warning =>
      _dark ? AppColors.semanticWarningDark : AppColors.semanticWarning;
  Color get warningSoft =>
      _dark ? AppColors.semanticWarningBgDark : AppColors.semanticWarningBg;

  Color get info => _dark ? AppColors.semanticInfoDark : AppColors.semanticInfo;
  Color get infoSoft =>
      _dark ? AppColors.semanticInfoBgDark : AppColors.semanticInfoBg;

  /// Texte ajouté par le nettoyage (diff).
  Color get diffAdded => _dark ? AppColors.diffAddedDark : AppColors.diffAdded;

  /// Surlignage du texte ajouté par le nettoyage (diff).
  Color get diffAddedSoft =>
      _dark ? AppColors.diffAddedBgDark : AppColors.diffAddedBg;

  /// Texte retiré par le nettoyage (diff), barré.
  Color get diffRemoved =>
      _dark ? AppColors.diffRemovedDark : AppColors.diffRemoved;

  // ignore: comment_references
  /// Texte sur un fond [primary] (noir clair / blanc sombre).
  Color get onPrimary => _dark ? AppColors.onPrimaryDark : AppColors.onPrimary;
}
