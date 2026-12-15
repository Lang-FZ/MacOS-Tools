import Foundation

enum CSVParser {
    private struct ColumnMap {
        let id: Int
        let name: Int
        let category: Int
        let subcategory: Int
    }

    static func load(from url: URL) throws -> CategoryStats {
        let data: Data
        do {
            data = try Data(contentsOf: url)
        } catch {
            throw CSVImportError.unreadable
        }
        return try parse(data: data, fileName: url.lastPathComponent)
    }

    static func parse(data: Data, fileName: String) throws -> CategoryStats {
        guard !data.isEmpty else {
            throw CSVImportError.emptyFile
        }
        guard let text = String(data: data, encoding: .utf8) else {
            throw CSVImportError.unsupportedEncoding
        }
        return try parse(text: text, fileName: fileName)
    }

    static func parse(text: String, fileName: String) throws -> CategoryStats {
        var contents = text
        if contents.hasPrefix("\u{FEFF}") {
            contents.removeFirst()
        }

        let allRows = try parseRows(contents)
        let rows = allRows.filter { row in
            row.contains { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        }
        guard let header = rows.first else {
            throw CSVImportError.emptyFile
        }

        let columnMap = try makeColumnMap(from: header)
        let dataRows = rows.dropFirst()
        var records: [CourseRecord] = []
        records.reserveCapacity(dataRows.count)

        for row in dataRows {
            func value(at index: Int) -> String {
                guard index < row.count else { return "" }
                return row[index].trimmingCharacters(in: .whitespacesAndNewlines)
            }

            let courseID = value(at: columnMap.id)
            let name = value(at: columnMap.name)
            let category = value(at: columnMap.category)
            let subcategory = value(at: columnMap.subcategory)

            if courseID.isEmpty, name.isEmpty, category.isEmpty, subcategory.isEmpty {
                continue
            }

            records.append(
                CourseRecord(
                    rowNumber: records.count + 1,
                    courseID: courseID,
                    name: name,
                    category: category,
                    subcategory: subcategory
                )
            )
        }

        guard !records.isEmpty else {
            throw CSVImportError.noRows
        }

        return CategoryStats(
            fileName: fileName,
            records: records,
            groups: makeGroups(from: records)
        )
    }

    private static func makeColumnMap(from header: [String]) throws -> ColumnMap {
        let tokens = header.map { token(for: $0) }

        func index(of name: String) -> Int? {
            tokens.firstIndex(of: name)
        }

        let idIndex = index(of: "id")
        let nameIndex = index(of: "name")
        let categoryIndex = index(of: "category")
        let subcategoryIndex = index(of: "subcategory")

        var missing: [String] = []
        if idIndex == nil { missing.append("id") }
        if nameIndex == nil { missing.append("name") }
        if categoryIndex == nil { missing.append("Category") }
        if subcategoryIndex == nil { missing.append("Sub-category") }

        guard
            let idIndex,
            let nameIndex,
            let categoryIndex,
            let subcategoryIndex
        else {
            throw CSVImportError.missingColumns(missing)
        }

        return ColumnMap(
            id: idIndex,
            name: nameIndex,
            category: categoryIndex,
            subcategory: subcategoryIndex
        )
    }

    private static func token(for header: String) -> String {
        header
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()
            .filter { $0.isLetter || $0.isNumber }
    }

    private static func makeGroups(from records: [CourseRecord]) -> [CategoryGroup] {
        var buckets: [GroupKey: [CourseRecord]] = [:]
        for record in records {
            let key = GroupKey(
                category: record.category,
                subcategory: record.subcategory
            )
            buckets[key, default: []].append(record)
        }

        return buckets
            .map { element -> CategoryGroup in
                let records = element.value
                let first = records[0]
                return CategoryGroup(
                    key: element.key,
                    category: displayLabel(for: first.category),
                    subcategory: displayLabel(for: first.subcategory),
                    records: records
                )
            }
            .sorted(by: groupOrder)
    }

    private static func displayLabel(for value: String) -> String {
        value.isEmpty ? "—" : value
    }

    private static func groupOrder(_ lhs: CategoryGroup, _ rhs: CategoryGroup) -> Bool {
        let categoryOrder = lhs.category.localizedCaseInsensitiveCompare(rhs.category)
        if categoryOrder != .orderedSame {
            return categoryOrder == .orderedAscending
        }

        let subcategoryOrder = lhs.subcategory.localizedCaseInsensitiveCompare(rhs.subcategory)
        if subcategoryOrder != .orderedSame {
            return subcategoryOrder == .orderedAscending
        }

        if lhs.category != rhs.category {
            return lhs.category < rhs.category
        }
        return lhs.subcategory < rhs.subcategory
    }

    private static func parseRows(_ text: String) throws -> [[String]] {
        let bytes = Array(text.utf8)
        var rows: [[String]] = []
        var row: [String] = []
        var field: [UInt8] = []
        var inQuotes = false
        var index = 0

        func appendField() {
            row.append(String(decoding: field, as: UTF8.self))
            field.removeAll(keepingCapacity: true)
        }

        func appendRow() {
            appendField()
            rows.append(row)
            row.removeAll(keepingCapacity: true)
        }

        while index < bytes.count {
            let byte = bytes[index]

            if inQuotes {
                if byte == 0x22 {
                    if index + 1 < bytes.count, bytes[index + 1] == 0x22 {
                        field.append(0x22)
                        index += 2
                        continue
                    }
                    inQuotes = false
                } else {
                    field.append(byte)
                }
                index += 1
                continue
            }

            switch byte {
            case 0x22:
                if field.isEmpty {
                    inQuotes = true
                } else {
                    field.append(byte)
                }
            case 0x2C:
                appendField()
            case 0x0A:
                appendRow()
            case 0x0D:
                if index + 1 < bytes.count, bytes[index + 1] == 0x0A {
                    index += 1
                }
                appendRow()
            default:
                field.append(byte)
            }
            index += 1
        }

        if inQuotes {
            throw CSVImportError.malformedCSV
        }
        if !field.isEmpty || !row.isEmpty {
            appendRow()
        }
        return rows
    }
}
