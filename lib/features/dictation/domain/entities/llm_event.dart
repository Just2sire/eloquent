/// Événement émis par `LlmDataSource.chat` pendant l'inférence avec outils.
sealed class LlmEvent {
  const LlmEvent();
}

/// Token de texte généré au fil de la réponse.
class LlmTextToken extends LlmEvent {
  const LlmTextToken(this.token);

  final String token;
}

/// Génération terminée ; [text] est le texte final agrégé.
class LlmDone extends LlmEvent {
  const LlmDone(this.text);

  final String text;
}
