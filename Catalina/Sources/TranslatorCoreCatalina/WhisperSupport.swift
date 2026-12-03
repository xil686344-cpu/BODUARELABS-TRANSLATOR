import Foundation

/// Supporto whisper testabile (Core, niente Process/AVFoundation):
/// nomi modello e pulizia della trascrizione.
public struct WhisperSupport {

    /// Modello condiviso multilingue (copre de/it/en/fr/es/pt/nl).
    /// `tiny` di default (veloce su Intel); `base` più accurato.
    public static func modelFile(variant: String = "tiny") -> String {
        return "ggml-\(variant).bin"
    }

    /// Pulisce l'output di whisper-cli: taglia spazi, scarta righe vuote
    /// e annotazioni tipo [BLANK_AUDIO] / [musica].
    public static func parse(_ raw: String) -> String {
        let lines = raw.components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .filter { line in
                guard line.hasPrefix("[") && line.hasSuffix("]") else { return true }
                return false
            }
        return lines.joined(separator: " ")
    }
}
