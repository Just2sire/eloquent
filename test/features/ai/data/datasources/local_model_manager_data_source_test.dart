import "dart:convert";
import "dart:io";

import "package:crypto/crypto.dart";
import "package:eloquent/features/ai/data/datasources/index.dart";
import "package:eloquent/features/ai/domain/entities/index.dart";
import "package:eloquent/features/ai/domain/enums/index.dart";
import "package:flutter_test/flutter_test.dart";

const _modelId = "modele-de-test";

/// Écrit `content` dans le fichier `name` du dossier du modèle.
File _writeModelFile(Directory root, String name, String content) {
  final directory = Directory("${root.path}/$_modelId")
    ..createSync(recursive: true);
  return File("${directory.path}/$name")..writeAsStringSync(content);
}

/// Fichier déclaré dans un modèle, empreinte calculée sur `content`.
AiModelFile _modelFile(
  String name,
  String content, {
  bool withChecksum = true,
}) {
  final bytes = utf8.encode(content);
  return AiModelFile(
    name: name,
    url: "https://example.test/$name",
    sizeBytes: bytes.length,
    sha256: withChecksum ? sha256.convert(bytes).toString() : null,
  );
}

AiModelConfig _config(List<AiModelFile> files) {
  return AiModelConfig(
    id: _modelId,
    name: "Modèle de test",
    type: AiModelType.llm,
    minTier: DeviceTier.tier1,
    files: files,
  );
}

void main() {
  late Directory root;
  late LocalModelManagerDataSource dataSource;

  setUp(() {
    root = Directory.systemTemp.createTempSync("eloquent_models_");
    dataSource = LocalModelManagerDataSource(root);
  });

  tearDown(() {
    if (root.existsSync()) root.deleteSync(recursive: true);
  });

  group("getModelPath", () {
    test("retourne le fichier d'un bundle unique", () {
      // Arrange
      final config = _config([_modelFile("modele.litertlm", "contenu")]);

      // Act
      final path = dataSource.getModelPath(config);

      // Assert
      expect(path, "${root.path}/$_modelId/modele.litertlm");
    });

    test("retourne le dossier d'un modèle multi-fichiers", () {
      // Arrange
      final config = _config([
        _modelFile("encoder.onnx", "a"),
        _modelFile("tokens.txt", "b"),
      ]);

      // Act
      final path = dataSource.getModelPath(config);

      // Assert
      expect(path, "${root.path}/$_modelId");
    });
  });

  group("isDownloaded", () {
    test("faux quand un fichier manque", () async {
      // Arrange
      final config = _config([
        _modelFile("encoder.onnx", "a"),
        _modelFile("decoder.onnx", "b"),
      ]);
      _writeModelFile(root, "encoder.onnx", "a");

      // Act
      final isDownloaded = await dataSource.isDownloaded(config);

      // Assert
      expect(isDownloaded, isFalse);
    });

    test("vrai quand tous les fichiers ont la taille annoncée", () async {
      // Arrange
      final config = _config([
        _modelFile("encoder.onnx", "abc"),
        _modelFile("tokens.txt", "de"),
      ]);
      _writeModelFile(root, "encoder.onnx", "abc");
      _writeModelFile(root, "tokens.txt", "de");

      // Act
      final isDownloaded = await dataSource.isDownloaded(config);

      // Assert
      expect(isDownloaded, isTrue);
    });

    test("faux quand la taille diffère", () async {
      // Arrange
      final config = _config([_modelFile("modele.litertlm", "contenu")]);
      _writeModelFile(root, "modele.litertlm", "court");

      // Act
      final isDownloaded = await dataSource.isDownloaded(config);

      // Assert
      expect(isDownloaded, isFalse);
    });
  });

  group("verifyChecksum", () {
    test("vrai quand l'empreinte correspond au fichier", () async {
      // Arrange
      final config = _config([_modelFile("modele.litertlm", "contenu")]);
      _writeModelFile(root, "modele.litertlm", "contenu");

      // Act
      final isValid = await dataSource.verifyChecksum(config);

      // Assert
      expect(isValid, isTrue);
    });

    test("faux quand le contenu a été altéré", () async {
      // Arrange
      final config = _config([_modelFile("modele.litertlm", "contenu")]);
      _writeModelFile(root, "modele.litertlm", "altere");

      // Act
      final isValid = await dataSource.verifyChecksum(config);

      // Assert
      expect(isValid, isFalse);
    });

    test("faux quand aucune empreinte n'est déclarée", () async {
      // Arrange
      final config = _config([
        _modelFile("modele.litertlm", "contenu", withChecksum: false),
      ]);
      _writeModelFile(root, "modele.litertlm", "contenu");

      // Act
      final isValid = await dataSource.verifyChecksum(config);

      // Assert
      expect(isValid, isFalse);
    });
  });

  group("deleteModel", () {
    test("supprime le dossier du modèle", () async {
      // Arrange
      final config = _config([_modelFile("modele.litertlm", "contenu")]);
      _writeModelFile(root, "modele.litertlm", "contenu");

      // Act
      await dataSource.deleteModel(config);

      // Assert
      expect(Directory("${root.path}/$_modelId").existsSync(), isFalse);
    });

    test("ne lève rien quand le modèle est déjà absent", () async {
      // Arrange
      final config = _config([_modelFile("modele.litertlm", "contenu")]);

      // Act
      final deletion = dataSource.deleteModel(config);

      // Assert
      await expectLater(deletion, completes);
    });
  });

  group("getAvailableStorageMb", () {
    test("signale l'absence de mesure par le sentinelle", () async {
      // Arrange / Act
      final availableMb = await dataSource.getAvailableStorageMb();

      // Assert
      expect(availableMb, kUnknownAvailableStorageMb);
    });
  });
}
