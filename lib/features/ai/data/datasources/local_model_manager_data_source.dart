import "dart:io";

import "package:crypto/crypto.dart";

import "../../../../core/errors/app_error.dart";
import "../../domain/entities/index.dart";
import "model_manager_data_source.dart";

/// Valeur renvoyée quand l'espace libre ne peut pas être mesuré.
const kUnknownAvailableStorageMb = -1;

/// Stockage local des modèles, dans le dossier privé de l'application.
///
/// Un modèle occupe un dossier par identifiant, qui regroupe tous ses
/// fichiers : quatre pour le Zipformer, un seul pour un bundle LiteRT-LM.
class LocalModelManagerDataSource implements ModelManagerDataSource {
  LocalModelManagerDataSource(this._modelsRoot);

  final Directory _modelsRoot;

  /// Chemin du modèle installé : le fichier pour un bundle unique, le dossier
  /// pour un modèle multi-fichiers.
  @override
  String getModelPath(AiModelConfig config) {
    final modelDirectory = _modelDirectory(config);
    if (config.files.length == 1) {
      return "${modelDirectory.path}/${config.files.single.name}";
    }
    return modelDirectory.path;
  }

  /// Vrai quand chaque fichier est présent et fait la taille annoncée.
  @override
  Future<bool> isDownloaded(AiModelConfig config) async {
    final modelDirectory = _modelDirectory(config);
    for (final file in config.files) {
      final installed = File("${modelDirectory.path}/${file.name}");
      if (!installed.existsSync()) return false;
      if (installed.lengthSync() != file.sizeBytes) return false;
    }
    return true;
  }

  /// Vrai quand chaque empreinte SHA-256 correspond au fichier installé.
  ///
  /// Un fichier sans empreinte ne peut pas être validé : la méthode renvoie
  /// faux plutôt que de déclarer conforme un contenu invérifiable.
  @override
  Future<bool> verifyChecksum(AiModelConfig config) async {
    final modelDirectory = _modelDirectory(config);
    for (final file in config.files) {
      final expected = file.sha256;
      if (expected == null) return false;

      final installed = File("${modelDirectory.path}/${file.name}");
      if (!installed.existsSync()) return false;

      final digest = await _digestOf(installed, file.name);
      if (digest.toString() != expected) return false;
    }
    return true;
  }

  /// Supprime le dossier du modèle, sans erreur s'il est déjà absent.
  @override
  Future<void> deleteModel(AiModelConfig config) async {
    final modelDirectory = _modelDirectory(config);
    if (!modelDirectory.existsSync()) return;

    try {
      await modelDirectory.delete(recursive: true);
    } on FileSystemException catch (error) {
      throw ModelStorageError(
        "Failed to delete model ${config.id}: $error",
        cause: error,
      );
    }
  }

  /// Espace libre de l'appareil, en mégaoctets.
  @override
  Future<int> getAvailableStorageMb() async {
    // TODO(Just2sire): [Phase 1] Mesurer l'espace libre réel via un canal
    // natif (StatFs) : `dart:io` ne l'expose pas et aucun plugin de stockage
    // n'est validé dans `docs/specs-techniques.md`.
    return kUnknownAvailableStorageMb;
  }

  Directory _modelDirectory(AiModelConfig config) {
    return Directory("${_modelsRoot.path}/${config.id}");
  }

  Future<Digest> _digestOf(File file, String fileName) async {
    try {
      return await sha256.bind(file.openRead()).first;
    } on FileSystemException catch (error) {
      throw ModelStorageError(
        "Failed to read $fileName: $error",
        cause: error,
      );
    }
  }
}
