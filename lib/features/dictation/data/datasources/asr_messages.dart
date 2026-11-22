import "dart:typed_data";

/// Commandes envoyées de l'isolate principal vers l'isolate ASR.
sealed class AsrCommand {
  const AsrCommand();
}

/// Charge le modèle et prépare le moteur de décodage.
class AsrInitCommand extends AsrCommand {
  const AsrInitCommand({required this.modelDir, required this.numThreads});

  final String modelDir;
  final int numThreads;
}

/// Réinitialise le moteur pour une nouvelle session de dictée.
class AsrResetCommand extends AsrCommand {
  const AsrResetCommand();
}

/// Ajoute un morceau de PCM 16 bits little-endian mono 16 kHz.
class AsrAudioCommand extends AsrCommand {
  const AsrAudioCommand(this.pcm16);

  final Uint8List pcm16;
}

/// Force le traitement des derniers échantillons.
class AsrFlushCommand extends AsrCommand {
  const AsrFlushCommand();
}

/// Arrête l'isolate.
class AsrShutdownCommand extends AsrCommand {
  const AsrShutdownCommand();
}

/// Événements renvoyés par l'isolate ASR.
sealed class AsrEvent {
  const AsrEvent();
}

/// Le modèle est chargé, le décodage peut commencer.
class AsrReadyEvent extends AsrEvent {
  const AsrReadyEvent();
}

/// Nouveau texte disponible, `isFinal` pour le dernier fragment.
class AsrPartialEvent extends AsrEvent {
  const AsrPartialEvent({required this.text, this.isFinal = false});

  final String text;
  final bool isFinal;
}

/// Une erreur est survenue dans l'isolate ASR.
class AsrFailureEvent extends AsrEvent {
  const AsrFailureEvent(this.message);

  final String message;
}
