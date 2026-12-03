import Foundation
import TranslatorCoreCatalina

/// Motore ASR reale su Catalina: lancia `whisper-cli` sul WAV registrato e
/// ne legge la trascrizione. Tutto locale, nessun server.
struct WhisperEngine {

    let cliURL: URL
    let modelsDir: URL
    var timeout: TimeInterval = 120

    /// Modello condiviso multilingue (copre de/it/en/fr/es/pt/nl).
    /// `tiny` di default (veloce su Intel); `base` più accurato.
    static func modelFile(variant: String = "tiny") -> String {
        return WhisperSupport.modelFile(variant: variant)
    }

    func modelURL(variant: String = "tiny") -> URL {
        return modelsDir.appendingPathComponent(WhisperEngine.modelFile(variant: variant))
    }

    /// Trascrive un WAV 16 kHz. Blocca il thread chiamante: usare da background.
    func transcribe(wav: URL, languageCode: String) throws -> String {
        let fm = FileManager.default
        guard fm.isExecutableFile(atPath: cliURL.path) else {
            throw TranslatorError.modelLoadFailed("whisper-cli non trovato: esegui Catalina/scripts/setup-whisper.sh")
        }
        let model = modelURL()
        guard fm.fileExists(atPath: model.path) else {
            throw TranslatorError.missingTranslationModel(source: "whisper", target: languageCode)
        }
        let prefix = wav.deletingPathExtension().path
        let proc = Process()
        proc.executableURL = cliURL
        proc.arguments = ["-m", model.path, "-l", languageCode, "-f", wav.path,
                          "-otxt", "-of", prefix, "--no-timestamps"]
        let errPipe = Pipe()
        proc.standardError = errPipe
        proc.standardOutput = FileHandle.nullDevice
        try proc.run()
        let deadline = Date().addingTimeInterval(timeout)
        while proc.isRunning && Date() < deadline {
            Thread.sleep(forTimeInterval: 0.1)
        }
        if proc.isRunning {
            proc.terminate()
            throw TranslatorError.modelLoadFailed("whisper: timeout dopo \(Int(timeout)) s.")
        }
        guard proc.terminationStatus == 0 else {
            let msg = String(data: errPipe.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8) ?? ""
            throw TranslatorError.modelLoadFailed("whisper uscito con errore: \(msg.prefix(200))")
        }
        let txtURL = URL(fileURLWithPath: prefix + ".txt")
        guard let raw = try? String(contentsOf: txtURL, encoding: .utf8) else {
            throw TranslatorError.modelLoadFailed("whisper: trascrizione illeggibile.")
        }
        try? fm.removeItem(at: txtURL)
        return WhisperSupport.parse(raw)
    }
}
