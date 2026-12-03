import Foundation

public struct Language: Identifiable, Codable, Hashable, Sendable {
    public let code: String
    public let name: String

    public var id: String { code }

    public init(code: String, name: String) {
        self.code = code
        self.name = name
    }

    /// Lingue iniziali nell'interfaccia. Aggiungere solo lingue
    /// effettivamente supportate dai pacchetti installati.
    public static let initial: [Language] = [
        .init(code: "it", name: "Italiano"),
        .init(code: "de", name: "Deutsch"),
        .init(code: "en", name: "English"),
        .init(code: "fr", name: "Français"),
        .init(code: "es", name: "Español"),
        .init(code: "pt", name: "Português"),
        .init(code: "nl", name: "Nederlands")
    ]
}

public struct LanguagePair: Hashable, Codable, Sendable {
    public let sourceCode: String
    public let targetCode: String

    public init(sourceCode: String, targetCode: String) {
        self.sourceCode = sourceCode
        self.targetCode = targetCode
    }
}

public enum ConversationSpeaker: String, Codable, Sendable {
    case guest
    case staff
}

public enum InputMode: String, Codable, Sendable {
    case text
    case speech
}

public struct ConversationTurn: Identifiable, Codable, Sendable {
    public let id: UUID
    public let speaker: ConversationSpeaker
    public let inputMode: InputMode
    public let originalText: String
    public let translatedText: String
    public let sourceLanguageCode: String
    public let targetLanguageCode: String
    public let createdAt: Date

    public init(
        id: UUID = UUID(),
        speaker: ConversationSpeaker,
        inputMode: InputMode,
        originalText: String,
        translatedText: String,
        sourceLanguageCode: String,
        targetLanguageCode: String,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.speaker = speaker
        self.inputMode = inputMode
        self.originalText = originalText
        self.translatedText = translatedText
        self.sourceLanguageCode = sourceLanguageCode
        self.targetLanguageCode = targetLanguageCode
        self.createdAt = createdAt
    }
}

public enum TranslatorError: Error, LocalizedError, Equatable, Sendable {
    case sameLanguage
    case emptyText
    case missingTranslationModel(source: String, target: String)
    case speechEngineUnavailable
    case speechPermissionDenied
    case modelLoadFailed(String)
    case networkRequired(String)
    case audioEngineFailed(String)
    case interrupted

    public var errorDescription: String? {
        switch self {
        case .sameLanguage:
            return "Seleziona due lingue diverse."
        case .emptyText:
            return "Inserisci del testo da tradurre."
        case let .missingTranslationModel(source, target):
            return "Modello offline non installato per \(source) → \(target)."
        case .speechEngineUnavailable:
            return "Il motore vocale offline non è disponibile."
        case .speechPermissionDenied:
            return "L'accesso al microfono non è stato autorizzato."
        case let .modelLoadFailed(message):
            return "Impossibile caricare il modello: \(message)"
        case let .networkRequired(message):
            return "Serve la rete per questa operazione: \(message)"
        case let .audioEngineFailed(message):
            return "Audio non disponibile: \(message)"
        case .interrupted:
            return "Operazione interrotta."
        }
    }
}
