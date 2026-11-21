/// Un fichier constitutif d'un modèle IA embarqué.
///
/// Un bundle LiteRT-LM tient en un fichier, un modèle Sherpa-ONNX en réunit
/// plusieurs : d'où cette granularité plutôt qu'une URL unique par modèle.
class AiModelFile {
  const AiModelFile({
    required this.name,
    required this.url,
    required this.sizeBytes,
    this.sha256,
  });

  /// Nom du fichier une fois installé, aussi utilisé comme nom distant.
  final String name;

  /// Adresse de téléchargement, vide tant que le fichier n'est pas distribué.
  final String url;

  final int sizeBytes;

  /// Empreinte SHA-256 officielle, `null` tant qu'elle n'est pas vérifiée.
  final String? sha256;
}
