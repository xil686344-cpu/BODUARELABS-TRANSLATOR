import XCTest
@testable import TranslatorCoreCatalina

final class ConversationModelsTests: XCTestCase {

    func testInitialLanguagesIncludeItalianAndGerman() {
        XCTAssertTrue(Language.initial.contains(where: { $0.code == "it" }))
        XCTAssertTrue(Language.initial.contains(where: { $0.code == "de" }))
    }

    func testMissingModelDoesNotReturnFakeTranslation() {
        let exp = expectation(description: "completion")
        let engine = MissingModelTranslationEngine()
        let german = Language(code: "de", name: "Deutsch")
        let italian = Language(code: "it", name: "Italiano")

        engine.translate("Guten Morgen", from: german, to: italian) { result in
            switch result {
            case .failure(let err):
                XCTAssertEqual(err, .missingTranslationModel(source: "de", target: "it"))
            case .success:
                XCTFail("Senza modello installato non deve restituire una traduzione.")
            }
            exp.fulfill()
        }
        waitForExpectations(timeout: 2.0, handler: nil)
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
