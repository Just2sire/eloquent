import "../../../../core/errors/app_error.dart";

/// Étape de préparation des modèles au premier lancement.
sealed class OnboardingStatus {
  const OnboardingStatus();
}

/// Rien n'a encore été lancé : l'écran d'accueil attend l'utilisateur.
class OnboardingIdle extends OnboardingStatus {
  const OnboardingIdle();
}

/// Sonde matérielle en cours, avant de connaître les modèles à télécharger.
class OnboardingDetectingTier extends OnboardingStatus {
  const OnboardingDetectingTier();
}

/// Préparation des modèles, `progress` calculé sur l'ensemble du palier.
class OnboardingDownloading extends OnboardingStatus {
  const OnboardingDownloading({
    required this.modelName,
    required this.modelIndex,
    required this.modelCount,
    required this.progress,
    required this.downloadedBytes,
    required this.totalBytes,
  });

  final String modelName;

  /// Rang du modèle courant, à partir de 1.
  final int modelIndex;
  final int modelCount;

  /// Fraction téléchargée de tous les modèles du palier, entre 0 et 1.
  final double progress;
  final int downloadedBytes;
  final int totalBytes;
}

/// Tous les modèles du palier sont installés et vérifiés.
class OnboardingReady extends OnboardingStatus {
  const OnboardingReady();
}

/// La préparation a échoué : l'écran propose de réessayer.
class OnboardingFailed extends OnboardingStatus {
  const OnboardingFailed({required this.message, this.error});

  final String message;
  final AppError? error;
}
