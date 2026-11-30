import "package:flutter/services.dart";

import "../../../../core/configs/logger.dart";

/// Garde le téléchargement actif quand l'application passe en arrière-plan.
///
/// Les appels ne doivent jamais interrompre un téléchargement : un service
/// refusé par l'OS, une permission absente ou un canal indisponible sont
/// seulement journalisés, et le téléchargement Dart continue normalement.
abstract class BackgroundDownloadService {
  Future<void> start({
    required String title,
    required String body,
    required String channelName,
    required String channelDescription,
  });

  Future<void> updateProgress({
    required String title,
    required String body,
    required int percent,
  });

  Future<void> stop();
}

/// Implémentation `MethodChannel` vers `ModelDownloadService` (Android).
class MethodChannelBackgroundDownloadService
    implements BackgroundDownloadService {
  MethodChannelBackgroundDownloadService({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel(_channelName);

  static const String _channelName = "eloquent/downloads";

  final MethodChannel _channel;

  @override
  Future<void> start({
    required String title,
    required String body,
    required String channelName,
    required String channelDescription,
  }) {
    return _invoke("start", {
      "title": title,
      "body": body,
      "channelName": channelName,
      "channelDescription": channelDescription,
    });
  }

  @override
  Future<void> updateProgress({
    required String title,
    required String body,
    required int percent,
  }) {
    return _invoke("progress", {
      "title": title,
      "body": body,
      "percent": percent,
    });
  }

  @override
  Future<void> stop() => _invoke("stop", const {});

  Future<void> _invoke(String method, Map<String, Object> arguments) async {
    try {
      await _channel.invokeMethod<void>(method, arguments);
    } on MissingPluginException {
      Log.w(
        "Service de téléchargement absent de cette plateforme",
        tag: "BackgroundDownload",
      );
    } on Exception catch (error) {
      Log.w(
        "Service de téléchargement indisponible : $error",
        tag: "BackgroundDownload",
      );
    }
  }
}
