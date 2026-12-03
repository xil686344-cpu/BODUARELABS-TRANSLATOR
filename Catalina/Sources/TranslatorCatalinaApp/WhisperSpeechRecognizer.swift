import Foundation
import TranslatorCoreCatalina

/// Riconoscitore reale su Catalina: registra con AudioRecorder e trascrive
/// con whisper.cpp a fine turno. Niente parziali (whisper lavora su file):
/// un solo evento finale per turno, pronto da correggere nel campo di testo.
final class WhisperSpeechRecognizer: LocalSpeechRecognizer {

    var onEvent: ((String, Bool) -> Void)?
    var onError: ((TranslatorError) -> Void)?
    var onLevel: ((Float) -> Void)?

    private let recorder = AudioRecorder()
    private let store: CatalinaModelStore
    private var recording = false
    private var languageCode = "it"

    init(store: CatalinaModelStore = CatalinaModelStore.standard()) {
        self.store = store
        recorder.onLevel = { [weak self] lvl in self?.onLevel?(lvl) }
        recorder.onAutoStop = { [weak self] in self?.finish() }
    }

    func start(languageCode: String) {
        if recording {
            finish()
            return
        }
        self.languageCode = languageCode
        let st = store.status(languageCode: languageCode)
        guard st.state == .ready else {
            onError?(.modelLoadFailed(st.detail))
            return
        }
        do {
            _ = try recorder.start()
            recording = true
        } catch let err as TranslatorError {
            onError?(err)
        } catch {
            onError?(.audioEngineFailed(error.localizedDescription))
        }
    }

    func stop() {
        finish()
    }

    private func finish() {
        guard recording else { return }
        recording = false
        guard let wav = recorder.stop() else {
            onError?(.audioEngineFailed("registrazione vuota."))
            return
        }
        let lang = languageCode
        let engine = WhisperEngine(cliURL: store.cliURL, modelsDir: store.modelsDir)
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            do {
                let text = try engine.transcribe(wav: wav, languageCode: lang)
                try? FileManager.default.removeItem(at: wav)
                DispatchQueue.main.async {
                    if text.isEmpty {
                        self?.onError?(.audioEngineFailed("whisper: nessuna voce rilevata."))
                    } else {
                        self?.onEvent?(text, true)
                    }
                }
            } catch let err as TranslatorError {
                try? FileManager.default.removeItem(at: wav)
                DispatchQueue.main.async { self?.onError?(err) }
            } catch {
                try? FileManager.default.removeItem(at: wav)
                DispatchQueue.main.async { self?.onError?(.audioEngineFailed(error.localizedDescription)) }
            }
        }
    }
}
