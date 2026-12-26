import Foundation

enum EmailListFormatter {
    private static let boundaryWhitespace = CharacterSet.whitespacesAndNewlines
        .union(CharacterSet(charactersIn: "\u{FEFF}\u{200B}\u{2060}"))

    private static let trailingSeparators: Set<Character> = [",", "，", ";", "；"]

    private static let smartQuotes: [Character: Character] = [
        "“": "\"",
        "”": "\"",
        "‘": "'",
        "’": "'"
    ]

    /// Returns normalized entries in their original order.
    ///
    /// Surrounding whitespace and invisible characters, trailing separators,
    /// and wrapping quotes are removed. Wrapping quotes may be single, double,
    /// curly, mixed, or missing on one side. This keeps an already formatted
    /// list from being wrapped again and lets double quotes become single quotes.
    static func entries(from input: String) -> [String] {
        input
            .components(separatedBy: .newlines)
            .compactMap(normalizeEntry)
    }

    /// Wraps each entry in single quotes and separates entries with a comma.
    /// The last entry does not get a trailing comma.
    static func format(_ input: String) -> String {
        format(entries: entries(from: input))
    }

    static func format(entries: [String]) -> String {
        entries
            .map(quotedEntry)
            .joined(separator: ",\n")
    }

    private static func normalizeEntry(_ rawLine: String) -> String? {
        var value = rawLine.trimmingCharacters(in: boundaryWhitespace)

        repeat {
            let previous = value

            value = String(value.map { smartQuotes[$0] ?? $0 })

            while let last = value.last, trailingSeparators.contains(last) {
                value.removeLast()
                value = value.trimmingCharacters(in: boundaryWhitespace)
            }

            if let inner = removingBoundaryQuotes(from: value) {
                value = inner.trimmingCharacters(in: boundaryWhitespace)
            }

            if value == previous { break }
        } while true

        value = value.replacingOccurrences(of: "\"", with: "'")
        return value.isEmpty ? nil : value
    }

    private static func removingBoundaryQuotes(from value: String) -> String? {
        guard let first = value.first,
              let last = value.last,
              isQuote(first) || isQuote(last)
        else {
            return nil
        }

        if isQuote(first) && isQuote(last) {
            guard value.count >= 2 else { return "" }

            var inner = String(value.dropFirst().dropLast())
            if first == last {
                let quote = String(first)
                inner = inner.replacingOccurrences(of: quote + quote, with: quote)
            } else {
                inner = inner.replacingOccurrences(of: "''", with: "'")
                inner = inner.replacingOccurrences(of: "\"\"", with: "\"")
            }
            return inner
        }

        var result = value
        while let first = result.first, isQuote(first) {
            result.removeFirst()
        }
        while let last = result.last, isQuote(last) {
            result.removeLast()
        }
        return result
    }

    private static func isQuote(_ character: Character) -> Bool {
        character == "'" || character == "\""
    }

    private static func quotedEntry(_ value: String) -> String {
        let escaped = value.replacingOccurrences(of: "'", with: "''")
        return "'\(escaped)'"
    }
}
