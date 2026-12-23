/// The kinds of a tag's value, numbered as `CGImageMetadataType` is.
@frozen public enum MetadataKind: Int32, Sendable {
    case text = 1, unorderedList = 2, orderedList = 3, alternatives = 4, alternativeText = 5, structure = 6
}

/// A piece of metadata: a name in a namespace, with text or other tags.
public struct MetadataTag: Equatable, Sendable {
    public var namespace: String
    public var prefix: String
    /// The name; for a member of a list its place in brackets.
    public var name: String
    public var kind: MetadataKind
    /// The value, when it is text.
    public var text = ""
    /// The members of a list or the fields of a structure.
    public var children: [MetadataTag] = []
    /// What is said of the value beside it, such as its language.
    public var qualifiers: [MetadataTag] = []

    /// A tag with text.
    public init(namespace: String, prefix: String, name: String, text: String) {
        (self.namespace, self.prefix, self.name, kind, self.text) = (namespace, prefix, name, .text, text)
    }

    /// A tag that holds others.
    public init(namespace: String, prefix: String, name: String, kind: MetadataKind, children: [MetadataTag]) {
        (self.namespace, self.prefix, self.name, self.kind, self.children) = (namespace, prefix, name, kind, children)
    }

    /// The language of a text.
    public var language: String? { qualifiers.first { $0.prefix == "xml" && $0.name == "lang" }?.text }

    /// Says which language a text is in, by which it is also named.
    mutating func setLanguage(_ language: String) {
        name = "[\(language)]"
        qualifiers = [MetadataTag(namespace: MetadataTree.xml, prefix: "xml", name: "lang", text: language)]
    }

    /// The text of the tag, or of the first member of its list.
    public var firstText: String? {
        switch kind {
        case .text: return text
        case .structure: return nil
        case .alternativeText: return (children.first { $0.language == "x-default" } ?? children.first)?.firstText
        default: return children.first?.firstText
        }
    }

    /// Numbers the members of a list again.
    mutating func renumber() {
        guard kind != .text, kind != .structure else { return }
        for index in children.indices where children[index].language == nil { children[index].name = "[\(index)]" }
    }
}

/// A step of a path to a tag.
enum PathStep: Equatable {
    /// A name, with the prefix of its namespace when it is written.
    case name(prefix: String?, String)
    /// A place in a list.
    case place(Int)
    /// A language in a list of texts.
    case language(String)
    /// Something said of the value.
    case qualifier(prefix: String, String)

    /// The steps of a path: names after dots, places and languages in brackets, qualifiers after question marks. Nil when it isn't one.
    static func parse(_ path: String) -> [PathStep]? {
        var steps: [PathStep] = []
        var rest = Substring(path)
        if rest.first == "." { rest.removeFirst() }
        while let first = rest.first {
            if first == "[" {
                guard let end = rest.firstIndex(of: "]") else { return nil }
                let inside = String(rest[rest.index(after: rest.startIndex)..<end])
                guard !inside.isEmpty else { return nil }
                steps.append(Int(inside).map { .place($0) } ?? .language(inside))
                rest = rest[rest.index(after: end)...]
                if rest.first == "." { rest.removeFirst(); if rest.isEmpty { return nil } }
                continue
            }
            let asks = first == "?"
            if asks { rest.removeFirst() }
            let end = rest.firstIndex { ".[?".contains($0) } ?? rest.endIndex
            let word = rest[..<end]
            guard !word.isEmpty else { return nil }
            let parts = word.split(separator: ":", maxSplits: 1, omittingEmptySubsequences: false).map(String.init)
            guard parts.allSatisfy({ !$0.isEmpty }) else { return nil }
            if asks {
                guard parts.count == 2 else { return nil }
                steps.append(.qualifier(prefix: parts[0], parts[1]))
            } else {
                steps.append(parts.count == 2 ? .name(prefix: parts[0], parts[1]) : .name(prefix: nil, parts[0]))
            }
            rest = rest[end...]
            if rest.first == "." { rest.removeFirst(); if rest.isEmpty { return nil } }
        }
        return steps.isEmpty ? nil : steps
    }
}

/// The metadata of an image: tags, and the prefixes of their namespaces.
public struct MetadataTree: Equatable, Sendable {
    static let xml = "http://www.w3.org/XML/1998/namespace"
    static let rdf = "http://www.w3.org/1999/02/22-rdf-syntax-ns#"

    /// The namespaces that are known without being registered, by their prefixes.
    public static let knownNamespaces = [
        "exif": "http://ns.adobe.com/exif/1.0/", "aux": "http://ns.adobe.com/exif/1.0/aux/", "exifEX": "http://cipa.jp/exif/1.0/",
        "dc": "http://purl.org/dc/elements/1.1/", "Iptc4xmpCore": "http://iptc.org/std/Iptc4xmpCore/1.0/xmlns/",
        "Iptc4xmpExt": "http://iptc.org/std/Iptc4xmpExt/2008-02-29/", "photoshop": "http://ns.adobe.com/photoshop/1.0/",
        "tiff": "http://ns.adobe.com/tiff/1.0/", "xmp": "http://ns.adobe.com/xap/1.0/", "xmpRights": "http://ns.adobe.com/xap/1.0/rights/",
        "iio": "http://ns.apple.com/ImageIO/1.0/",
    ]

    /// The tags that aren't inside others, in the order in which they came.
    public private(set) var tags: [MetadataTag] = []
    /// The namespaces by their prefixes.
    public private(set) var namespaces = MetadataTree.knownNamespaces
    /// The prefix that each namespace has for good, even when another one takes the prefix.
    private var prefixes = Dictionary(uniqueKeysWithValues: MetadataTree.knownNamespaces.map { ($1, $0) })

    public init() {}

    /// Names a namespace; false when it already has another prefix.
    public mutating func register(namespace: String, prefix: String) -> Bool {
        if let known = self.prefix(of: namespace) { return known == prefix }
        namespaces[prefix] = namespace
        prefixes[namespace] = prefix
        return true
    }

    /// The prefix that a namespace has.
    public func prefix(of namespace: String) -> String? { prefixes[namespace] }

    /// Adds a tag, in place of one of its name.
    public mutating func put(_ tag: MetadataTag) {
        _ = register(namespace: tag.namespace, prefix: tag.prefix)
        if let index = tags.firstIndex(where: { $0.namespace == tag.namespace && $0.name == tag.name }) { tags[index] = tag } else { tags.append(tag) }
    }

    /// The tag with a prefix and a name.
    public func tag(_ prefix: String, _ name: String) -> MetadataTag? { tags.first { $0.prefix == prefix && $0.name == name && $0.namespace == namespaces[prefix] } }

    private func steps(_ path: String, in parent: MetadataTag?) -> [PathStep]? {
        guard let steps = PathStep.parse(path) else { return nil }
        guard let parent else {
            // The first name needs its prefix, and nothing else can come first.
            guard case .name(let prefix?, _)? = steps.first, namespaces[prefix] != nil else { return nil }
            return steps
        }
        return [.name(prefix: parent.prefix, parent.name)] + steps
    }

    private static func index(of step: PathStep, in tag: MetadataTag) -> Int? {
        switch step {
        case .name(let prefix, let name):
            guard tag.kind == .structure else { return nil }
            return tag.children.firstIndex { $0.name == name && (prefix == nil || $0.prefix == prefix) }
        case .place(let place): return tag.kind != .text && tag.kind != .structure && tag.children.indices.contains(place) ? place : nil
        case .language(let language): return tag.children.firstIndex { $0.language == language }
        case .qualifier: return nil
        }
    }

    /// The tag at a path, which starts inside a parent when one is given.
    public func tag(at path: String, in parent: MetadataTag? = nil) -> MetadataTag? {
        if let parent {
            return PathStep.parse(path).flatMap { MetadataTree.follow($0[...], from: parent) }
        }
        guard let steps = steps(path, in: nil), case .name(let prefix?, let name) = steps[0], let first = tag(prefix, name) else { return nil }
        return MetadataTree.follow(steps.dropFirst(), from: first)
    }

    private static func follow(_ steps: ArraySlice<PathStep>, from tag: MetadataTag) -> MetadataTag? {
        guard let step = steps.first else { return tag }
        if case .qualifier(let prefix, let name) = step {
            return tag.qualifiers.first { $0.prefix == prefix && $0.name == name }.flatMap { follow(steps.dropFirst(), from: $0) }
        }
        return index(of: step, in: tag).flatMap { follow(steps.dropFirst(), from: tag.children[$0]) }
    }

    /// Puts a tag at a path, making the lists and structures on the way. False when the path can't be followed. The tag gets the path's name.
    public mutating func set(_ tag: MetadataTag, at path: String, in parent: MetadataTag? = nil) -> Bool {
        guard let steps = steps(path, in: parent), case .name(let prefix?, let name) = steps[0], let namespace = namespaces[prefix] else { return false }
        let old = self.tag(prefix, name)
        guard var made = MetadataTree.replacing(old, steps.dropFirst(), with: tag, namespace: namespace, prefix: prefix, name: name, in: namespaces) else {
            return false
        }
        (made.namespace, made.prefix, made.name) = (namespace, prefix, name)
        put(made)
        return true
    }

    private static func replacing(_ old: MetadataTag?, _ steps: ArraySlice<PathStep>, with new: MetadataTag, namespace: String, prefix: String,
                                  name: String, in namespaces: [String: String]) -> MetadataTag? {
        guard let step = steps.first else {
            var tag = new
            (tag.namespace, tag.prefix, tag.name) = (namespace, prefix, name)
            // Text that is changed stays in its language.
            if tag.qualifiers.isEmpty, let old { tag.qualifiers = old.qualifiers }
            return tag
        }
        func inside(_ kind: MetadataKind) -> MetadataTag { MetadataTag(namespace: namespace, prefix: prefix, name: name, kind: kind, children: []) }
        var tag: MetadataTag
        var place: Int?
        var own = (namespace: namespace, prefix: prefix, name: "")
        switch step {
        case .name(let written, let field):
            tag = old ?? inside(.structure)
            guard tag.kind == .structure else { return nil }
            if let written {
                guard let known = namespaces[written] else { return nil }
                own = (known, written, field)
            } else { own.name = field }
            place = index(of: step, in: tag)
        case .place(let index):
            tag = old ?? inside(.orderedList)
            guard tag.kind != .text, tag.kind != .structure, index >= 0, index <= tag.children.count else { return nil }
            own.name = "[\(index)]"
            place = index < tag.children.count ? index : nil
        case .language(let language):
            tag = old ?? inside(.alternativeText)
            guard tag.kind == .alternativeText else { return nil }
            own.name = "[\(language)]"
            place = index(of: step, in: tag)
        case .qualifier(let written, let field):
            guard var tag = old, steps.count == 1, let known = written == "xml" ? xml : namespaces[written] else { return nil }
            var qualifier = new
            (qualifier.namespace, qualifier.prefix, qualifier.name) = (known, written, field)
            tag.qualifiers.removeAll { $0.prefix == written && $0.name == field }
            tag.qualifiers.append(qualifier)
            return tag
        }
        let before = place.map { tag.children[$0] }
        guard var child = replacing(before, steps.dropFirst(), with: new, namespace: own.namespace, prefix: own.prefix, name: own.name, in: namespaces)
        else { return nil }
        if case .language(let language) = step { child.setLanguage(language) }
        if let place { tag.children[place] = child } else { tag.children.append(child) }
        return tag
    }

    /// Takes away the tag at a path; false when there is none.
    public mutating func remove(at path: String, in parent: MetadataTag? = nil) -> Bool {
        guard let steps = steps(path, in: parent), case .name(let prefix?, let name) = steps[0],
              let index = tags.firstIndex(where: { $0.prefix == prefix && $0.name == name }) else { return false }
        if steps.count == 1 { tags.remove(at: index); return true }
        guard let changed = MetadataTree.removing(steps.dropFirst(), from: tags[index]) else { return false }
        tags[index] = changed
        return true
    }

    private static func removing(_ steps: ArraySlice<PathStep>, from tag: MetadataTag) -> MetadataTag? {
        guard let step = steps.first else { return nil }
        var tag = tag
        if case .qualifier(let prefix, let name) = step {
            guard steps.count == 1, let index = tag.qualifiers.firstIndex(where: { $0.prefix == prefix && $0.name == name }) else { return nil }
            tag.qualifiers.remove(at: index)
            return tag
        }
        guard let index = index(of: step, in: tag) else { return nil }
        if steps.count == 1 {
            tag.children.remove(at: index)
            tag.renumber()
        } else {
            guard let changed = removing(steps.dropFirst(), from: tag.children[index]) else { return nil }
            tag.children[index] = changed
        }
        return tag
    }

    /// The tags with their paths, those inside others too when asked for. The walk ends when `visit` gives false.
    public func enumerate(from root: String? = nil, recursively: Bool, _ visit: (String, MetadataTag) -> Bool) {
        func walk(_ path: String, _ tag: MetadataTag) -> Bool {
            guard visit(path, tag) else { return false }
            return !recursively || inside(path, tag)
        }
        func inside(_ path: String, _ tag: MetadataTag) -> Bool {
            for child in tag.children where !walk(tag.kind == .structure ? "\(path).\(child.pathName(in: tag))" : path + child.name, child) { return false }
            return true
        }
        if let root, !root.isEmpty {
            if let tag = tag(at: root) { _ = inside(root, tag) }
            return
        }
        for tag in tags where !walk("\(tag.prefix):\(tag.name)", tag) { return }
    }
}

extension MetadataTag {
    /// The name of a field in a path: with its prefix only where that isn't the structure's.
    fileprivate func pathName(in structure: MetadataTag) -> String { prefix == structure.prefix ? name : "\(prefix):\(name)" }

    /// A tag for a value: text, a list, or a structure whose fields have the namespace of the tag. Nil for bytes.
    public init?(namespace: String, prefix: String, name: String, value: PropertyValue, kind: MetadataKind? = nil) {
        switch value {
        case .list(let values):
            let kind = kind ?? .orderedList
            guard kind != .text, kind != .structure else { return nil }
            var children: [MetadataTag] = []
            for (index, value) in values.enumerated() {
                guard var child = MetadataTag(namespace: namespace, prefix: prefix, name: "[\(index)]", value: value) else { return nil }
                if kind == .alternativeText { child.setLanguage(index == 0 ? "x-default" : "[\(index)]") }
                children.append(child)
            }
            self.init(namespace: namespace, prefix: prefix, name: name, kind: kind, children: children)
        case .table(let fields):
            guard kind == nil || kind == .structure else { return nil }
            var children: [MetadataTag] = []
            for field in fields.keys.sorted() {
                guard let child = MetadataTag(namespace: namespace, prefix: prefix, name: field, value: fields[field]!) else { return nil }
                children.append(child)
            }
            self.init(namespace: namespace, prefix: prefix, name: name, kind: .structure, children: children)
        default:
            guard kind == nil || kind == .text, let text = value.plainText else { return nil }
            self.init(namespace: namespace, prefix: prefix, name: name, text: text)
        }
    }
}
