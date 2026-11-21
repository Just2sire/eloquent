import "../enums/index.dart";

/// Description d'un modèle IA embarqué, indépendante de son emplacement local.
class AiModelConfig {
  const AiModelConfig({
    required this.id,
    required this.name,
    required this.type,
    required this.downloadUrl,
    required this.filename,
    required this.sizeBytes,
    required this.minTier,
    this.sha256,
    this.language,
    this.params = const {},
  });

  final String id;
  final String name;
  final AiModelType type;

  /// Adresse de téléchargement, vide tant que le modèle n'est pas distribué.
  final String downloadUrl;

  final String filename;
  final int sizeBytes;

  /// Empreinte SHA-256 officielle, `null` tant qu'elle n'est pas vérifiée.
  final String? sha256;

  final DeviceTier minTier;

  /// Code ISO 639-1 de la langue du modèle, `null` si multilingue.
  final String? language;

  /// Paramètres d'inférence propres au runtime (température, tokens max…).
  final Map<String, dynamic> params;
}
