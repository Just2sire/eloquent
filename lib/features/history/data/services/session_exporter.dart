import "../../domain/entities/transcription_session.dart";

/// Formate une [TranscriptionSession] pour l'export (texte brut, Markdown).
///
/// Toutes les méthodes sont pures : pas d'I/O, pas de dépendance framework.
class SessionExporter {
  SessionExporter._();

  /// Texte nettoyé seul — format .txt.
  static String asPlainText(TranscriptionSession session) =>
      session.cleanedText;

  /// Document Markdown structuré avec en-tête, stats et contenu.
  static String asMarkdown(
    TranscriptionSession session, {
    required String formattedDate,
  }) {
    final title = session.title ?? formattedDate;
    final tagLine = session.tags.isNotEmpty
        ? session.tags.map((t) => "#$t").join("  ")
        : null;
    final duration = _formatDuration(session.durationSeconds);

    final buf = StringBuffer()
      ..writeln("# $title")
      ..writeln()
      ..write("**Date :** $formattedDate")
      ..write(" · **Mots :** ${session.wordCount}")
      ..write(" · **Durée :** $duration")
      ..writeln(" · **Débit :** ${session.wpm.round()} mpm");

    if (tagLine != null) {
      buf
        ..writeln()
        ..writeln(tagLine);
    }

    buf
      ..writeln()
      ..writeln("---")
      ..writeln()
      ..write(session.cleanedText);

    return buf.toString();
  }

  /// Nom de fichier suggéré (sans chemin) : slug du titre ou date ISO.
  static String suggestedFileName(
    TranscriptionSession session,
    String extension,
  ) {
    final title = session.title;
    if (title != null && title.isNotEmpty) {
      final slug = title
          .toLowerCase()
          .replaceAll(RegExp(r"[^\w\s-]"), "")
          .trim()
          .replaceAll(RegExp(r"\s+"), "-");
      final truncated = slug.length > 40 ? slug.substring(0, 40) : slug;
      if (truncated.isNotEmpty) return "$truncated.$extension";
    }
    final date = session.createdAt.toIso8601String().substring(0, 10);
    return "eloquent-$date.$extension";
  }

  static String _formatDuration(int seconds) {
    if (seconds < 60) return "${seconds}s";
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return s == 0 ? "${m}m" : "${m}m${s}s";
  }
}
