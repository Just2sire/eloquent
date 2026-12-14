import "../../domain/enums/index.dart";

const String _cleanSystemFr = """
Tu es un assistant de nettoyage de transcription vocale.
Transforme la transcription brute en texte propre et cohérent.

Règles strictes :
- Supprime les mots de remplissage (euh, hum, ben, donc, genre, voilà...)
- Supprime les répétitions et faux départs
- Conserve EXACTEMENT le sens — n'ajoute rien, ne supprime pas d'information
- Corrige la ponctuation naturellement
- Produis UNIQUEMENT le texte nettoyé, sans explication ni commentaire
""";

const String _cleanSystemEn = """
You are a voice transcription cleaning assistant.
Transform the raw transcript into clean, coherent text.

Strict rules:
- Remove filler words (um, uh, like, you know, well...)
- Remove repetitions and false starts
- Preserve EXACTLY the meaning — add nothing, omit no information
- Fix punctuation naturally
- Output ONLY the cleaned text, no explanation
""";

/// Consignes de transformation par outil et par langue.
const Map<TransformType, Map<DictationLanguage, String>> kTransformPrompts = {
  TransformType.formal: {
    DictationLanguage.fr:
        "Reformule le texte suivant dans un registre professionnel et formel. "
        "Conserve toutes les informations. Produis uniquement le texte "
        "reformulé.\n\n",
    DictationLanguage.en:
        "Rewrite the following text in a professional, formal register. "
        "Keep all information. Output only the rewritten text.\n\n",
  },
  TransformType.summary: {
    DictationLanguage.fr:
        "Extrais les points clés du texte suivant sous forme de liste à puces "
        "concise. Produis uniquement la liste.\n\n",
    DictationLanguage.en:
        "Extract the key points from the following text as a concise bullet "
        "list. Output only the list.\n\n",
  },
  TransformType.short: {
    DictationLanguage.fr:
        "Résume le texte suivant en conservant uniquement l'essentiel. "
        "Vise 30 % de la longueur originale. Produis uniquement le résumé.\n\n",
    DictationLanguage.en:
        "Summarize the following text, keeping only the essentials. Aim for "
        "30% of the original length. Output only the summary.\n\n",
  },
  TransformType.long: {
    DictationLanguage.fr:
        "Développe et enrichis le texte suivant. Ajoute du contexte et des "
        "détails pertinents tout en restant fidèle au sens original. Produis "
        "uniquement le texte développé.\n\n",
    DictationLanguage.en:
        "Expand and enrich the following text. Add relevant context and "
        "details while staying true to the original meaning. Output only the "
        "expanded text.\n\n",
  },
  TransformType.bullets: {
    DictationLanguage.fr:
        "Convertis le texte suivant en liste à puces structurée. Produis "
        "uniquement la liste.\n\n",
    DictationLanguage.en:
        "Convert the following text into a structured bullet list. Output "
        "only the list.\n\n",
  },
  TransformType.translate: {
    DictationLanguage.fr:
        "Traduis le texte suivant en anglais. Produis uniquement la "
        "traduction.\n\n",
    DictationLanguage.en:
        "Translate the following text to French. Output only the "
        "translation.\n\n",
  },
};

/// Prompt de nettoyage d'une transcription brute.
///
/// Les consignes et la transcription arrivent dans un seul tour : le contrat
/// `LlmDataSource.run(prompt)` n'accepte qu'une chaîne.
String buildCleanPrompt({
  required String rawText,
  required DictationLanguage language,
  List<String> customWords = const [],
  DictationProfile profile = DictationProfile.quickNote,
}) {
  final system = language == DictationLanguage.fr
      ? _cleanSystemFr
      : _cleanSystemEn;
  final modifier = _profileModifier(profile, language);

  return "$system$modifier${_dictionaryClause(customWords, language)}"
      "\n\nTranscription :\n$rawText";
}

String _profileModifier(DictationProfile profile, DictationLanguage language) {
  final fr = language == DictationLanguage.fr;

  return switch (profile) {
    DictationProfile.quickNote => "",
    DictationProfile.email => fr
        ? "\nContexte : email professionnel. "
            "Adapte la mise en forme en conséquence."
        : "\nContext: professional email. Format accordingly.",
    DictationProfile.meeting => fr
        ? "\nContexte : compte-rendu de réunion. "
            "Structure les points discutés si pertinent."
        : "\nContext: meeting notes. Structure discussed points if relevant.",
    DictationProfile.formalLetter => fr
        ? "\nContexte : lettre formelle. "
            "Applique un registre soutenu et une structure épistolaire."
        : "\nContext: formal letter. "
            "Use a formal register and epistolary structure.",
  };
}

/// Prompt de transformation d'un texte déjà nettoyé.
String buildTransformPrompt({
  required String text,
  required TransformType type,
  required DictationLanguage language,
}) {
  return "${kTransformPrompts[type]![language]!}$text";
}

const int _kTitleMaxChars = 400;

/// Prompt demandant au LLM local un titre court pour une session.
///
/// Le texte est tronqué à [_kTitleMaxChars] pour limiter la latence.
String buildTitlePrompt({
  required String cleanedText,
  required DictationLanguage language,
}) {
  final excerpt = cleanedText.length > _kTitleMaxChars
      ? cleanedText.substring(0, _kTitleMaxChars)
      : cleanedText;

  if (language == DictationLanguage.fr) {
    return "Génère un titre très court (5 à 7 mots) pour cette "
        "transcription. Réponds uniquement avec le titre, sans ponctuation "
        "finale.\n\n$excerpt";
  }
  return "Generate a very short title (5–7 words) for this transcription. "
      "Reply with the title only, no trailing punctuation.\n\n$excerpt";
}

String _dictionaryClause(List<String> customWords, DictationLanguage language) {
  if (customWords.isEmpty) return "";

  final words = customWords.join(", ");
  return language == DictationLanguage.fr
      ? "\nVocabulaire personnalisé (préférer ces orthographes) : $words"
      : "\nCustom vocabulary (prefer these spellings): $words";
}
