import Foundation

/// Stato di un pacchetto linguistico installabile/verificabile.
public struct PackStatus: Equatable {
    public enum State: Equatable {
        case readyOnDevice   // installato, funziona offline
        case readyOnline     // funziona ma richiede rete
        case missing         // da installare
        case unsupportedOS   // il sistema non lo supporta
    }

    public let kind: PackKind
    public let languageCode: String       // per MT: "de>it"
    public let state: State
    public let detail: String

    public init(kind: PackKind, languageCode: String, state: State, detail: String) {
        self.kind = kind
        self.languageCode = languageCode
        self.state = state
        self.detail = detail
    }
}

public enum PackKind: String, Codable {
    case asr
    case translation
    case tts
}

/// Registro dei pacchetti modello. I controlli sono iniettabili così i test
/// girano senza hardware; `ModelStore.system()` (in TranslatorEngines) usa le API reali.
public struct ModelStore {
    public var checkASR: (String) -> PackStatus
    public var checkTranslation: (String, String) -> PackStatus
    public var checkTTS: (String) -> PackStatus
    public var installHint: (PackKind, String) -> String
    public var canRemove: (PackKind, String) -> Bool
    public var remove: (PackKind, String) -> Bool

    public init(
        checkASR: @escaping (String) -> PackStatus,
        checkTranslation: @escaping (String, String) -> PackStatus,
        checkTTS: @escaping (String) -> PackStatus,
        installHint: @escaping (PackKind, String) -> String,
        canRemove: @escaping (PackKind, String) -> Bool,
        remove: @escaping (PackKind, String) -> Bool
    ) {
        self.checkASR = checkASR
        self.checkTranslation = checkTranslation
        self.checkTTS = checkTTS
        self.installHint = installHint
        self.canRemove = canRemove
        self.remove = remove
    }

    /// Tutte le coppie ordinate delle lingue iniziali (es. "it>it" escluso).
    public static func allPairs(_ languages: [Language]) -> [(Language, Language)] {
        var out: [(Language, Language)] = []
        for s in languages {
            for t in languages where s.code != t.code {
                out.append((s, t))
            }
        }
        return out
    }
}
