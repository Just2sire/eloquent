import "dart:io";

import "package:crypto/crypto.dart";
import "package:dio/dio.dart" hide ProgressCallback;

import "../../../../core/errors/app_error.dart";
import "../../domain/entities/index.dart";
import "model_downloader.dart";
import "model_manager_data_source.dart";
import "model_paths.dart";

/// Téléchargement HTTP des modèles, avec reprise et vérification SHA-256.
///
/// Chaque fichier arrive dans un `<nom>.part` renommé une fois son empreinte
/// validée : un téléchargement interrompu reprend là où il s'était arrêté, et
/// un fichier corrompu ne peut jamais prendre la place du fichier installé.
class DioModelDownloader implements ModelDownloader {
  DioModelDownloader(this._modelsRoot, {Dio? dio}) : _dio = dio ?? Dio();

  final Directory _modelsRoot;
  final Dio _dio;
  final Map<String, CancelToken> _cancelTokens = {};

  @override
  Future<void> download(
    AiModelConfig config, {
    ProgressCallback? onProgress,
  }) async {
    final directory = modelDirectoryFor(_modelsRoot, config);
    if (!directory.existsSync()) directory.createSync(recursive: true);

    final totalBytes = config.sizeBytes;
    final cancelToken = _cancelTokens.putIfAbsent(
      config.id,
      CancelToken.new,
    );
    var completedBytes = 0;

    try {
      for (final file in config.files) {
        final installed = File("${directory.path}/${file.name}");
        if (_isComplete(installed, file)) {
          completedBytes += file.sizeBytes;
          _report(onProgress, completedBytes, totalBytes);
          continue;
        }

        await _downloadFile(
          file: file,
          directory: directory,
          completedBytes: completedBytes,
          totalBytes: totalBytes,
          cancelToken: cancelToken,
          onProgress: onProgress,
        );
        completedBytes += file.sizeBytes;
      }
    } finally {
      _cancelTokens.remove(config.id);
    }
  }

  @override
  Future<void> cancelDownload(String modelId) async {
    final cancelToken = _cancelTokens.remove(modelId);
    cancelToken?.cancel("Download cancelled");
  }

  bool _isComplete(File file, AiModelFile spec) {
    return file.existsSync() && file.lengthSync() == spec.sizeBytes;
  }

  Future<void> _downloadFile({
    required AiModelFile file,
    required Directory directory,
    required int completedBytes,
    required int totalBytes,
    required CancelToken cancelToken,
    required ProgressCallback? onProgress,
  }) async {
    final expectedChecksum = file.sha256;
    if (expectedChecksum == null) {
      throw ModelDownloadError(
        "No checksum declared for ${file.name}: refusing an unverifiable "
        "download",
      );
    }
    if (file.url.isEmpty) {
      throw ModelDownloadError("No download URL declared for ${file.name}");
    }

    final target = File("${directory.path}/${file.name}");
    final part = File("${target.path}.part");
    final offset = _resumeOffset(part, file.sizeBytes);
    _report(onProgress, completedBytes + offset, totalBytes);

    try {
      await _fetch(
        file: file,
        part: part,
        offset: offset,
        completedBytes: completedBytes,
        totalBytes: totalBytes,
        cancelToken: cancelToken,
        onProgress: onProgress,
      );
    } on DioException catch (error) {
      if (error.type == DioExceptionType.cancel) {
        throw const ModelDownloadCancelledError();
      }
      throw ModelDownloadError(
        "Download failed for ${file.name}: ${error.message ?? error.type.name}",
        cause: error,
      );
    }

    await _verify(part, file, expectedChecksum);
    if (target.existsSync()) target.deleteSync();
    await part.rename(target.path);
  }

  /// Taille déjà reçue, ou zéro si le partiel est vide, complet ou incohérent.
  int _resumeOffset(File part, int expectedSize) {
    if (!part.existsSync()) return 0;

    final length = part.lengthSync();
    if (length > 0 && length < expectedSize) return length;

    part.deleteSync();
    return 0;
  }

  /// Télécharge en streaming, avec reprise `Range`, en deux tentatives.
  Future<void> _fetch({
    required AiModelFile file,
    required File part,
    required int offset,
    required int completedBytes,
    required int totalBytes,
    required CancelToken cancelToken,
    required ProgressCallback? onProgress,
  }) async {
    var start = offset;

    for (var attempt = 0; attempt < 2; attempt++) {
      final response = await _dio.get<ResponseBody>(
        file.url,
        cancelToken: cancelToken,
        options: Options(
          responseType: ResponseType.stream,
          followRedirects: true,
          headers: start > 0 ? {"Range": "bytes=$start-"} : const {},
        ),
      );

      final status = response.statusCode ?? 0;
      if (status != 200 && status != 206) {
        throw ModelDownloadError("HTTP $status on ${file.url}");
      }

      // Le serveur a ignoré `Range` : on repart de zéro plutôt que de coller
      // deux fois le début du fichier.
      if (start > 0 && status != 206) {
        if (part.existsSync()) part.deleteSync();
        start = 0;
        continue;
      }

      final body = response.data;
      if (body == null) {
        throw ModelDownloadError("Empty response for ${file.name}");
      }

      await _writeStream(
        body: body,
        part: part,
        start: start,
        completedBytes: completedBytes,
        totalBytes: totalBytes,
        onProgress: onProgress,
      );
      return;
    }

    throw ModelDownloadError(
      "Server ignored the resume request for ${file.url}",
    );
  }

  Future<void> _writeStream({
    required ResponseBody body,
    required File part,
    required int start,
    required int completedBytes,
    required int totalBytes,
    required ProgressCallback? onProgress,
  }) async {
    final sink = part.openWrite(
      mode: start > 0 ? FileMode.append : FileMode.write,
    );
    var received = start;

    try {
      await for (final chunk in body.stream) {
        sink.add(chunk);
        received += chunk.length;
        _report(onProgress, completedBytes + received, totalBytes);
      }
    } finally {
      await sink.close();
    }
  }

  Future<void> _verify(
    File part,
    AiModelFile file,
    String expectedChecksum,
  ) async {
    final size = part.lengthSync();
    if (size != file.sizeBytes) {
      throw ModelDownloadError(
        "Unexpected size for ${file.name}: $size bytes instead of "
        "${file.sizeBytes}",
      );
    }

    final digest = await sha256.bind(part.openRead()).first;
    if (digest.toString() != expectedChecksum) {
      part.deleteSync();
      throw ModelChecksumError(file.name);
    }
  }

  void _report(ProgressCallback? onProgress, int downloaded, int total) {
    if (onProgress == null) return;

    final fraction = total == 0 ? 0.0 : downloaded / total;
    onProgress(fraction.clamp(0.0, 1.0), downloaded, total);
  }
}
