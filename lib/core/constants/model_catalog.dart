import "../../features/ai/domain/entities/index.dart";
import "../../features/ai/domain/enums/index.dart";

// Décisions validées POC 0.1 → 0.3 (19–20 novembre 2026, SM-G973U Tier 1).
// Runtimes : flutter_edge_ai_litertlm (LLM GPU), sherpa_onnx (ASR),
// onnxruntime (embeddings, Phase 2).
//
// Les URLs et empreintes du Zipformer et de Qwen3 1.7B proviennent du POC 0.3
// (`proof_of_concept/poc_asr_llm`) et ont été vérifiées sur device.
//
// TODO(Just2sire): [Phase 1] Renseigner les empreintes des modèles encore
// non vérifiés (Whisper, Qwen 2.5, MiniLM) : ils restent hors de `kTierModels`
// tant que `isVerified` est faux.

const _huggingFace = "https://huggingface.co";
const _zipformerRepo =
    "$_huggingFace/csukuangfj/"
    "sherpa-onnx-streaming-zipformer-fr-kroko-2025-08-06/resolve/main";
const _gemma4Repo =
    "$_huggingFace/litert-community/gemma-4-E2B-it-litert-lm/resolve/main";

// ── ASR ─────────────────────────────────────────────────────────────

/// Zipformer français en streaming : quatre fichiers, 68 Mo, validé POC 0.1.
const kZipformerFr = AiModelConfig(
  id: "zipformer-fr",
  name: "Zipformer FR (streaming)",
  type: AiModelType.asr,
  minTier: DeviceTier.tier1,
  language: "fr",
  params: {"numThreads": 2},
  files: [
    AiModelFile(
      name: "encoder.onnx",
      url: "$_zipformerRepo/encoder.onnx",
      sizeBytes: 70092599,
      sha256:
          "e02facae1daf6f1f13da67ea3ace7c722516d0868d1768d78c0580bc22cc0c5b",
    ),
    AiModelFile(
      name: "decoder.onnx",
      url: "$_zipformerRepo/decoder.onnx",
      sizeBytes: 617488,
      sha256:
          "6aed547570e3ab5afc05429a017cedd3a056c16df3baa5703f02461cefa25bac",
    ),
    AiModelFile(
      name: "joiner.onnx",
      url: "$_zipformerRepo/joiner.onnx",
      sizeBytes: 336817,
      sha256:
          "a51eec759bcdcaae2614686fa2a8b57417b2d420dd55a5a5558b388d35a9b2b6",
    ),
    AiModelFile(
      name: "tokens.txt",
      url: "$_zipformerRepo/tokens.txt",
      sizeBytes: 5415,
      sha256:
          "fedfb9c844bfb2bf14171f8184863e3d617b815a8667bdd9fc9a3149fde73298",
    ),
  ],
);

/// Whisper base, repli multilingue — archive non vérifiée, extraction à
/// définir.
const kWhisperBaseFr = AiModelConfig(
  id: "whisper-base-fr",
  name: "Whisper Base (FR, fallback multilingue)",
  type: AiModelType.asr,
  minTier: DeviceTier.tier1,
  language: "fr",
  files: [
    AiModelFile(
      name: "sherpa-onnx-whisper-base.tar.bz2",
      url:
          "$_huggingFace/k2-fsa/sherpa-onnx/releases/download/asr-models/"
          "sherpa-onnx-whisper-base.tar.bz2",
      sizeBytes: 148000000,
    ),
  ],
);

/// Whisper small, modèle ASR prévu pour les appareils Tier 2 — non vérifié.
const kWhisperSmallFr = AiModelConfig(
  id: "whisper-small-fr",
  name: "Whisper Small (Tier 2 ASR)",
  type: AiModelType.asr,
  minTier: DeviceTier.tier2,
  language: "fr",
  files: [
    AiModelFile(
      name: "sherpa-onnx-whisper-small.tar.bz2",
      url:
          "$_huggingFace/k2-fsa/sherpa-onnx/releases/download/asr-models/"
          "sherpa-onnx-whisper-small.tar.bz2",
      sizeBytes: 244000000,
    ),
  ],
);

// ── LLM — format .litertlm (flutter_edge_ai_litertlm, GPU OpenCL) ───

/// Qwen3 1.7B INT4 dynamique : bundle unique, 977 Mo, validé POC 0.2.
const kQwen3Int4 = AiModelConfig(
  id: "qwen3-1-7b-int4",
  name: "Qwen3 1.7B INT4 (Tier 1 LLM)",
  type: AiModelType.llm,
  minTier: DeviceTier.tier1,
  params: {"maxTokens": 1024, "temperature": 0.2, "topK": 40, "randomSeed": 42},
  files: [
    AiModelFile(
      name: "Qwen3-1.7B_dynamic_wi4b32_afp32.litertlm",
      url:
          "$_huggingFace/litert-community/Qwen3-1.7B/resolve/main/"
          "Qwen3-1.7B_dynamic_wi4b32_afp32.litertlm",
      sizeBytes: 977184032,
      sha256:
          "2a72330b504a6596d53a2c00923c57173b10f1b83e6a541213ffec08d1fc5de8",
    ),
  ],
);

/// Qwen 2.5 1.5B Q8, repli qualité — bundle pas encore publié.
const kQwen25Int8 = AiModelConfig(
  id: "qwen25-1-5b-q8",
  name: "Qwen 2.5 1.5B Q8 (fallback, qualité max)",
  type: AiModelType.llm,
  minTier: DeviceTier.tier1,
  params: {"maxTokens": 1024, "temperature": 0.2, "topK": 40, "randomSeed": 42},
  files: [
    AiModelFile(
      name: "qwen2.5_1.5b_it_q8.litertlm",
      url: "",
      sizeBytes: 1490000000,
    ),
  ],
);

// Tier 2 : Qwen 2.5 3B Q4 (bundle .litertlm pas encore disponible — à
// surveiller). En attendant, kQwen3Int4 sert aussi sur Tier 2 et 3.

// ── Modèle multimodal (mode « single » : ASR + nettoyage) ───────────

/// Gemma 4 E2B INT4, bundle multimodal (texte + audio) pour le mode `single`.
///
/// Hébergé sur `litert-community` (Apache-2.0, non protégé), comme Qwen3.
/// Empreinte et taille vérifiées sur le pointeur LFS de HuggingFace. Hors de
/// `kTierModels` (qui reste la config `dual`) : le mode `single` l'injecte via
/// `modelsForStrategy`.
const kGemma4E2B = AiModelConfig(
  id: "gemma-4-e2b-it",
  name: "Gemma 4 E2B (multimodal, ASR + nettoyage)",
  type: AiModelType.llm,
  minTier: DeviceTier.tier2,
  supportsAudioAsr: true,
  params: {
    "maxTokens": 2048,
    "temperature": 0.2,
    "topK": 40,
    "randomSeed": 42,
    "supportAudio": true,
  },
  files: [
    AiModelFile(
      name: "gemma-4-E2B-it.litertlm",
      url: "$_gemma4Repo/gemma-4-E2B-it.litertlm",
      sizeBytes: 2588147712,
      sha256:
          "181938105e0eefd105961417e8da75903eacda102c4fce9ce90f50b97139a63c",
    ),
  ],
);

// ── Embeddings (Phase 2 — chargement à la demande) ──────────────────

/// MiniLM multilingue, utilisé par la recherche sémantique de la Phase 2.
const kMiniLMEmbedding = AiModelConfig(
  id: "minilm-l6-v2",
  name: "Multilingual MiniLM-L6-v2 (Embeddings)",
  type: AiModelType.embedding,
  minTier: DeviceTier.tier1,
  files: [
    AiModelFile(
      name: "multilingual-minilm-l6-v2.onnx",
      url:
          "$_huggingFace/sentence-transformers/"
          "paraphrase-multilingual-MiniLM-L12-v2/resolve/main/onnx/model.onnx",
      sizeBytes: 90000000,
    ),
  ],
);

/// Modèles téléchargés au premier lancement, par palier matériel.
///
/// Seuls les modèles dont tous les fichiers sont vérifiés y figurent : les
/// autres restent dans le catalogue mais ne sont pas téléchargés. Tier 2 et 3
/// retombent sur la configuration Tier 1 tant qu'aucun modèle plus large n'est
/// validé.
const Map<DeviceTier, List<AiModelConfig>> kTierModels = {
  DeviceTier.tier1: [kZipformerFr, kQwen3Int4],
  DeviceTier.tier2: [kZipformerFr, kQwen3Int4],
  DeviceTier.tier3: [kZipformerFr, kQwen3Int4],
};

/// Modèles à installer pour une stratégie donnée sur un palier.
///
/// `dual` installe les deux modèles dédiés du palier (ASR + LLM). `single`
/// installe le seul modèle polyvalent (Gemma 4) quand le palier le permet ;
/// sinon il retombe sur la configuration `dual`.
List<AiModelConfig> modelsForStrategy(DeviceTier tier, ModelStrategy strategy) {
  final dual = kTierModels[tier] ?? const <AiModelConfig>[];
  if (strategy == ModelStrategy.single &&
      tier.index >= kGemma4E2B.minTier.index) {
    return const [kGemma4E2B];
  }
  return dual;
}
