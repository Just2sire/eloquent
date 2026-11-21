import "../entities/index.dart";

/// Contrat d'accès aux modèles IA embarqués sur l'appareil.
abstract class AiModelRepository {
  /// État local du modèle : absent, en cours de téléchargement, prêt ou chargé.
  Future<AiModelStatus> statusOf(AiModelConfig config);

  /// Rend le modèle disponible et émet son état au fil du téléchargement.
  ///
  /// Le flux se termine sur [ModelReady] quand le fichier est complet et que
  /// son empreinte est validée, ou sur [ModelError] si une étape échoue.
  Stream<AiModelStatus> prepare(AiModelConfig config);

  /// Supprime le fichier local du modèle.
  Future<void> deleteModel(AiModelConfig config);
}
