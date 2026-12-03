import XCTest
@testable import TranslatorCore

/// Doppi di test: nessun hardware, nessun modello, risposte programmate.

final class MockTranslationEngine: OfflineTranslationEngine {
    var pairs: Set<LanguagePair> = []
    var script: [String: Result<String, TranslatorError>] = [:]
    private(set) var calls: [(String, String, String)] = []

    var installedLanguagePairs: Set<LanguagePair> { pairs }

    func translate(_ text: String, from source: Language, to target: Language) async throws -> String {
        calls.append((text, source.code, target.code))
        let key = "\(source.code)>\(target.code):\(text)"
        switch script[key] ?? .success("[\(target.code)] \(text)") {
        case .success(let out): return out
        case .failure(let err): throw err
        }
    }
}

final class MockRecognizer: LocalSpeechRecognizer {
    var events: [RecognitionEvent] = []
    var error: TranslatorError?
    private(set) var started: [String] = []
    private(set) var stopCount = 0

    func start(languageCode: String) async throws -> AsyncThrowingStream<RecognitionEvent, Error> {
        started.append(languageCode)
        if let error { throw error }
        let evts = events
        return AsyncThrowingStream { cont in
            for e in evts { cont.yield(e) }
            cont.finish()
        }
    }

    func stop() async { stopCount += 1 }
}

final class MockSynthesizer: LocalSpeechSynthesizer {
    var onSpeechDone: (() -> Void)?
    private(set) var spoken: [(String, String)] = []
    private(set) var stopCount = 0

    func speak(_ text: String, languageCode: String) async throws {
        spoken.append((text, languageCode))
        onSpeechDone?()
    }

    func stop() { stopCount += 1 }
}

final class EngineMocksTests: XCTestCase {

    func testMockTranslatorEchoesWithTargetPrefix() async throws {
        let engine = MockTranslationEngine()
        let out = try await engine.translate(
            "Guten Morgen",
            from: Language(code: "de", name: "Deutsch"),
            to: Language(code: "it", name: "Italiano")
        )
        XCTAssertEqual(out, "[it] Guten Morgen")
        XCTAssertEqual(engine.calls.count, 1)
    }

    func testMockTranslatorReplaysScriptedError() async {
        let engine = MockTranslationEngine()
        engine.script["de>it:Hallo"] = .failure(.missingTranslationModel(source: "de", target: "it"))
        do {
            _ = try await engine.translate(
                "Hallo",
                from: Language(code: "de", name: "Deutsch"),
                to: Language(code: "it", name: "Italiano")
            )
            XCTFail("Doveva fallire.")
        } catch let err as TranslatorError {
            XCTAssertEqual(err, .missingTranslationModel(source: "de", target: "it"))
        } catch {
            XCTFail("Errore inatteso: \(error)")
        }
    }

    func testMockRecognizerStreamsScriptedEvents() async throws {
        let rec = MockRecognizer()
        rec.events = [.partial("Guten"), .final("Guten Morgen")]
        let stream = try await rec.start(languageCode: "de")
        var got: [RecognitionEvent] = []
        for try await e in stream { got.append(e) }
        XCTAssertEqual(got.count, 2)
        XCTAssertEqual(rec.started, ["de"])
        await rec.stop()
        XCTAssertEqual(rec.stopCount, 1)
    }

    func testMockRecognizerThrowsOnDemand() async {
        let rec = MockRecognizer()
        rec.error = .speechPermissionDenied
        do {
            _ = try await rec.start(languageCode: "it")
            XCTFail("Doveva fallire.")
        } catch let err as TranslatorError {
            XCTAssertEqual(err, .speechPermissionDenied)
        } catch {
            XCTFail("Errore inatteso: \(error)")
        }
    }

    func testModelStoreUsesInjectedCheckers() {
        let store = ModelStore(
            checkASR: { code in PackStatus(kind: .asr, languageCode: code, state: .readyOnDevice, detail: "ok") },
            checkTranslation: { s, t in PackStatus(kind: .translation, languageCode: "\(s)>\(t)", state: .missing, detail: "ko") },
            checkTTS: { code in PackStatus(kind: .tts, languageCode: code, state: .readyOnDevice, detail: "ok") },
            installHint: { _, _ in "hint" },
            canRemove: { _, _ in false },
            remove: { _, _ in false }
        )
        XCTAssertEqual(store.checkASR("de").state, .readyOnDevice)
        XCTAssertEqual(store.checkTranslation("de", "it").state, .missing)
        XCTAssertEqual(store.checkTTS("it").state, .readyOnDevice)
        XCTAssertFalse(store.canRemove(.tts, "it"))
    }

    func testAllPairsSkipsSameLanguage() {
        let langs = [Language(code: "it", name: "Italiano"), Language(code: "de", name: "Deutsch")]
        let pairs = ModelStore.allPairs(langs)
        XCTAssertEqual(pairs.count, 2)
        XCTAssertTrue(pairs.allSatisfy { $0.0.code != $0.1.code })
    }

    func testNewErrorMessagesAreNotEmpty() {
        for err in [TranslatorError.networkRequired("x"),
                    TranslatorError.audioEngineFailed("y"),
                    TranslatorError.interrupted] as [TranslatorError] {
            XCTAssertNotNil(err.errorDescription)
            XCTAssertFalse(err.errorDescription!.isEmpty)
        }
    }
}
