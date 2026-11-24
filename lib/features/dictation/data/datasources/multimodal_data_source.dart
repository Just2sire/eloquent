import "dart:typed_data";

/// Source multimodale on-device : un seul modèle (Gemma 4) qui transcrit
/// l'audio **et** nettoie le texte.
///
/// Utilisée par le mode `single` : le modèle est chargé une seule fois, puis
/// sert successivement à la transcription puis au nettoyage.
abstract class MultimodalDataSource {
  /// Charge le modèle depuis `modelPath` avec ses paramètres d'inférence.
  Future<void> load(String modelPath, {Map<String, dynamic> params = const {}});

  /// Libère la mémoire du modèle.
  Future<void> unload();

  /// Transcrit un WAV 16 kHz mono 16 bits, en émettant le texte au fil de la
  /// génération. `language` est un code ISO 639-1 (`"fr"`), indicatif.
  Stream<String> transcribe(Uint8List wav, {String? language});

  /// Émet le texte généré pour un prompt (nettoyage, transformation).
  Stream<String> run(String prompt);

  /// Vrai quand le modèle est chargé et prêt.
  bool get isLoaded;
}
