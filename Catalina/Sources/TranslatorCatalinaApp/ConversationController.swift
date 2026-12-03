import Foundation
import TranslatorCoreCatalina

/// Logica di conversazione senza UI: testabile, riusabile.
/// Su Catalina l'ascolto è reale via whisper.cpp (vedi WhisperSpeechRecognizer);
/// la trascrizione finisce nel campo modificabile tramite `onTranscript`.
final class ConversationController {

    var guestLanguage: Language
    var staffLanguage: Language
    private(set) var turns: [ConversationTurn] = []
    private(set) var status: String = "Pronto. Seleziona le lingue della conversazione."
    private(set) var isRecording = false

    /// Chiamato a ogni cambio di turni o stato. Eseguito sul main thread.
    var onUpdate: (() -> Void)?
    /// Trascrizione pronta da mostrare nel campo modificabile.
    var onTranscript: ((String) -> Void)?
    /// Livello microfono 0...1 per il meter. Eseguito sul main thread.
    var onLevel: ((Float) -> Void)?

    private let translator: OfflineTranslationEngine
    private let speaker: LocalSpeechSynthesizer
    private let recognizer: LocalSpeechRecognizer
    private let modelStore: CatalinaModelStore

    init(translator: OfflineTranslationEngine = MissingModelTranslationEngine(),
         speaker: LocalSpeechSynthesizer,
         recognizer: LocalSpeechRecognizer? = nil,
         modelStore: CatalinaModelStore = CatalinaModelStore.standard()) {
        self.translator = translator
        self.speaker = speaker
        self.modelStore = modelStore
        if let recognizer = recognizer {
            self.recognizer = recognizer
        } else {
            let whisper = WhisperSpeechRecognizer(store: modelStore)
            whisper.onLevel = { [weak self] lvl in self?.onLevel?(lvl) }
            self.recognizer = whisper
        }
        self.guestLanguage = Language.initial[0]
        self.staffLanguage = Language.initial[1]
        self.recognizer.onEvent = { [weak self] text, _ in
            self?.onTranscript?(text)
            self?.isRecording = false
            self?.setStatus("Trascrizione pronta: correggila e premi Traduci.")
        }
        self.recognizer.onError = { [weak self] err in
            self?.isRecording = false
            self?.setStatus(err.message)
        }
    }

    func translateGuestText(_ text: String) {
        translate(text, speaker: .guest, source: guestLanguage, target: staffLanguage)
    }

    func translateStaffText(_ text: String) {
        translate(text, speaker: .staff, source: staffLanguage, target: guestLanguage)
    }

    func reverseLanguages() {
        interruptAudio()
        let old = guestLanguage
        guestLanguage = staffLanguage
        staffLanguage = old
        setStatus("Direzione di traduzione invertita.")
    }

    /// Avvio esplicito del turno vocale: registra, trascrive con whisper a fine
    /// turno e mette il testo nel campo modificabile. Secondo tocco = fermi subito.
    func startGuestListening() {
        if isRecording {
            recognizer.stop()
            return
        }
        interruptAudio()
        isRecording = true
        setStatus("Registrazione… parla ora. Tocca di nuovo per fermare e trascrivere.")
        recognizer.start(languageCode: guestLanguage.code)
    }

    /// Ferma una registrazione in corso senza trascrivere.
    func stopRecording() {
        recognizer.stop()
        isRecording = false
        setStatus("Registrazione interrotta.")
    }

    func speakLatestTranslation() {        guard let last = turns.last else {
            setStatus("Niente da riprodurre: traduci prima un testo.")
            return
        }
        recognizer.stop()
        isRecording = false
        speaker.speak(last.translatedText, languageCode: last.targetLanguageCode)
        setStatus("Riproduzione nella lingua \(last.targetLanguageCode).")
    }

    func whisperStatus() -> String {
        let st = modelStore.status(languageCode: guestLanguage.code)
        switch st.state {
        case .ready: return "whisper ✓ offline"
        case .missingCLI, .missingModel: return "whisper: modello mancante"
        }
    }

    func clearConversation() {
        interruptAudio()
        turns.removeAll()
        setStatus("Conversazione cancellata.")
    }

    private func interruptAudio() {
        speaker.stop()
        recognizer.stop()
        isRecording = false
    }

    private func translate(_ text: String, speaker: ConversationSpeaker, source: Language, target: Language) {
        interruptAudio()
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
