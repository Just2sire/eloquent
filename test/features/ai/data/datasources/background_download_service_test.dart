import "package:eloquent/features/ai/data/datasources/background_download_service.dart";
import "package:flutter/services.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel("eloquent/downloads");
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test("le démarrage transmet les textes localisés au service", () async {
    // Arrange
    MethodCall? received;
    messenger.setMockMethodCallHandler(channel, (call) async {
      received = call;
      return null;
    });
    final service = MethodChannelBackgroundDownloadService();

    // Act
    await service.start(
      title: "Téléchargement des modèles",
      body: "Modèle 1 sur 2 · 0 %",
      channelName: "Téléchargements",
      channelDescription: "Progression du téléchargement des modèles",
    );

    // Assert
    expect(received?.method, "start");
    expect(received?.arguments, {
      "title": "Téléchargement des modèles",
      "body": "Modèle 1 sur 2 · 0 %",
      "channelName": "Téléchargements",
      "channelDescription": "Progression du téléchargement des modèles",
    });
  });

  test("la progression transmet le pourcentage", () async {
    // Arrange
    MethodCall? received;
    messenger.setMockMethodCallHandler(channel, (call) async {
      received = call;
      return null;
    });
    final service = MethodChannelBackgroundDownloadService();

    // Act
    await service.updateProgress(title: "Titre", body: "Corps", percent: 42);

    // Assert
    expect(received?.method, "progress");
    expect(received?.arguments, {
      "title": "Titre",
      "body": "Corps",
      "percent": 42,
    });
  });

  test("un service Android indisponible n'interrompt pas l'appelant", () async {
    // Arrange
    messenger.setMockMethodCallHandler(channel, (call) async {
      throw PlatformException(code: "download_service_failed");
    });
    final service = MethodChannelBackgroundDownloadService();

    // Act & Assert
    await expectLater(service.stop(), completes);
  });

  test("une plateforme sans canal natif n'interrompt pas l'appelant", () async {
    // Arrange
    final service = MethodChannelBackgroundDownloadService();

    // Act & Assert
    await expectLater(
      service.start(
        title: "Titre",
        body: "Corps",
        channelName: "Canal",
        channelDescription: "Description",
      ),
      completes,
    );
  });
}
