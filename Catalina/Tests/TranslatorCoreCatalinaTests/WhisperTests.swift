import XCTest
@testable import TranslatorCoreCatalina

final class WhisperTests: XCTestCase {

    func testParseDropsBlankAndBracketLines() {
        let raw = "Guten Morgen, ein Zimmer bitte.\n[BLANK_AUDIO]\n\n[musica]\nDanke."
        XCTAssertEqual(
            WhisperSupport.parse(raw),
            "Guten Morgen, ein Zimmer bitte. Danke."
        )
    }

    func testParseEmptyStaysEmpty() {
        XCTAssertEqual(WhisperSupport.parse("  \n[BLANK_AUDIO]\n"), "")
    }

    func testModelFileNames() {
        XCTAssertEqual(WhisperSupport.modelFile(), "ggml-tiny.bin")
        XCTAssertEqual(WhisperSupport.modelFile(variant: "base"), "ggml-base.bin")
    }

    func testModelStoreDetectsMissingCLI() {
        let store = CatalinaModelStore(
            cliURL: URL(fileURLWithPath: "/nonexistent/whisper-cli"),
            modelsDir: URL(fileURLWithPath: "/tmp")
        )
        let st = store.status(languageCode: "de")
        XCTAssertEqual(st.state, .missingCLI)
        XCTAssertFalse(st.detail.isEmpty)
    }

    func testModelStoreDetectsMissingModel() {
        let store = CatalinaModelStore(
            cliURL: URL(fileURLWithPath: "/bin/ls"),
            modelsDir: URL(fileURLWithPath: "/nonexistent-models")
        )
        let st = store.status(languageCode: "it")
        XCTAssertEqual(st.state, .missingModel)
    }

    func testModelStoreReadyWhenBothPresent() throws {
        let dir = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let model = dir.appendingPathComponent(WhisperSupport.modelFile())
        FileManager.default.createFile(atPath: model.path, contents: Data([0x01]))
        let store = CatalinaModelStore(
            cliURL: URL(fileURLWithPath: "/bin/ls"),
            modelsDir: dir
        )
        XCTAssertEqual(store.status(languageCode: "de").state, .ready)
        try? FileManager.default.removeItem(at: dir)
    }
}
