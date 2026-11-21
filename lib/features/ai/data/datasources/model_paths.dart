import "dart:io";

import "../../domain/entities/index.dart";

/// Dossier d'un modèle sous la racine des modèles installés.
Directory modelDirectoryFor(Directory modelsRoot, AiModelConfig config) {
  return Directory("${modelsRoot.path}/${config.id}");
}
