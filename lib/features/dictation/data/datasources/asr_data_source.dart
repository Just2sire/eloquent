import "../../domain/entities/index.dart";

/// Source de transcription vocale on-device.
abstract class AsrDataSource {
  /// Charge le modèle du langage demandé depuis `modelPath`.
  ///
  /// Pour un modèle multi-fichiers, `modelPath` est le dossier qui les
  /// contient ; l'implémentation retrouve chaque fichier par son rôle.
  Future<void> initialize({
    required String language,
    required String modelPath,
  });

  /// Démarre la capture micro et émet la transcription au fil de l'eau.
  ///
  /// Le flux se termine sur un dernier [AsrChunk] marqué `isFinal`, après
  /// [stopStreaming].
  Stream<AsrChunk> startStreaming();

  /// Arrête la capture et force l'émission des derniers tokens.
  Future<void> stopStreaming();

  /// Libère le moteur et la capture micro.
  Future<void> dispose();

  /// Vrai quand le modèle est chargé et qu'une dictée peut démarrer.
  bool get isReady;
}
