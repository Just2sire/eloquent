import "dart:async";
import "dart:convert";
import "dart:io";
import "dart:typed_data";

import "package:crypto/crypto.dart";
import "package:dio/dio.dart";
import "package:eloquent/core/errors/app_error.dart";
import "package:eloquent/features/ai/data/datasources/index.dart";
import "package:eloquent/features/ai/domain/entities/index.dart";
import "package:eloquent/features/ai/domain/enums/index.dart";
import "package:flutter_test/flutter_test.dart";

const _modelId = "modele-de-test";

/// Fichier déclaré dans un modèle, empreinte calculée sur `content`.
AiModelFile _modelFile(String name, String content, {String? url}) {
  final bytes = utf8.encode(content);
  return AiModelFile(
    name: name,
    url: url ?? "https://example.test/$name",
    sizeBytes: bytes.length,
    sha256: sha256Of(bytes),
  );
}

/// Empreinte SHA-256 de `bytes`, réutilisée par les tests.
String sha256Of(List<int> bytes) {
  return sha256.convert(bytes).toString();
}

AiModelConfig _config(String id, List<AiModelFile> files) {
  return AiModelConfig(
    id: id,
    name: "Modèle de test",
    type: AiModelType.llm,
    minTier: DeviceTier.tier1,
    files: files,
  );
}

/// Adaptateur Dio qui répond sans réseau et garde trace des requêtes.
class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this._respond);

  final Future<ResponseBody> Function(RequestOptions options) _respond;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    requests.add(options);
    return _respond(options);
  }

  @override
  void close({bool force = false}) {}
}

/// Adaptateur qui envoie un octet puis ne termine jamais le flux.
class _StalledAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final controller = StreamController<Uint8List>()
      ..add(Uint8List.fromList([1, 2, 3]));

    unawaited(
      cancelFuture?.whenComplete(() {
        if (controller.isClosed) return;
        controller
          ..addError(
            DioException.requestCancelled(
              requestOptions: options,
              reason: "cancelled",
            ),
          )
          ..close();
      }),
    );

    return ResponseBody(controller.stream, 200);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late Directory root;

  setUp(() {
    root = Directory.systemTemp.createTempSync("eloquent_models_");
  });

  tearDown(() {
    if (root.existsSync()) root.deleteSync(recursive: true);
  });

  group("download", () {
    test("écrit le fichier et valide son empreinte", () async {
      // Arrange
      const content = "contenu du modèle";
      final config = _config(_modelId, [_modelFile("modele.bin", content)]);
      final adapter = _FakeAdapter(
        (_) async => ResponseBody.fromBytes(utf8.encode(content), 200),
      );
      final downloader = DioModelDownloader(
        root,
        dio: Dio()..httpClientAdapter = adapter,
      );

      // Act
      await downloader.download(config);

      // Assert
      final installed = File("${root.path}/$_modelId/modele.bin");
      expect(installed.readAsStringSync(), content);
    });

    test("ignore un fichier déjà complet", () async {
      // Arrange
      const content = "déjà là";
      final config = _config(_modelId, [_modelFile("modele.bin", content)]);
      final directory = Directory("${root.path}/$_modelId")
        ..createSync(recursive: true);
      File("${directory.path}/modele.bin").writeAsStringSync(content);
      final adapter = _FakeAdapter(
        (_) async => ResponseBody.fromBytes(const [], 200),
      );
      final downloader = DioModelDownloader(
        root,
        dio: Dio()..httpClientAdapter = adapter,
      );

      // Act
      await downloader.download(config);

      // Assert
      expect(adapter.requests, isEmpty);
    });

    test("reprend un fichier partiel avec l'en-tête Range", () async {
      // Arrange
      const content = "contenu complet";
      final bytes = utf8.encode(content);
      final config = _config(_modelId, [_modelFile("modele.bin", content)]);
      final directory = Directory("${root.path}/$_modelId")
        ..createSync(recursive: true);
      File("${directory.path}/modele.bin.part").writeAsBytesSync(
        bytes.sublist(0, 4),
      );
      final adapter = _FakeAdapter(
        (options) async {
          expect(options.headers["Range"], "bytes=4-");
          return ResponseBody.fromBytes(bytes.sublist(4), 206);
        },
      );
      final downloader = DioModelDownloader(
        root,
        dio: Dio()..httpClientAdapter = adapter,
      );

      // Act
      await downloader.download(config);

      // Assert
      final installed = File("${directory.path}/modele.bin");
      expect(installed.readAsBytesSync(), bytes);
    });

    test("recommence de zéro quand le serveur ignore la reprise", () async {
      // Arrange
      const content = "contenu complet";
      final bytes = utf8.encode(content);
      final config = _config(_modelId, [_modelFile("modele.bin", content)]);
      final directory = Directory("${root.path}/$_modelId")
        ..createSync(recursive: true);
      File("${directory.path}/modele.bin.part").writeAsBytesSync(
        bytes.sublist(0, 4),
      );
      final adapter = _FakeAdapter(
        (options) async => ResponseBody.fromBytes(bytes, 200),
      );
      final downloader = DioModelDownloader(
        root,
        dio: Dio()..httpClientAdapter = adapter,
      );

      // Act
      await downloader.download(config);

      // Assert
      expect(adapter.requests, hasLength(2));
      expect(adapter.requests.last.headers["Range"], isNull);
    });

    test("signale une empreinte non conforme et supprime le partiel", () async {
      // Arrange
      final config = _config(_modelId, [_modelFile("modele.bin", "attendu")]);
      final adapter = _FakeAdapter(
        (_) async => ResponseBody.fromBytes(utf8.encode("autre!!"), 200),
      );
      final downloader = DioModelDownloader(
        root,
        dio: Dio()..httpClientAdapter = adapter,
      );

      // Act
      final download = downloader.download(config);

      // Assert
      await expectLater(download, throwsA(isA<ModelChecksumError>()));
      expect(
        File("${root.path}/$_modelId/modele.bin.part").existsSync(),
        isFalse,
      );
    });

    test("refuse un fichier sans empreinte", () async {
      // Arrange
      final config = _config(_modelId, [
        const AiModelFile(
          name: "modele.bin",
          url: "https://example.test/modele.bin",
          sizeBytes: 3,
        ),
      ]);
      final downloader = DioModelDownloader(root);

      // Act
      final download = downloader.download(config);

      // Assert
      await expectLater(download, throwsA(isA<ModelDownloadError>()));
    });

    test("refuse un fichier sans adresse", () async {
      // Arrange
      final config = _config(_modelId, [
        _modelFile("modele.bin", "abc", url: ""),
      ]);
      final downloader = DioModelDownloader(root);

      // Act
      final download = downloader.download(config);

      // Assert
      await expectLater(download, throwsA(isA<ModelDownloadError>()));
    });

    test("atteint une progression complète sur plusieurs fichiers", () async {
      // Arrange
      final config = _config(_modelId, [
        _modelFile("a.bin", "abc"),
        _modelFile("b.bin", "de"),
      ]);
      final adapter = _FakeAdapter((options) async {
        final content = options.path.endsWith("a.bin") ? "abc" : "de";
        return ResponseBody.fromBytes(utf8.encode(content), 200);
      });
      final downloader = DioModelDownloader(
        root,
        dio: Dio()..httpClientAdapter = adapter,
      );
      final progress = <double>[];

      // Act
      await downloader.download(
        config,
        onProgress: (fraction, _, _) => progress.add(fraction),
      );

      // Assert
      expect(progress.last, 1.0);
    });

    test("signale une erreur HTTP", () async {
      // Arrange
      final config = _config(_modelId, [_modelFile("modele.bin", "abc")]);
      final adapter = _FakeAdapter(
        (_) async => ResponseBody.fromBytes(const [], 404),
      );
      final downloader = DioModelDownloader(
        root,
        dio: Dio()..httpClientAdapter = adapter,
      );

      // Act
      final download = downloader.download(config);

      // Assert
      await expectLater(download, throwsA(isA<ModelDownloadError>()));
    });

    test("interrompt le téléchargement sur annulation", () async {
      // Arrange
      final config = _config(_modelId, [_modelFile("modele.bin", "abc")]);
      final downloader = DioModelDownloader(
        root,
        dio: Dio()..httpClientAdapter = _StalledAdapter(),
      );

      // Act
      final download = downloader.download(config);
      final expectation = expectLater(
        download,
        throwsA(isA<ModelDownloadCancelledError>()),
      );
      await pumpEventQueue();
      await downloader.cancelDownload(config.id);

      // Assert
      await expectation;
    });
  });

  group("cancelDownload", () {
    test("ne lève rien sans téléchargement en cours", () async {
      // Arrange
      final downloader = DioModelDownloader(root);

      // Act
      final cancellation = downloader.cancelDownload(_modelId);

      // Assert
      await expectLater(cancellation, completes);
    });
  });
}
