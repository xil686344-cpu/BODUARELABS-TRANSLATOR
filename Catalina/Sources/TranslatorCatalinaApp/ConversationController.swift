import Foundation
import TranslatorCoreCatalina

/// Logica di conversazione senza UI: testabile, riusabile.
final class ConversationController {

    var guestLanguage: Language
    var staffLanguage: Language
    private(set) var turns: [ConversationTurn] = []
    private(set) var status: String = "Pronto. Seleziona le lingue della conversazione."

    /// Chiamato a ogni cambio di turni o stato. Eseguito sul main thread.
    var onUpdate: (() -> Void)?

    private let translator: OfflineTranslationEngine
    private let speaker: LocalSpeechSynthesizer

    init(translator: OfflineTranslationEngine = MissingModelTranslationEngine(),
         speaker: LocalSpeechSynthesizer) {
        self.translator = translator
        self.speaker = speaker
        self.guestLanguage = Language.initial[0]
        self.staffLanguage = Language.initial[1]
    }

    func translateGuestText(_ text: String) {
        translate(text, speaker: .guest, source: guestLanguage, target: staffLanguage)
    }

    func translateStaffText(_ text: String) {
        translate(text, speaker: .staff, source: staffLanguage, target: guestLanguage)
    }

    func reverseLanguages() {
        let old = guestLanguage
        guestLanguage = staffLanguage
        staffLanguage = old
        setStatus("Direzione di traduzione invertita.")
    }

    /// Placeholder onesto: su Catalina non esiste ASR offline per sviluppatori.
    func startGuestListening() {
        setStatus("Riconoscimento vocale non disponibile su Catalina: usa il testo, la voce in uscita funziona.")
    }

    func speakLatestTranslation() {
        guard let last = turns.last else {
            setStatus("Niente da riprodurre: traduci prima un testo.")
            return
        }
        speaker.speak(last.translatedText, languageCode: last.targetLanguageCode)
        setStatus("Riproduzione nella lingua \(last.targetLanguageCode).")
    }

    func clearConversation() {
        speaker.stop()
        turns.removeAll()
        setStatus("Conversazione cancellata.")
    }

    private func translate(_ text: String, speaker: ConversationSpeaker, source: Language, target: Language) {
        translator.translate(text, from: source, to: target) { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success(let out):
                    let turn = ConversationTurn(
                        speaker: speaker,
                        inputMode: .text,
                        originalText: text,
                        translatedText: out,
                        sourceLanguageCode: source.code,
                        targetLanguageCode: target.code
                    )
                    self?.turns.append(turn)
                    self?.setStatus("Traduzione completata offline.")
                case .failure(let err):
                    self?.setStatus(err.message)
                }
            }
        }
    }

    private func setStatus(_ text: String) {
        status = text
        onUpdate?()
    }
}
