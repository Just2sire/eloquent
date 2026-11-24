/// Stratégie de modèles choisie par l'utilisateur pour la dictée.
///
/// - [dual] : un modèle ASR dédié (Zipformer, streaming) + un LLM de nettoyage
///   (Qwen). Robuste, léger, transcription en temps réel. Défaut.
/// - [single] : un seul modèle multimodal (Gemma 4 E2B) assure l'ASR et le
///   nettoyage. Plus lourd (RAM, téléchargement), réservé aux appareils ≥ 8 Go.
enum ModelStrategy { dual, single }
