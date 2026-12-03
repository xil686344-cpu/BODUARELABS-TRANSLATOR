import XCTest
import AVFoundation
@testable import TranslatorEngines
@testable import TranslatorCore

/// Test puri dei motori: nessuna rete, nessun microfono, nessun modello.

final class EngineUnitTests: XCTestCase {

    func testRmsOfSilenceIsZero() {
        let format = AVAudioFormat(standardFormatWithSampleRate: 16000, channels: 1)!
        let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: 128)!
        buffer.frameLength = 128
        memset(buffer.floatChannelData![0], 0, 128 * MemoryLayout<Float>.size)
        XCTAssertEqual(AppleSpeechRecognizer.rms(of: buffer), 0, accuracy: 0.0001)
    }

    func testRmsOfConstantSignal() {
        let format = AVAudioFormat(standardFormatWithSampleRate: 16000, channels: 1)!
        let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: 64)!
        buffer.frameLength = 64
        for i in 0 ..< 64 { buffer.floatChannelData![0][i] = 0.5 }
        XCTAssertEqual(AppleSpeechRecognizer.rms(of: buffer), 0.5, accuracy: 0.0001)
    }

    func testPickLocaleMatchesPrefixCaseInsensitive() {
        let locales = ["it-IT", "de-DE", "en-US"]
        XCTAssertEqual(SystemSpeechSynthesizer.pickLocale(prefix: "de", locales: locales), "de-DE")
        XCTAssertEqual(SystemSpeechSynthesizer.pickLocale(prefix: "IT", locales: locales), "it-IT")
        XCTAssertNil(SystemSpeechSynthesizer.pickLocale(prefix: "fr", locales: locales))
    }

    func testPickLocalePrefersFirstMatch() {
        let locales = ["en-US", "en-GB"]
        XCTAssertEqual(SystemSpeechSynthesizer.pickLocale(prefix: "en", locales: locales), "en-US")
    }

    func testMissingModelEngineStillHonest() async {
        let engine = MissingModelTranslationEngine()
        do {
            _ = try await engine.translate(
                "Hallo",
                from: Language(code: "de", name: "Deutsch"),
                to: Language(code: "it", name: "Italiano")
            )
            XCTFail("Doveva fallire senza modello.")
        } catch let err as TranslatorError {
            XCTAssertEqual(err, .missingTranslationModel(source: "de", target: "it"))
        } catch {
            XCTFail("Errore inatteso: \(error)")
        }
    }

    func testFactoryFallsBackBelowMacOS15() {
        if #available(macOS 15, *) {
            // Su macOS 15+ il motore reale esiste (i modelli si verificano a parte).
            XCTAssertTrue(EngineFactory.makeTranslationEngine() is AppleTranslationEngine)
        } else {
            XCTAssertTrue(EngineFactory.makeTranslationEngine() is MissingModelTranslationEngine)
        }
    }
}
