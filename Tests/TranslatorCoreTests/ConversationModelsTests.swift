import XCTest
@testable import TranslatorCore

final class ConversationModelsTests: XCTestCase {
    func testInitialLanguagesIncludeItalianAndGerman() {
        XCTAssertTrue(Language.initial.contains { $0.code == "it" })
        XCTAssertTrue(Language.initial.contains { $0.code == "de" })
    }

    func testMissingModelDoesNotReturnFakeTranslation() async {
        let engine = MissingModelTranslationEngine()
        let german = Language(code: "de", name: "Deutsch")
        let italian = Language(code: "it", name: "Italiano")

        do {
            _ = try await engine.translate(
                "Guten Morgen",
                from: german,
                to: italian
            )
            XCTFail("Senza modello installato non deve restituire una traduzione.")
        } catch let error as TranslatorError {
            XCTAssertEqual(
                error,
                .missingTranslationModel(source: "de", target: "it")
            )
        } catch {
            XCTFail("Errore inatteso: \(error)")
        }
    }

    func testConversationTurnKeepsBothTextsAndDirection() {
        let turn = ConversationTurn(
            speaker: .guest,
            inputMode: .speech,
            originalText: "Guten Morgen",
            translatedText: "Buongiorno",
            sourceLanguageCode: "de",
            targetLanguageCode: "it"
        )

        XCTAssertEqual(turn.originalText, "Guten Morgen")
        XCTAssertEqual(turn.translatedText, "Buongiorno")
        XCTAssertEqual(turn.sourceLanguageCode, "de")
        XCTAssertEqual(turn.targetLanguageCode, "it")
    }
}
