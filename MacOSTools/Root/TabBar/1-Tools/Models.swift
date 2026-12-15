import Foundation

struct CourseRecord: Identifiable, Hashable, Sendable {
    let rowNumber: Int
    let courseID: String
    let name: String
    let category: String
    let subcategory: String

    var id: Int { rowNumber }
}

struct GroupKey: Hashable, Sendable {
    let category: String
    let subcategory: String

    init(category: String, subcategory: String) {
        self.category = Self.normalized(category)
        self.subcategory = Self.normalized(subcategory)
    }

    private static func normalized(_ value: String) -> String {
        value.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    var stableID: String {
        "\(category)\u{1F}\(subcategory)"
    }
}

struct CategoryGroup: Identifiable, Sendable {
    let key: GroupKey
    let category: String
    let subcategory: String
    let records: [CourseRecord]

    var id: String { key.stableID }
    var count: Int { records.count }
}

struct CategoryStats: Sendable {
    let fileName: String
    let records: [CourseRecord]
    let groups: [CategoryGroup]
}

enum CSVImportError: Error, Sendable {
    case unreadable
    case unsupportedEncoding
    case emptyFile
    case missingColumns([String])
    case malformedCSV
    case noRows
}

enum AppError: Error, Sendable {
    case csv(CSVImportError)
    case invalidFileType
    case filePicker
}

extension AppError {
    @MainActor
    func localizedMessage(using appManager: AppManager) -> String {
        switch self {
        case .invalidFileType:
            return appManager.localized("Error.InvalidFileType")
        case .filePicker:
            return appManager.localized("Error.FilePicker")
        case .csv(let error):
            return error.localizedMessage(using: appManager)
        }
    }
}

extension CSVImportError {
    @MainActor
    func localizedMessage(using appManager: AppManager) -> String {
        switch self {
        case .unreadable:
            return appManager.localized("Error.CSV.Unreadable")
        case .unsupportedEncoding:
            return appManager.localized("Error.CSV.UnsupportedEncoding")
        case .emptyFile:
            return appManager.localized("Error.CSV.EmptyFile")
        case .missingColumns(let columns):
            let separator = appManager.localized("Common.ListSeparator")
            return appManager.localized(
                "Error.CSV.MissingColumns",
                replacements: ["{columns}": columns.joined(separator: separator)]
            )
        case .malformedCSV:
            return appManager.localized("Error.CSV.Malformed")
        case .noRows:
            return appManager.localized("Error.CSV.NoRows")
        }
    }
}
