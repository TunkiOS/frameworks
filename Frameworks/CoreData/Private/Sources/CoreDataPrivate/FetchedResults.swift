#if canImport(FoundationEssentials)
import FoundationEssentials
#else
import Foundation
#endif
import CoreModel

// Fetched results in sections, as a table view shows them: consecutive
// results with the same section name share a section (the request's sort
// is what brings them together), and each section has an index title, its
// name's first character in upper case.

/// Results grouped into named sections.
public struct ResultSections<Element> {
    /// One section's name, index title and elements.
    public struct Section {
        /// The name all the section's elements share.
        public let name: String
        /// The title the section index shows for it.
        public let indexTitle: String
        /// The elements, in result order.
        public internal(set) var elements: [Element]
    }

    /// The sections, in result order.
    public private(set) var sections: [Section] = []

    /// Groups elements by the section name each has.
    public init(_ elements: [Element], sectionName: (Element) -> String) {
        for element in elements {
            let name = sectionName(element)
            if let last = sections.indices.last, sections[last].name == name {
                sections[last].elements.append(element)
            } else {
                sections.append(Section(name: name, indexTitle: ResultSections.indexTitle(for: name), elements: [element]))
            }
        }
    }

    /// The index title for a section name: its first character, in upper case.
    public static func indexTitle(for name: String) -> String {
        name.first.map { String($0).uppercased() } ?? ""
    }

    /// The distinct index titles, in section order.
    public var sectionIndexTitles: [String] {
        var titles: [String] = []
        for section in sections where !titles.contains(section.indexTitle) { titles.append(section.indexTitle) }
        return titles
    }

    /// The element at a section and row, if both exist.
    public func element(section: Int, row: Int) -> Element? {
        guard sections.indices.contains(section), sections[section].elements.indices.contains(row) else { return nil }
        return sections[section].elements[row]
    }

    /// The section and row of the first element meeting a condition.
    public func position(where matches: (Element) -> Bool) -> (section: Int, row: Int)? {
        for (index, section) in sections.enumerated() {
            if let row = section.elements.firstIndex(where: matches) { return (index, row) }
        }
        return nil
    }

    /// The first section with an index title, or the given index when none has it.
    public func section(forIndexTitle title: String, at index: Int) -> Int {
        sections.firstIndex { $0.indexTitle == title } ?? index
    }
}

/// A fetch request's results in sections, refetched on demand.
public final class FetchedResultsController {
    /// The request whose results are shown.
    public let request: ObjectFetchRequest
    /// The context the request runs in.
    public let context: ObjectContext
    /// The key path whose value names each object's section; nil for one section.
    public let sectionNameKeyPath: String?
    /// The name of the cache a program asked for; results are not cached here.
    public let cacheName: String?
    /// Names an object's section, in place of the key path's value.
    public var sectionNameProvider: ((ManagedObject) -> String)?

    /// The results of the last fetch; nil before the first.
    public private(set) var fetchedObjects: [ManagedObject]?
    /// The sections of the last fetch; nil before the first.
    public private(set) var sections: ResultSections<ManagedObject>?

    /// Prepares to show a request's results.
    public init(request: ObjectFetchRequest, context: ObjectContext, sectionNameKeyPath: String? = nil, cacheName: String? = nil) {
        self.request = request
        self.context = context
        self.sectionNameKeyPath = sectionNameKeyPath
        self.cacheName = cacheName
    }

    /// Fetches the results and groups them.
    public func performFetch() throws {
        let objects = try context.objects(matching: request)
        fetchedObjects = objects
        guard sectionNameKeyPath != nil || sectionNameProvider != nil else {
            sections = ResultSections(objects) { _ in "" }
            return
        }
        sections = ResultSections(objects) { [self] object in sectionName(of: object) }
    }

    /// The object at a section and row.
    public func object(section: Int, row: Int) -> ManagedObject? {
        sections?.element(section: section, row: row)
    }

    /// The section and row of an object.
    public func position(of object: ManagedObject) -> (section: Int, row: Int)? {
        sections?.position { $0 === object }
    }

    private func sectionName(of object: ManagedObject) -> String {
        if let sectionNameProvider { return sectionNameProvider(object) }
        guard let keyPath = sectionNameKeyPath, let value = try? object.value(forKeyPath: keyPath) else { return "" }
        return FetchedResultsController.text(value)
    }

    /// A value as section-name text.
    public static func text(_ value: PropertyValue) -> String {
        switch value {
        case .attribute(let attribute): return text(attribute)
        case .object(let object): return object?.objectID.uri ?? ""
        case .objects(let objects): return objects.map(\.objectID.uri).joined(separator: ", ")
        case .opaque(let item): return item.map { "\($0)" } ?? ""
        }
    }

    /// An attribute value as section-name text: numbers in decimal, booleans as 1 or 0.
    public static func text(_ value: AttributeValue) -> String {
        switch value {
        case .null: return ""
        case .string(let text): return text
        case .bool(let flag): return flag ? "1" : "0"
        case .int16(let number): return String(number)
        case .int32(let number): return String(number)
        case .int64(let number): return String(number)
        case .float(let number): return number.rounded() == number && abs(number) < 1e15 ? String(Int64(number)) : String(number)
        case .double(let number): return number.rounded() == number && abs(number) < 1e15 ? String(Int64(number)) : String(number)
        case .decimal(let number): return "\(number)"
        case .uuid(let uuid): return uuid.uuidString
        case .url(let url): return url.absoluteString
        case .date(let date): return "\(date.timeIntervalSinceReferenceDate)"
        case .data(let data): return "\(data.count) bytes"
        case .composite: return ""
        }
    }
}
