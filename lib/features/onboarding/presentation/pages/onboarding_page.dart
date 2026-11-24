import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:go_router/go_router.dart";
import "package:material_ui/material_ui.dart";

import "../../../../core/constants/model_catalog.dart";
import "../../../../core/extensions/build_context_extension.dart";
import "../../../../core/routing/app_routes.dart";
import "../../../../core/theme/app_spacing.dart";
import "../../../../shared/presentation/widgets/layouts/app_scaffold.dart";
import "../../../ai/domain/enums/index.dart";
import "../../../ai/presentation/providers/index.dart";
import "../../../dictation/domain/enums/index.dart";
import "../../../settings/presentation/providers/settings_providers.dart";
import "../../domain/entities/onboarding_status.dart";
import "../providers/onboarding_providers.dart";
import "../widgets/index.dart";

/// Parcours du premier lancement : accueil, langue puis téléchargement.
///
/// Les trois étapes vivent dans une seule page pour que l'état de navigation
/// ne se perde pas au milieu d'un téléchargement de près d'un gigaoctet.
class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  _OnboardingStep _step = _OnboardingStep.welcome;

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(currentSettingsProvider);
    final status = ref.watch(onboardingProvider);
    final tier = ref.watch(detectedTierProvider).value ?? settings.tier;
    final downloadModels = modelsForStrategy(tier, settings.modelStrategy);
    final totalBytes = downloadModels.fold<int>(
      0,
      (total, model) => total + model.sizeBytes,
    );
    final singleAvailable =
        ref.watch(singleStrategyModelProvider(tier)) != null;
    final singleMemoryFit = ref
        .watch(singleStrategyMemoryFitProvider(tier))
        .value;

    return AppScaffold(
      appBar: AppBar(
        title: Text(context.l10n.onboardingTitle),
        leading: _canGoBack(status)
            ? BackButton(onPressed: _showPreviousStep)
            : null,
      ),
      body: AnimatedSwitcher(
        duration: AppSpacing.durationBase,
        switchInCurve: AppSpacing.curveEnter,
        switchOutCurve: AppSpacing.curveExit,
        // Le layout par défaut relâche les contraintes, alors que les étapes
        // s'appuient sur `Expanded` : le remplissage est donc explicite.
        layoutBuilder: (current, previous) =>
            Stack(fit: StackFit.expand, children: [...previous, ?current]),
        child: switch (_step) {
          _OnboardingStep.welcome => OnboardingWelcomeStep(
            key: const ValueKey(_OnboardingStep.welcome),
            onContinue: () => _showStep(_OnboardingStep.language),
          ),
          _OnboardingStep.language => OnboardingLanguageStep(
            key: const ValueKey(_OnboardingStep.language),
            selected: settings.asrLanguage,
            onSelected: _selectLanguage,
            onContinue: () => _showStep(_OnboardingStep.strategy),
          ),
          _OnboardingStep.strategy => OnboardingStrategyStep(
            key: const ValueKey(_OnboardingStep.strategy),
            selected: settings.modelStrategy,
            onSelected: _selectStrategy,
            singleAvailable: singleAvailable,
            singleMemoryFit: singleMemoryFit,
            onContinue: () => _showStep(_OnboardingStep.download),
          ),
          _OnboardingStep.download => OnboardingDownloadStep(
            key: const ValueKey(_OnboardingStep.download),
            status: status,
            tier: tier,
            totalBytes: totalBytes,
            onStart: _startDownload,
            onFinish: _openDictation,
          ),
        },
      ),
    );
  }

  /// Un téléchargement en cours ou terminé ne se quitte pas par le retour :
  /// interrompre une préparation laisserait des fichiers partiels.
  bool _canGoBack(OnboardingStatus status) {
    return switch (_step) {
      _OnboardingStep.welcome => false,
      _OnboardingStep.language => true,
      _OnboardingStep.strategy => true,
      _OnboardingStep.download =>
        status is OnboardingIdle || status is OnboardingFailed,
    };
  }

  void _showStep(_OnboardingStep step) {
    setState(() => _step = step);
  }

  void _showPreviousStep() {
    _showStep(switch (_step) {
      _OnboardingStep.download => _OnboardingStep.strategy,
      _OnboardingStep.strategy => _OnboardingStep.language,
      _ => _OnboardingStep.welcome,
    });
  }

  void _selectLanguage(DictationLanguage language) {
    ref.read(settingsProvider.notifier).setAsrLanguage(language);
  }

  void _selectStrategy(ModelStrategy strategy) {
    ref.read(settingsProvider.notifier).setModelStrategy(strategy);
  }

  void _startDownload() {
    ref.read(onboardingProvider.notifier).start();
  }

  void _openDictation() {
    context.go(AppRoutes.dictation);
  }
}

enum _OnboardingStep { welcome, language, strategy, download }
