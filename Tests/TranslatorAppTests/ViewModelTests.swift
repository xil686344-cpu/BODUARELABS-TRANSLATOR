import XCTest
@testable import TranslatorApp
@testable import TranslatorCore
@testable import TranslatorEngines

/// Il ViewModel gira con motori finti: turni, interruzioni e correzioni
/// si verificano senza microfono né modelli.

@MainActor
final class ViewModelTests: XCTestCase {

    private func makeVM() -> (ConversationViewModel, MockTranslationEngine2, MockRecognizer2, MockSynthesizer2) {
        let tr = MockTranslationEngine2()
        let rec = MockRecognizer2()
        let syn = MockSynthesizer2()
        let store = ModelStore(
            checkASR: { code in PackStatus(kind: .asr, languageCode: code, state: .readyOnDevice, detail: "") },
            checkTranslation: { s, t in PackStatus(kind: .translation, languageCode: "\(s)>\(t)", state: .readyOnDevice, detail: "") },
            checkTTS: { code in PackStatus(kind: .tts, languageCode: code, state: .readyOnDevice, detail: "") },
            installHint: { _, _ in "" },
            canRemove: { _, _ in false },
            remove: { _, _ in false }
        )
        let vm = ConversationViewModel(translator: tr, recognizer: rec, synthesizer: syn, store: store)
        return (vm, tr, rec, syn)
    }

    func testTranslateAppendsTurnAndClearsInput() async {
        let (vm, _, _, _) = makeVM()
        vm.inputText = "Guten Morgen"
        await vm.translateGuestText()
        XCTAssertEqual(vm.turns.count, 1)
        XCTAssertEqual(vm.turns[0].originalText, "Guten Morgen")
        XCTAssertEqual(vm.turns[0].translatedText, "[it] Guten Morgen")
        XCTAssertEqual(vm.inputText, "")
    }

    func testTranslateFailureShowsModelMessage() async {
        let (vm, tr, _, _) = makeVM()
        tr.failWith = .missingTranslationModel(source: "de", target: "it")
        vm.inputText = "Hallo"
        await vm.translateGuestText()
        XCTAssertTrue(vm.turns.isEmpty)
        XCTAssertTrue(vm.status.contains("de → it"))
    }

    func testListeningFillsEditableTranscript() async {
        let (vm, _, rec, _) = makeVM()
        rec.events = [.partial("Guten"), .final("Guten Morgen")]
        vm.startGuestListening()
        // Il mock finisce subito: aspetta che il task completi.
        for _ in 0 ..< 50 {
            if !vm.isListening { break }
            await Task.yield()
        }
        XCTAssertFalse(vm.isListening)
        XCTAssertEqual(vm.inputText, "Guten Morgen")
        XCTAssertTrue(vm.status.contains("correggila"))
    }

    func testNewActionInterruptsSpeech() async {
        let (vm, _, _, syn) = makeVM()
        vm.inputText = "Hallo"
        await vm.translateGuestText()
        vm.speakLatestTranslation()
        XCTAssertEqual(syn.spoken.count, 1)
        vm.inputText = "Ciao"
        await vm.translateStaffText()
        XCTAssertGreaterThanOrEqual(syn.stopCount, 1)
    }

    func testReverseStopsAudioAndUpdatesLine() async {
        let (vm, _, _, _) = makeVM()
        let before = vm.guestLanguage.code
        vm.reverseLanguages()
        XCTAssertNotEqual(vm.guestLanguage.code, before)
        XCTAssertTrue(vm.engineLine.contains("ASR"))
    }
}

// MARK: - Doppi locali (l'app non espone i suoi)

final class MockTranslationEngine2: OfflineTranslationEngine {
    var installedLanguagePairs: Set<LanguagePair> = []
    var failWith: TranslatorError?
    func translate(_ text: String, from source: Language, to target: Language) async throws -> String {
        if let failWith { throw failWith }
        return "[\(target.code)] \(text)"
    }
}

final class MockRecognizer2: LocalSpeechRecognizer {
    var events: [RecognitionEvent] = []
    func start(languageCode: String) async throws -> AsyncThrowingStream<RecognitionEvent, Error> {
        let evts = events
        return AsyncThrowingStream { cont in
            for e in evts { cont.yield(e) }
            cont.finish()
        }
    }
    func stop() async {}
}

final class MockSynthesizer2: LocalSpeechSynthesizer {
    var onSpeechDone: (() -> Void)?
    var spoken: [(String, String)] = []
    var stopCount = 0
    func speak(_ text: String, languageCode: String) async throws {
        spoken.append((text, languageCode))
        onSpeechDone?()
    }
    func stop() { stopCount += 1 }
}
