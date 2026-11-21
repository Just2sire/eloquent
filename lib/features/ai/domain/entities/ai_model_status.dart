/// État local d'un modèle, du téléchargement jusqu'au chargement en mémoire.
sealed class AiModelStatus {
  const AiModelStatus();
}

/// Le fichier du modèle est absent de l'appareil.
class ModelNotDownloaded extends AiModelStatus {
  const ModelNotDownloaded();
}

/// Téléchargement en cours, `progress` compris entre 0 et 1.
class ModelDownloading extends AiModelStatus {
  const ModelDownloading({required this.progress});

  final double progress;
}

/// Fichier présent et empreinte validée, mais modèle pas encore chargé.
class ModelReady extends AiModelStatus {
  const ModelReady();
}

/// Modèle chargé en mémoire et prêt pour l'inférence.
class ModelLoaded extends AiModelStatus {
  const ModelLoaded();
}

/// Échec du téléchargement, de la vérification d'empreinte ou du chargement.
class ModelError extends AiModelStatus {
  const ModelError({required this.message});

  final String message;
}
