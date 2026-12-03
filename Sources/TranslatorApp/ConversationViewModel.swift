import Foundation
import TranslatorCore
import TranslatorEngines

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
    @Published var isSpeaking = false
    @Published var micLevel: Float = 0
    @Published var engineLine = ""
    @Published var offlineOnly = false
    @Published var showModels = false

    let store: ModelStore
    private let translator: any OfflineTranslationEngine
    private let recognizer: any LocalSpeechRecognizer
    private let synthesizer: any LocalSpeechSynthesizer
    private let netGuard = OfflineGuard()
    private var listenTask: Task<Void, Never>?

    init(
        translator: any OfflineTranslationEngine = EngineFactory.makeTranslationEngine(),
        recognizer: any LocalSpeechRecognizer = EngineFactory.makeSpeechRecognizer(),
        synthesizer: any LocalSpeechSynthesizer = EngineFactory.makeSpeechSynthesizer(),
        store: ModelStore = EngineFactory.makeModelStore()
    ) {
        self.translator = translator
        self.recognizer = recognizer
        self.synthesizer = synthesizer
        self.store = store
        if let apple = recognizer as? AppleSpeechRecognizer {
            apple.levelHandler = { [weak self] lvl in self?.micLevel = lvl }
        }
        if let sys = synthesizer as? SystemSpeechSynthesizer {
            sys.onSpeechDone = { [weak self] in self?.isSpeaking = false }
        }
        netGuard.onChange = { [weak self] off in
            self?.offlineOnly = off
            self?.refreshEngineLine()
        }
        refreshEngineLine()
    }

    // MARK: - Stato motori

    func refreshEngineLine() {
        let asr = store.checkASR(guestLanguage.code)
        let mt = store.checkTranslation(guestLanguage.code, staffLanguage.code)
        let tts = store.checkTTS(staffLanguage.code)
        var parts: [String] = []
        switch asr.state {
        case .readyOnDevice: parts.append("ASR offline ✓")
        case .readyOnline: parts.append("ASR online")
        default: parts.append("ASR mancante")
        }
        switch mt.state {
        case .readyOnDevice: parts.append("MT offline ✓")
        case .readyOnline: parts.append("MT online")
        case .missing: parts.append("MT da scaricare")
        case .unsupportedOS: parts.append("MT: serve macOS 15+")
        }
        switch tts.state {
        case .readyOnDevice: parts.append("TTS ✓")
        default: parts.append("TTS mancante")
        }
        if offlineOnly { parts.append("solo on-device") }
        engineLine = parts.joined(separator: " · ")
        _ = tts
    }

    // MARK: - Traduzione

    func translateGuestText() async {
        await translate(
            inputText,
            speaker: .guest,
            source: guestLanguage,
            target: staffLanguage,
            inputMode: liveTranscript.isEmpty ? .text : .speech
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
        interruptAudio()
        let oldGuest = guestLanguage
        guestLanguage = staffLanguage
        staffLanguage = oldGuest
        liveTranscript = ""
        status = "Direzione di traduzione invertita."
        refreshEngineLine()
    }

    // MARK: - Ascolto a turni

    /// Avvio esplicito del turno vocale: chiede i permessi, trascrive in
    /// diretta (parziali), si ferma su silenzio, durata massima o secondo tocco.
    /// La trascrizione resta modificabile: correggila e premi Traduci.
    func startGuestListening() {
        if isListening {
            stopListening()
            return
        }
        interruptAudio(exceptMic: true)
        isListening = true
        micLevel = 0
        status = "Ascolto… parla ora. Tocca di nuovo per fermare."
        listenTask = Task {
            do {
                let stream = try await recognizer.start(languageCode: guestLanguage.code)
                for try await event in stream {
                    if Task.isCancelled { break }
                    switch event {
                    case .partial(let text):
                        liveTranscript = text
                        inputText = text
                    case .final(let text):
                        liveTranscript = text
                        inputText = text
                    }
                }
            } catch {
                if let terr = error as? TranslatorError {
                    status = terr.errorDescription ?? "Errore ascolto."
                } else if error is CancellationError {
                    status = "Ascolto interrotto."
                } else {
                    status = "Errore ascolto: \(error.localizedDescription)"
                }
            }
            isListening = false
            micLevel = 0
            if !inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                && status.hasPrefix("Ascolto") {
                status = "Trascrizione pronta: correggila e premi Traduci."
            }
        }
    }

    func stopListening() {
        listenTask?.cancel()
        listenTask = nil
        Task { await recognizer.stop() }
        isListening = false
        micLevel = 0
    }

    // MARK: - Voce in uscita

    func speakLatestTranslation() {
        if isSpeaking {
            synthesizer.stop()
            isSpeaking = false
            return
        }
        guard let last = turns.last else {
            status = "Niente da riprodurre: traduci prima un testo."
            return
        }
        stopListening()
        isSpeaking = true
        Task {
            do {
                try await synthesizer.speak(last.translatedText, languageCode: last.targetLanguageCode)
                status = "Riproduzione nella lingua \(last.targetLanguageCode)."
            } catch {
                isSpeaking = false
                status = (error as? TranslatorError)?.errorDescription ?? "Errore voce."
            }
        }
    }

    /// Legge un campione nella lingua data: prova reale della voce installata.
    func previewVoice(languageCode: String) {
        synthesizer.stop()
        let sample: [String: String] = [
            "it": "Buongiorno, questa è la voce italiana.",
            "de": "Guten Morgen, das ist die deutsche Stimme.",
            "en": "Good morning, this is the English voice.",
            "fr": "Bonjour, ceci est la voix française.",
            "es": "Buenos días, esta es la voz española.",
            "pt": "Bom dia, esta é a voz portuguesa.",
            "nl": "Goedemorgen, dit is de Nederlandse stem."
        ]
        Task {
            do {
                try await synthesizer.speak(sample[languageCode] ?? "Test.", languageCode: languageCode)
            } catch {
                status = (error as? TranslatorError)?.errorDescription ?? "Errore voce."
            }
        }
    }

    func stopVoice() {
        synthesizer.stop()
        isSpeaking = false
    }

    func clearConversation() {        interruptAudio()
        turns.removeAll()
        inputText = ""
        liveTranscript = ""
        status = "Conversazione cancellata."
    }

    /// Ferma voce e microfono: ogni nuova azione interrompe l'audio in corso.
    private func interruptAudio(exceptMic: Bool = false) {
        synthesizer.stop()
        isSpeaking = false
        if !exceptMic { stopListening() }
    }

    private func translate(
        _ text: String,
        speaker: ConversationSpeaker,
        source: Language,
        target: Language,
        inputMode: InputMode
    ) async {
        interruptAudio()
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
            liveTranscript = ""
            status = "Traduzione completata offline."
        } catch {
            status = (error as? TranslatorError)?.errorDescription ?? error.localizedDescription
        }
    }
}
