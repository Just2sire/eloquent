/// Erreur métier typée, porteuse d'un message destiné à l'utilisateur.
sealed class AppError {
  const AppError(this.message);

  final String message;
}

/// Modèle requis par l'opération mais absent de la mémoire.
class ModelNotLoadedError extends AppError {
  const ModelNotLoadedError() : super("Model not loaded");
}

/// Échec du téléchargement d'un modèle.
class ModelDownloadError extends AppError {
  const ModelDownloadError(super.message, {this.cause});

  final Object? cause;
}

/// Téléchargement interrompu par l'utilisateur.
class ModelDownloadCancelledError extends AppError {
  const ModelDownloadCancelledError() : super("Model download cancelled");
}

/// Le fichier téléchargé ne correspond pas au checksum attendu.
class ModelChecksumError extends AppError {
  const ModelChecksumError(String modelId)
    : super("Checksum mismatch: $modelId");
}

/// Échec de lecture ou de suppression d'un modèle installé.
class ModelStorageError extends AppError {
  const ModelStorageError(super.message, {this.cause});

  final Object? cause;
}

/// Espace de stockage insuffisant pour l'opération demandée.
class InsufficientStorageError extends AppError {
  const InsufficientStorageError(int requiredMb)
    : super("Need ${requiredMb}MB storage");
}

/// RAM insuffisante pour charger le modèle demandé.
class InsufficientMemoryError extends AppError {
  const InsufficientMemoryError() : super("Not enough RAM to load model");
}

/// Permission micro refusée par l'utilisateur.
class MicrophonePermissionError extends AppError {
  const MicrophonePermissionError() : super("Microphone permission denied");
}

/// Échec d'initialisation du moteur de reconnaissance vocale.
class AsrInitError extends AppError {
  const AsrInitError(super.message);
}

/// Échec d'inférence du modèle de langage local.
class LlmInferenceError extends AppError {
  const LlmInferenceError(super.message);
}

/// Aucune connexion réseau disponible.
class NetworkUnavailableError extends AppError {
  const NetworkUnavailableError() : super("No internet connection");
}

/// Échec d'accès à la base de données locale Isar.
class DatabaseError extends AppError {
  const DatabaseError(super.message);
}

/// Échec de lecture ou d'écriture des réglages persistés.
class SettingsPersistenceError extends AppError {
  const SettingsPersistenceError(super.message);
}
