import Foundation

struct EmailListComparisonResult: Equatable {
    let originalCount: Int
    let fetchedCount: Int
    let missingEmails: [String]
}

enum EmailListComparison {
    private static let listSeparators = CharacterSet.newlines.union(
        CharacterSet(charactersIn: ",，")
    )

    private static let entryBoundaryCharacters = CharacterSet.whitespacesAndNewlines
        .union(CharacterSet(charactersIn: "'\"“”‘’\u{FEFF}\u{200B}\u{2060}"))

    private static let ignoredKeyCharacters: Set<Character> = ["'", "\"", "“", "”", "‘", "’"]

    /// Splits either list into entries, ignoring commas, quotes, and extra whitespace.
    /// Case and all other characters are kept as-is.
    static func emails(from input: String) -> [String] {
        input
            .components(separatedBy: listSeparators)
            .compactMap { rawEntry in
                let entry = rawEntry.trimmingCharacters(in: entryBoundaryCharacters)
                return entry.isEmpty ? nil : entry
            }
    }

    /// Returns each missing email once, in the original list's order.
    static func compare(original: String, fetched: String) -> EmailListComparisonResult {
        let originalEmails = emails(from: original)
        let fetchedEmails = emails(from: fetched)
        let fetchedKeys = Set(fetchedEmails.map(comparisonKey))
        var missingKeys = Set<String>()

        let missingEmails = originalEmails.filter { email in
            let key = comparisonKey(email)
            return !fetchedKeys.contains(key) && missingKeys.insert(key).inserted
        }

        return EmailListComparisonResult(
            originalCount: originalEmails.count,
            fetchedCount: fetchedEmails.count,
            missingEmails: missingEmails
        )
    }

    private static func comparisonKey(_ email: String) -> String {
        email
            .filter { !$0.isWhitespace && !ignoredKeyCharacters.contains($0) }
    }
}
