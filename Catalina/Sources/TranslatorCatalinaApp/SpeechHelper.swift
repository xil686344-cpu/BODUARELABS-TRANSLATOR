import AppKit
import TranslatorCoreCatalina

/// TTS reale e offline su Catalina: voci di sistema via NSSpeechSynthesizer.
/// Sceglie la prima voce il cui locale inizia con il codice lingua (it, de…).
final class SystemVoiceSynthesizer: LocalSpeechSynthesizer {

    private var synth: NSSpeechSynthesizer?

    func speak(_ text: String, languageCode: String) {
        stop()
        let voice = SystemVoiceSynthesizer.voiceName(prefix: languageCode)
        synth = NSSpeechSynthesizer(voice: voice)
        synth?.startSpeaking(text)
    }

    func stop() {
        synth?.stopSpeaking()
        synth = nil
    }

    static func voiceName(prefix: String) -> NSSpeechSynthesizer.VoiceName? {
        for voice in NSSpeechSynthesizer.availableVoices {
            guard let attrs = NSSpeechSynthesizer.attributes(forVoice: voice),
                  let locale = attrs[NSSpeechSynthesizer.VoiceAttributeKey.localeIdentifier] as? String,
                  locale.lowercased().hasPrefix(prefix.lowercased()) else { continue }
            return voice
        }
        return nil
    }
}
