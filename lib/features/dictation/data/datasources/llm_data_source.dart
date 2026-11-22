/// Source d'inférence du modèle de langage local.
abstract class LlmDataSource {
  /// Charge le modèle depuis `modelPath` avec ses paramètres d'inférence.
  Future<void> load(String modelPath, {Map<String, dynamic> params = const {}});

  /// Libère la mémoire du modèle.
  Future<void> unload();

  /// Émet le texte généré au fil de la génération, jusqu'au dernier token.
  Stream<String> run(String prompt);

  /// Vrai quand un modèle est chargé et prêt pour l'inférence.
  bool get isLoaded;
}
