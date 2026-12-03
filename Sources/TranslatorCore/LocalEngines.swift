import Foundation

/// Confine per il motore di traduzione. L'implementazione reale dovrà
/// usare modelli locali e non inviare testo a servizi remoti.
public protocol OfflineTranslationEngine {
    var installedLanguagePairs: Set<LanguagePair> { get }

    func translate(
        _ text: String,
        from source: Language,
        to target: Language
    ) async throws -> String
}

/// Eventi prodotti dal riconoscimento vocale durante un turno.
public enum RecognitionEvent: Sendable {
    case partial(String)
    case final(String)
}

/// Interfaccia per ASR locale. Il provider concreto dovrà catturare audio
/// dal microfono e riconoscerlo usando un modello installato sul dispositivo.
public protocol LocalSpeechRecognizer {
    func start(languageCode: String) async throws
        -> AsyncThrowingStream<RecognitionEvent, Error>

    func stop() async
}

/// Interfaccia per TTS locale.
public protocol LocalSpeechSynthesizer {
    func speak(_ text: String, languageCode: String) async throws
    func stop()
}

/// Implementazione intenzionalmente non funzionante: evita di mostrare
/// traduzioni inventate prima che venga collegato un modello reale.
public struct MissingModelTranslationEngine: OfflineTranslationEngine {
    public init() {}

    public var installedLanguagePairs: Set<LanguagePair> { [] }

    public func translate(
        _ text: String,
        from source: Language,
        to target: Language
    ) async throws -> String {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw TranslatorError.emptyText
        }
        guard source.code != target.code else {
            throw TranslatorError.sameLanguage
        }
        throw TranslatorError.missingTranslationModel(
            source: source.code,
            target: target.code
        )
    }
}
