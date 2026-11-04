//
//  QuestionModel.swift
//  SmallVictories
//

import Foundation
import FoundationModels
import HuggingFace
import MLXFoundationModels
import MLXLLM
import MLXLMCommon
import Tokenizers

/// Qwen3.5-4B con MLX: el modelo que genera los ejercicios. La primera vez se descarga de Hugging Face
/// (unos 2.9 GB) y queda guardado en el teléfono; mientras no está, ExerciseGenerator usa el modelo de Apple.
/// Las dudas del alumno (answerDoubt) siguen con el modelo de Apple.
enum QuestionModel {
    static let id = "mlx-community/Qwen3.5-4B-MLX-4bit"

    /// `.reasoning` hace que el adaptador respete `reasoningLevel`; sin ella Qwen razona aunque se le pida que no.
    /// Es lo mismo que arma `#huggingFaceLanguageModel` de MLXHuggingFace, escrito a mano para no depender de macros.
    static let model = MLXLanguageModel(
        configuration: ModelConfiguration(id: id),
        capabilities: [.guidedGeneration, .reasoning],
        weightsLocation: { id in
            let cache = HubCache.default
            guard let repo = Repo.ID(rawValue: id) else { return cache.cacheDirectory }
            if let commit = cache.resolveRevision(repo: repo, kind: .model, ref: "main"),
               let snapshot = try? cache.snapshotPath(repo: repo, kind: .model, commitHash: commit) {
                return snapshot
            }
            return cache.repoDirectory(repo: repo, kind: .model)
        },
        load: { configuration, progressHandler in
            try await loadModelContainer(from: HubDownloader(), using: TokenizerLoader(),
                                         configuration: configuration, progressHandler: progressHandler)
        })

    /// Con menos de 8 GB de RAM (anteriores al iPhone 15 Pro) el modelo no cabe: ni se descarga.
    /// En el simulador MLX no tiene GPU, así que ahí se queda el modelo de Apple.
    static let isDeviceSupported: Bool = {
        #if targetEnvironment(simulator)
        false
        #else
        ProcessInfo.processInfo.physicalMemory >= 7_500_000_000
        #endif
    }()

    /// En qué va el modelo; QuestionModelBanner lo muestra.
    enum Phase: Equatable {
        /// Todavía no se llama a prepare().
        case waiting
        /// El teléfono no lo soporta: los ejercicios siempre usan el modelo de Apple.
        case unsupported
        /// Descargando (la primera vez) o cargando en memoria.
        case preparing
        case ready
        case failed
    }

    @Observable
    final class Status {
        var phase: Phase = .waiting
    }

    static let status = Status()

    /// Descarga el modelo si falta y lo deja cargado en memoria. Se llama al abrir la app
    /// y otra vez si el alumno toca «Reintentar» tras un fallo.
    static func prepare() async {
        guard isDeviceSupported else {
            status.phase = .unsupported
            return
        }
        guard status.phase != .preparing else { return }
        status.phase = .preparing
        do {
            try await model.preload()
            status.phase = .ready
        } catch {
            status.phase = .failed
        }
    }

    /// true si el modelo ya está en el teléfono: entonces los ejercicios los genera Qwen.
    static var isReady: Bool {
        get async { isDeviceSupported ? await model.isAvailable : false }
    }
}

/// Descarga el modelo de Hugging Face (lo que hace `#hubDownloader()`).
private struct HubDownloader: MLXLMCommon.Downloader {
    private let hub = HubClient()

    func download(id: String, revision: String?, matching patterns: [String], useLatest: Bool,
                  progressHandler: @Sendable @escaping (Progress) -> Void) async throws -> URL {
        guard let repo = Repo.ID(rawValue: id) else { throw QuestionModelError.invalidRepository(id) }
        return try await hub.downloadSnapshot(of: repo, revision: revision ?? "main", matching: patterns,
                                              progressHandler: { @MainActor progress in progressHandler(progress) })
    }
}

/// Carga el tokenizador con swift-transformers (lo que hace `#huggingFaceTokenizerLoader()`).
private struct TokenizerLoader: MLXLMCommon.TokenizerLoader {
    func load(from directory: URL) async throws -> any MLXLMCommon.Tokenizer {
        TokenizerBridge(try await AutoTokenizer.from(modelFolder: directory))
    }
}

/// Adapta el tokenizador de swift-transformers al protocolo de MLX (lo que hace `#adaptHuggingFaceTokenizer`).
private struct TokenizerBridge: MLXLMCommon.Tokenizer {
    let upstream: any Tokenizers.Tokenizer

    init(_ upstream: any Tokenizers.Tokenizer) { self.upstream = upstream }

    func encode(text: String, addSpecialTokens: Bool) -> [Int] {
        upstream.encode(text: text, addSpecialTokens: addSpecialTokens)
    }

    func decode(tokenIds: [Int], skipSpecialTokens: Bool) -> String {
        upstream.decode(tokens: tokenIds, skipSpecialTokens: skipSpecialTokens)
    }

    func convertTokenToId(_ token: String) -> Int? { upstream.convertTokenToId(token) }
    func convertIdToToken(_ id: Int) -> String? { upstream.convertIdToToken(id) }

    var bosToken: String? { upstream.bosToken }
    var eosToken: String? { upstream.eosToken }
    var unknownToken: String? { upstream.unknownToken }

    func applyChatTemplate(messages: [[String: any Sendable]], tools: [[String: any Sendable]]?,
                           additionalContext: [String: any Sendable]?) throws -> [Int] {
        do {
            return try upstream.applyChatTemplate(messages: messages, tools: tools,
                                                  additionalContext: additionalContext)
        } catch Tokenizers.TokenizerError.missingChatTemplate {
            throw MLXLMCommon.TokenizerError.missingChatTemplate
        }
    }
}

enum QuestionModelError: Error {
    case invalidRepository(String)
}
