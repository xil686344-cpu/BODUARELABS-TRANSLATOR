import Foundation
import Translation
import TranslatorCore

/// Traduzione offline reale via Translation framework (macOS 15+).
/// I pacchetti lingua sono gestiti dal sistema; `installedLanguageCodes`
/// dice quali sono pronti per l'uso senza rete.
@available(macOS 15, *)
public final class AppleTranslationEngine: OfflineTranslationEngine {

    public init() {}

    public var installedLanguagePairs: Set<LanguagePair> {
        let codes = Self.installedLanguageCodes()
        var out = Set<LanguagePair>()
        for s in codes {
            for t in codes where s != t {
                out.insert(LanguagePair(sourceCode: s, targetCode: t))
            }
        }
        return out
    }

    public static func installedLanguageCodes() -> Set<String> {
        let langs = LanguageAvailability().installedLanguages
        let codes = langs.map { $0.languageCode?.identifier ?? "" }.filter { !$0.isEmpty }
        return Set(codes)
    }

    public func translate(
        _ text: String,
        from source: Language,
        to target: Language
    ) async throws -> String {
        let clean = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else { throw TranslatorError.emptyText }
        guard source.code != target.code else { throw TranslatorError.sameLanguage }
        do {
            let config = TranslationSession.Configuration(
                source: Locale.Language(identifier: source.code),
                target: Locale.Language(identifier: target.code)
            )
            let session = try await TranslationSession(configuration: config)
            let response = try await session.translate(clean)
            return response.targetText
        } catch let err as TranslatorError {
            throw err
        } catch {
            throw TranslatorError.modelLoadFailed(
                "\(source.code)→\(target.code): \(error.localizedDescription)"
            )
        }
    }
}
