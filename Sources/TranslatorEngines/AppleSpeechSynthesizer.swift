import Foundation
import AVFoundation
import TranslatorCore

/// Sintesi vocale reale e offline via AVSpeechSynthesizer.
/// Usa le voci di sistema (scaricate in Impostazioni di Sistema → Accessibilità →
/// Contenuto letto ad alta voce); senza voce dedicata usa quella di default.
public final class SystemSpeechSynthesizer: NSObject, LocalSpeechSynthesizer, AVSpeechSynthesizerDelegate {

    public var onSpeechDone: (() -> Void)?

    private let synth = AVSpeechSynthesizer()

    public override init() {
        super.init()
        synth.delegate = self
    }

    public func speak(_ text: String, languageCode: String) async throws {
        stop()
        let clean = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else { throw TranslatorError.emptyText }
        let utterance = AVSpeechUtterance(string: clean)
        if let voice = Self.voice(for: languageCode) {
            utterance.voice = voice
        }
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate
        synth.speak(utterance)
    }

    public func stop() {
        if synth.isSpeaking {
            synth.stopSpeaking(at: .immediate)
        }
    }

    public func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        DispatchQueue.main.async { [weak self] in self?.onSpeechDone?() }
    }

    public func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        DispatchQueue.main.async { [weak self] in self?.onSpeechDone?() }
    }

    /// Prima voce di sistema il cui locale inizia con il codice lingua.
    public static func voice(for languageCode: String) -> AVSpeechSynthesisVoice? {
        let locales = AVSpeechSynthesisVoice.speechVoices().map { $0.language }
        guard let match = pickLocale(prefix: languageCode.lowercased(), locales: locales) else { return nil }
        return AVSpeechSynthesisVoice.speechVoices().first(where: { $0.language == match })
    }

    /// Scelta del locale: funzione pura, coperta da test.
    static func pickLocale(prefix: String, locales: [String]) -> String? {
        return locales.first(where: { $0.lowercased().hasPrefix(prefix) })
    }

    /// Nome leggibile della voce usata per una lingua (per la UI).
    public static func voiceName(for languageCode: String) -> String? {
        return voice(for: languageCode)?.name
    }
}
