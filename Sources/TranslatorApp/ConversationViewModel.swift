import Foundation
import TranslatorCore

@MainActor
final class ConversationViewModel: ObservableObject {
    @Published var languages = Language.initial
    @Published var guestLanguage = Language.initial.first!
    @Published var staffLanguage = Language.initial[1]
    @Published var inputText = ""
    @Published var liveTranscript = ""
    @Published var turns: [ConversationTurn] = []
    @Published var status = "Pronto. Seleziona le lingue della conversazione."
    @Published var isListening = false

    private let translator: any OfflineTranslationEngine

    init(
        translator: any OfflineTranslationEngine = MissingModelTranslationEngine()
    ) {
        self.translator = translator
    }

    func translateGuestText() async {
        await translate(
            inputText,
            speaker: .guest,
            source: guestLanguage,
            target: staffLanguage,
            inputMode: .text
        )
    }

    func translateStaffText() async {
        await translate(
            inputText,
            speaker: .staff,
            source: staffLanguage,
            target: guestLanguage,
            inputMode: .text
        )
    }

    func reverseLanguages() {
        let oldGuest = guestLanguage
        guestLanguage = staffLanguage
        staffLanguage = oldGuest
        status = "Direzione di traduzione invertita."
    }

    /// Placeholder esplicito: da collegare a LocalSpeechRecognizer,
    /// con richiesta del permesso microfono e gestione degli errori.
    func startGuestListening() {
        status = "Riconoscimento vocale offline non ancora collegato."
    }

    /// Placeholder esplicito: da collegare al provider TTS locale.
    func speakLatestTranslation() {
        status = "Sintesi vocale offline non ancora collegata."
    }

    func clearConversation() {
        turns.removeAll()
        inputText = ""
        liveTranscript = ""
        status = "Conversazione cancellata."
    }

    private func translate(
        _ text: String,
        speaker: ConversationSpeaker,
        source: Language,
        target: Language,
        inputMode: InputMode
    ) async {
        do {
            let translated = try await translator.translate(
                text,
                from: source,
                to: target
            )

            let turn = ConversationTurn(
                speaker: speaker,
                inputMode: inputMode,
                originalText: text,
                translatedText: translated,
                sourceLanguageCode: source.code,
                targetLanguageCode: target.code
            )

            turns.append(turn)
            inputText = ""
            status = "Traduzione completata offline."
        } catch {
            status = error.localizedDescription
        }
    }
}
