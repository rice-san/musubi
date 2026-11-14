import Foundation

public extension String {
    /// Canonicalized and trimmed form used as the stable key for Kanji
    var normalizedKanjiKey: String {
        self.precomposedStringWithCanonicalMapping.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
