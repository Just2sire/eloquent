import "../../features/ai/domain/entities/index.dart";
import "../../features/ai/domain/enums/index.dart";

// Décisions validées POC 0.1 → 0.3 (19–20 novembre 2026, SM-G973U Tier 1).
// Runtimes : flutter_edge_ai_litertlm (LLM GPU), sherpa_onnx (ASR),
// onnxruntime (embeddings, Phase 2).
//
// TODO(Just2sire): [Phase 1] Renseigner les empreintes SHA-256 officielles :
// tous les modèles ont `sha256: null` tant que les fichiers n'ont pas été
// vérifiés manuellement.

// ── ASR ─────────────────────────────────────────────────────────────

/// Zipformer français en streaming, modèle ASR par défaut du Tier 1.
const kZipformerFr = AiModelConfig(
  id: "zipformer-fr",
  name: "Zipformer FR (Tier 1)",
  type: AiModelType.asr,
  downloadUrl:
      "https://github.com/k2-fsa/sherpa-onnx/releases/download/asr-models/"
      "sherpa-onnx-streaming-zipformer-fr-2023-04-14.tar.bz2",
  filename: "sherpa-onnx-streaming-zipformer-fr-2023-04-14.tar.bz2",
  sizeBytes: 65000000,
  minTier: DeviceTier.tier1,
  language: "fr",
);

/// Whisper base, repli multilingue quand le Zipformer échoue.
const kWhisperBaseFr = AiModelConfig(
  id: "whisper-base-fr",
  name: "Whisper Base (FR, fallback multilingue)",
  type: AiModelType.asr,
  downloadUrl:
      "https://github.com/k2-fsa/sherpa-onnx/releases/download/asr-models/"
      "sherpa-onnx-whisper-base.tar.bz2",
  filename: "sherpa-onnx-whisper-base.tar.bz2",
  sizeBytes: 148000000,
  minTier: DeviceTier.tier1,
  language: "fr",
);

/// Whisper small, modèle ASR des appareils Tier 2 et 3.
const kWhisperSmallFr = AiModelConfig(
  id: "whisper-small-fr",
  name: "Whisper Small (Tier 2 ASR)",
  type: AiModelType.asr,
  downloadUrl:
      "https://github.com/k2-fsa/sherpa-onnx/releases/download/asr-models/"
      "sherpa-onnx-whisper-small.tar.bz2",
  filename: "sherpa-onnx-whisper-small.tar.bz2",
  sizeBytes: 244000000,
  minTier: DeviceTier.tier2,
  language: "fr",
);

// ── LLM — format .litertlm (flutter_edge_ai_litertlm, GPU OpenCL) ───

// TODO(Just2sire): [Phase 1] Renseigner l'URL du bundle Kaggle / Google AI
// Edge : `downloadUrl` est vide tant que le bundle n'est pas publié.

/// Qwen3 1.7B INT4, modèle de nettoyage par défaut du Tier 1.
const kQwen3Int4 = AiModelConfig(
  id: "qwen3-1-7b-int4",
  name: "Qwen3 1.7B INT4 (Tier 1 LLM)",
  type: AiModelType.llm,
  downloadUrl: "",
  filename: "qwen3_1.7b_it_int4.litertlm",
  sizeBytes: 977000000,
  minTier: DeviceTier.tier1,
  params: {
    "maxTokens": 512,
    "temperature": 0.3,
    "topK": 40,
    "randomSeed": 42,
  },
);

/// Qwen 2.5 1.5B Q8, repli du Tier 1 quand la qualité prime sur la vitesse.
const kQwen25Int8 = AiModelConfig(
  id: "qwen25-1-5b-q8",
  name: "Qwen 2.5 1.5B Q8 (Tier 1 fallback, qualité max)",
  type: AiModelType.llm,
  downloadUrl: "",
  filename: "qwen2.5_1.5b_it_q8.litertlm",
  sizeBytes: 1490000000,
  minTier: DeviceTier.tier1,
  params: {
    "maxTokens": 512,
    "temperature": 0.2,
    "topK": 40,
    "randomSeed": 42,
  },
);

// Tier 2 : Qwen 2.5 3B Q4 (bundle .litertlm pas encore disponible — à
// surveiller). En attendant, kQwen25Int8 sert aussi sur Tier 2.

// ── Embeddings (Phase 2 — chargement à la demande) ──────────────────

/// MiniLM multilingue, utilisé par la recherche sémantique de la Phase 2.
const kMiniLMEmbedding = AiModelConfig(
  id: "minilm-l6-v2",
  name: "Multilingual MiniLM-L6-v2 (Embeddings)",
  type: AiModelType.embedding,
  downloadUrl:
      "https://huggingface.co/sentence-transformers/"
      "paraphrase-multilingual-MiniLM-L12-v2/resolve/main/onnx/model.onnx",
  filename: "multilingual-minilm-l6-v2.onnx",
  sizeBytes: 90000000,
  minTier: DeviceTier.tier1,
);

/// Modèles téléchargés au premier lancement, par palier matériel.
const Map<DeviceTier, List<AiModelConfig>> kTierModels = {
  DeviceTier.tier1: [kZipformerFr, kWhisperBaseFr, kQwen3Int4],
  DeviceTier.tier2: [kWhisperSmallFr, kWhisperBaseFr, kQwen25Int8],
  DeviceTier.tier3: [kWhisperSmallFr, kWhisperBaseFr, kQwen25Int8],
};
