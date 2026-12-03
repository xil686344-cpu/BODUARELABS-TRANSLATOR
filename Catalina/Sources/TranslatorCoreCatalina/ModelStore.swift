import Foundation
import TranslatorCoreCatalina

/// Stato dei pacchetti whisper sul disco: binario CLI + modello.
public struct WhisperPackStatus: Equatable {
    public enum State: Equatable {
        case ready       // binario + modello presenti
        case missingCLI  // whisper-cli non trovato
        case missingModel
    }

    public let state: State
    public let detail: String
}

/// Registro puro (niente I/O reale qui dentro oltre FileManager): testabile.
public struct CatalinaModelStore {

    public let cliURL: URL
    public let modelsDir: URL

    public init(cliURL: URL, modelsDir: URL) {
        self.cliURL = cliURL
        self.modelsDir = modelsDir
    }

    /// Percorsi standard: binario impacchettato nella .app + fallback
    /// /usr/local/bin; modelli in Application Support.
    public static func standard() -> CatalinaModelStore {
        let fm = FileManager.default
        let bundleDir = Bundle.main.executableURL?.deletingLastPathComponent()
        let bundled = bundleDir?.appendingPathComponent("whisper-cli")
        let cli = ([bundled, URL(fileURLWithPath: "/usr/local/bin/whisper-cli")].compactMap { $0 })
            .first(where: { fm.isExecutableFile(atPath: $0.path) })
            ?? URL(fileURLWithPath: "/usr/local/bin/whisper-cli")
        let support = fm.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let models = support
            .appendingPathComponent("TranslatorCatalina", isDirectory: true)
            .appendingPathComponent("models", isDirectory: true)
        return CatalinaModelStore(cliURL: cli, modelsDir: models)
    }

    public func status(languageCode: String) -> WhisperPackStatus {
        let fm = FileManager.default
        guard fm.isExecutableFile(atPath: cliURL.path) else {
            return WhisperPackStatus(state: .missingCLI,
                                     detail: "whisper-cli non trovato: esegui Catalina/scripts/setup-whisper.sh")
        }
        let model = modelsDir.appendingPathComponent(WhisperSupport.modelFile()).path
        var isDir: ObjCBool = false
        guard fm.fileExists(atPath: model, isDirectory: &isDir), !isDir.boolValue else {
            return WhisperPackStatus(state: .missingModel,
                                     detail: "Modello mancante: esegui Catalina/scripts/download-model.sh")
        }
        return WhisperPackStatus(state: .ready,
                                 detail: "whisper + modello \(WhisperSupport.modelFile()) pronti, offline.")
    }

    public static func hint() -> String {
        return "1) bash Catalina/scripts/setup-whisper.sh  2) bash Catalina/scripts/download-model.sh tiny — poi ripremi Verifica."
    }
}
