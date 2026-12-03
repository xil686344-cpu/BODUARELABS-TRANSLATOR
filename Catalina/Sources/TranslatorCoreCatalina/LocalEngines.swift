import Foundation

/// Confine per il motore di traduzione. L'implementazione reale dovrà
/// usare modelli locali e non inviare testo a servizi remoti.
/// API a completion handler: Swift 5.3 (Catalina) non ha async/await.
public protocol OfflineTranslationEngine {
    var installedLanguagePairs: Set<LanguagePair> { get }

    func translate(
        _ text: String,
        from source: Language,
        to target: Language,
        completion: @escaping (Result<String, TranslatorError>) -> Void
    )
}

/// Interfaccia per ASR locale. Su Catalina la dettatura offline per sviluppatori
/// non esiste: implementazione reale via whisper.cpp (CLI) in WhisperSpeechRecognizer.
/// `onEvent` riceve (testo, isFinal); i parziali non sono supportati da whisper
/// in modalità file, quindi arriva un solo evento finale per turno.
public protocol LocalSpeechRecognizer: AnyObject {
    func start(languageCode: String)
    func stop()
    var onEvent: ((String, Bool) -> Void)? { get set }
    var onError: ((TranslatorError) -> Void)? { get set }
}

/// Interfaccia per TTS locale. Su Catalina è reale via NSSpeechSynthesizer
/// (voci di sistema, offline).
public protocol LocalSpeechSynthesizer {
    func speak(_ text: String, languageCode: String)
    func stop()
}

/// Implementazione intenzionalmente non funzionante: evita di mostrare
/// traduzioni inventate prima che venga collegato un modello reale.
public struct MissingModelTranslationEngine: OfflineTranslationEngine {
    public init() {}

    public var installedLanguagePairs: Set<LanguagePair> { return [] }

    public func translate(
        _ text: String,
        from source: Language,
        to target: Language,
        completion: @escaping (Result<String, TranslatorError>) -> Void
    ) {
        if text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            completion(.failure(.emptyText))
            return
        }
        if source.code == target.code {
            completion(.failure(.sameLanguage))
            return
        }
        completion(.failure(.missingTranslationModel(source: source.code, target: target.code)))
    }
}
