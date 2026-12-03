import Foundation

public struct Language: Codable, Hashable {
    public let code: String
    public let name: String

    public init(code: String, name: String) {
        self.code = code
        self.name = name
    }

    /// Lingue iniziali nell'interfaccia. Aggiungere solo lingue
    /// effettivamente supportate dai pacchetti installati.
    public static let initial: [Language] = [
        Language(code: "it", name: "Italiano"),
        Language(code: "de", name: "Deutsch"),
        Language(code: "en", name: "English"),
        Language(code: "fr", name: "Français"),
        Language(code: "es", name: "Español"),
        Language(code: "pt", name: "Português"),
        Language(code: "nl", name: "Nederlands")
    ]
}

public struct LanguagePair: Codable, Hashable {
    public let sourceCode: String
    public let targetCode: String

    public init(sourceCode: String, targetCode: String) {
        self.sourceCode = sourceCode
        self.targetCode = targetCode
    }
}

public enum ConversationSpeaker: String, Codable {
    case guest
    case staff
}

public enum InputMode: String, Codable {
    case text
    case speech
}

public struct ConversationTurn: Codable {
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

public enum TranslatorError: Error, Equatable {
    case sameLanguage
    case emptyText
    case missingTranslationModel(source: String, target: String)
    case speechEngineUnavailable
    case speechPermissionDenied
    case modelLoadFailed(String)

    public var message: String {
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
        case let .modelLoadFailed(detail):
            return "Impossibile caricare il modello: \(detail)"
        }
    }
}
