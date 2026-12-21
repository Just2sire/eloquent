/// Outil qu'un LLM local peut appeler pendant l'inférence.
class LlmTool {
  const LlmTool({
    required this.name,
    required this.description,
    required this.parameters,
    required this.handler,
  });

  final String name;
  final String description;

  /// Schéma JSON des paramètres de l'outil (JSON Schema, objet `type: object`).
  final Map<String, dynamic> parameters;

  /// Exécuté quand le modèle appelle cet outil ; reçoit les arguments parsés
  /// et renvoie un résultat texte transmis au modèle.
  final Future<String> Function(Map<String, dynamic> args) handler;
}
