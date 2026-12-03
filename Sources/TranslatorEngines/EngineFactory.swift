import Foundation
import Network
import Speech
import TranslatorCore

/// Fabbrica dei motori reali + controlli di disponibilità per il ModelStore.
/// La traduzione Apple richiede macOS 15: sotto, la coppia risulta "mancante"
/// con dettaglio onesto invece di fingere.
public enum EngineFactory {

    public static func makeSpeechRecognizer() -> any LocalSpeechRecognizer {
        return AppleSpeechRecognizer()
    }

    public static func makeSpeechSynthesizer() -> any LocalSpeechSynthesizer {
        return SystemSpeechSynthesizer()
    }

    public static func makeTranslationEngine() -> any OfflineTranslationEngine {
        if #available(macOS 15, *) {
            return AppleTranslationEngine()
        }
        return MissingModelTranslationEngine()
    }

    public static func makeModelStore() -> ModelStore {
        return ModelStore(
            checkASR: { code in
                guard let rec = SFSpeechRecognizer(locale: Locale(identifier: code)) else {
                    return PackStatus(kind: .asr, languageCode: code, state: .missing,
                                       detail: "Lingua non supportata dal riconoscitore.")
                }
                guard rec.isAvailable else {
                    return PackStatus(kind: .asr, languageCode: code, state: .missing,
                                       detail: "Riconoscitore non disponibile al momento.")
                }
                if rec.supportsOnDeviceRecognition {
                    return PackStatus(kind: .asr, languageCode: code, state: .readyOnDevice,
                                       detail: "Riconoscimento on-device, funziona offline.")
                }
                return PackStatus(kind: .asr, languageCode: code, state: .readyOnline,
                                   detail: "Solo online: serve la rete per questa lingua.")
            },
            checkTranslation: { source, target in
                if #available(macOS 15, *) {
                    let installed = AppleTranslationEngine.installedLanguageCodes()
                    if installed.contains(source) && installed.contains(target) {
                        return PackStatus(kind: .translation, languageCode: "\(source)>\(target)",
                                          state: .readyOnDevice, detail: "Pacchetto sistema installato.")
                    }
                    return PackStatus(kind: .translation, languageCode: "\(source)>\(target)",
                                      state: .missing,
                                      detail: "Scarica la lingua in Impostazioni → Generali → Lingua e Zona.")
                }
                return PackStatus(kind: .translation, languageCode: "\(source)>\(target)",
                                  state: .unsupportedOS,
                                  detail: "Serve macOS 15+ per la traduzione offline di sistema.")
            },
            checkTTS: { code in
                if let name = SystemSpeechSynthesizer.voiceName(for: code) {
                    return PackStatus(kind: .tts, languageCode: code, state: .readyOnDevice,
                                       detail: "Voce di sistema: \(name).")
                }
                return PackStatus(kind: .tts, languageCode: code, state: .missing,
                                   detail: "Nessuna voce: Impostazioni → Accessibilità → Contenuto letto ad alta voce.")
            },
            installHint: { kind, code in
                switch kind {
                case .asr:
                    return "Apri Impostazioni di Sistema e scarica la dettatura on-device per “\(code)” (Siri e Dettatura). Poi ripremi Verifica."
                case .translation:
                    return "Apri Impostazioni → Generali → Lingua e Zona → Aggiungi la lingua “\(code)” e scarica la traduzione offline. Poi ripremi Verifica."
                case .tts:
                    return "Apri Impostazioni → Accessibilità → Contenuto letto ad alta voce → Voce di sistema → Personalizza e scarica una voce “\(code)”. Poi ripremi Verifica."
                }
            },
            canRemove: { _, _ in false },
            remove: { _, _ in false }
        )
    }
}

/// Tiene d'occhio la rete: in modalità offline l'app usa solo motori on-device
/// e lo dichiara nella barra di stato.
public final class OfflineGuard {
    private let monitor: NWPathMonitor
    private let queue = DispatchQueue(label: "com.boduarelabs.translator.netmon")

    public private(set) var isOffline = false
    public var onChange: ((Bool) -> Void)?

    public init() {
        monitor = NWPathMonitor()
        monitor.pathUpdateHandler = { [weak self] path in
            let off = path.status != .satisfied
            DispatchQueue.main.async {
                self?.isOffline = off
                self?.onChange?(off)
            }
        }
        monitor.start(queue: queue)
    }

    deinit {
        monitor.cancel()
    }
}
