import "../../../../core/errors/app_error.dart";
import "../../domain/enums/index.dart";

/// État du pipeline de dictée, de la préparation des modèles au texte prêt.
sealed class DictationState {
  const DictationState();
}

/// Aucune dictée en cours.
class DictationIdle extends DictationState {
  const DictationIdle();
}

/// Modèles en cours de chargement, avant l'ouverture du micro.
///
/// Le premier chargement dure une à deux secondes : sans cet état, l'écran
/// resterait figé sur « inactif » et l'appui suivant serait pris pour un arrêt.
class DictationPreparing extends DictationState {
  const DictationPreparing();
}

/// Capture micro en cours.
class DictationRecording extends DictationState {
  const DictationRecording({required this.partialText});

  /// Hypothèse courante du moteur, remplacée à chaque fragment.
  final String partialText;
}

/// Nettoyage LLM en cours.
class DictationCleaning extends DictationState {
  const DictationCleaning({required this.rawText, this.partialClean = ""});

  final String rawText;

  /// Texte nettoyé au fil des tokens.
  final String partialClean;
}

/// Dictée terminée, éventuellement transformée.
class DictationReady extends DictationState {
  const DictationReady({
    required this.uid,
    required this.createdAt,
    required this.rawText,
    required this.cleanedText,
    required this.wordCount,
    required this.wpm,
    required this.durationSeconds,
    this.transformResult,
    this.transformType,
    this.isTransforming = false,
  });

  /// Identifiant de la session enregistrée dans l'historique.
  final String uid;
  final DateTime createdAt;
  final String rawText;
  final String cleanedText;
  final int wordCount;
  final double wpm;
  final int durationSeconds;
  final String? transformResult;
  final TransformType? transformType;
  final bool isTransforming;

  DictationReady copyWith({
    String? transformResult,
    TransformType? transformType,
    bool? isTransforming,
  }) {
    return DictationReady(
      uid: uid,
      createdAt: createdAt,
      rawText: rawText,
      cleanedText: cleanedText,
      wordCount: wordCount,
      wpm: wpm,
      durationSeconds: durationSeconds,
      transformResult: transformResult ?? this.transformResult,
      transformType: transformType ?? this.transformType,
      isTransforming: isTransforming ?? this.isTransforming,
    );
  }
}

/// Exécution d'une commande vocale via tool calling.
class DictationRunningCommand extends DictationState {
  const DictationRunningCommand({
    required this.rawText,
    this.partialResponse = "",
  });

  /// Texte dicté, transmis comme commande au modèle.
  final String rawText;

  /// Réponse en cours de génération, token par token.
  final String partialResponse;
}

/// Échec d'une étape du pipeline.
class DictationError extends DictationState {
  const DictationError({required this.error});

  final AppError error;
}
