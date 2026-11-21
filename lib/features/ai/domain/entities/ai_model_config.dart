import "../enums/index.dart";
import "ai_model_file.dart";

/// Description d'un modèle IA embarqué, indépendante de son emplacement local.
class AiModelConfig {
  const AiModelConfig({
    required this.id,
    required this.name,
    required this.type,
    required this.minTier,
    required this.files,
    this.language,
    this.params = const {},
  });

  final String id;
  final String name;
  final AiModelType type;
  final DeviceTier minTier;

  /// Fichiers à télécharger : un seul pour un bundle, plusieurs pour Sherpa.
  final List<AiModelFile> files;

  /// Code ISO 639-1 de la langue du modèle, `null` si multilingue.
  final String? language;

  /// Paramètres d'inférence propres au runtime (température, tokens max…).
  final Map<String, dynamic> params;

  /// Octets à télécharger pour installer le modèle.
  int get sizeBytes => files.fold(0, (total, file) => total + file.sizeBytes);

  /// Vrai quand chaque fichier déclare son empreinte SHA-256.
  bool get isVerified => files.every((file) => file.sha256 != null);
}
