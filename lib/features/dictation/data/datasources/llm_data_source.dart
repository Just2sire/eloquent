import "../../domain/entities/index.dart";

/// Source d'inférence du modèle de langage local.
abstract class LlmDataSource {
  /// Charge le modèle depuis `modelPath` avec ses paramètres d'inférence.
  Future<void> load(String modelPath, {Map<String, dynamic> params = const {}});

  /// Libère la mémoire du modèle.
  Future<void> unload();

  /// Émet le texte généré au fil de la génération, jusqu'au dernier token.
  Stream<String> run(String prompt);

  /// Exécute une inférence avec appels d'outils.
  ///
  /// Envoie [userMessage] au modèle avec les déclarations [tools]. Le modèle
  /// peut appeler un outil (son handler est exécuté et le résultat lui est
  /// renvoyé) avant de produire une réponse finale. Émet des [LlmTextToken]
  /// pendant la génération, puis un [LlmDone] en fin de flux.
  Stream<LlmEvent> chat(String userMessage, List<LlmTool> tools);

  /// Vrai quand un modèle est chargé et prêt pour l'inférence.
  bool get isLoaded;
}
