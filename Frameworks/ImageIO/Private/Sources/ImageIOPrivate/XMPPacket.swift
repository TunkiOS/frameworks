/// Metadata as XMP writes it (ISO 16684-1): RDF in XML.
public enum XMPPacket {
    // MARK: - Writing

    static func escaped(_ text: String) -> String {
        var result = ""
        for character in text.unicodeScalars {
            switch character {
            case "&": result += "&amp;"
            case "<": result += "&lt;"
            case ">": result += "&gt;"
            case "\"": result += "&quot;"
            default: result.unicodeScalars.append(character)
            }
        }
        return result
    }

    /// The text for metadata; nil when there are no tags.
    public static func write(_ tree: MetadataTree) -> String? {
        let tags = tree.tags.filter { $0.prefix != "iio" }
        guard !tags.isEmpty else { return nil }
        var prefixes: [String] = []
        var spaces: [String: String] = [:]
        func note(_ tag: MetadataTag) {
            if spaces.updateValue(tag.namespace, forKey: tag.prefix) == nil { prefixes.append(tag.prefix) }
            tag.children.forEach(note)
        }
        tags.forEach(note)
        var lines = ["<x:xmpmeta xmlns:x=\"adobe:ns:meta/\" x:xmptk=\"XMP Core 6.0.0\">", "   <rdf:RDF xmlns:rdf=\"\(MetadataTree.rdf)\">",
                     "      <rdf:Description rdf:about=\"\""]
        for (index, prefix) in prefixes.enumerated() {
            lines.append("            xmlns:\(prefix)=\"\(escaped(spaces[prefix]!))\"" + (index == prefixes.count - 1 ? ">" : ""))
        }
        // One namespace after the other, in the order in which they come.
        for prefix in prefixes { for tag in tags where tag.prefix == prefix { write(tag, as: "\(prefix):\(tag.name)", depth: 3, to: &lines) } }
        lines += ["      </rdf:Description>", "   </rdf:RDF>", "</x:xmpmeta>", ""]
        return lines.joined(separator: "\n")
    }

    private static func write(_ tag: MetadataTag, as name: String, depth: Int, to lines: inout [String]) {
        let space = String(repeating: "   ", count: depth)
        let language = tag.language.map { " xml:lang=\"\(escaped($0))\"" } ?? ""
        switch tag.kind {
        case .text: lines.append("\(space)<\(name)\(language)>\(escaped(tag.text))</\(name)>")
        case .structure:
            lines.append("\(space)<\(name) rdf:parseType=\"Resource\">")
            for child in tag.children { write(child, as: "\(child.prefix):\(child.name)", depth: depth + 1, to: &lines) }
            lines.append("\(space)</\(name)>")
        default:
            let list = tag.kind == .unorderedList ? "Bag" : tag.kind == .orderedList ? "Seq" : "Alt"
            lines += ["\(space)<\(name)>", "\(space)   <rdf:\(list)>"]
            for child in tag.children { write(child, as: "rdf:li", depth: depth + 2, to: &lines) }
            lines += ["\(space)   </rdf:\(list)>", "\(space)</\(name)>"]
        }
    }

    // MARK: - Reading

    /// An element of XML, with its namespace and those of its attributes found.
    private final class Element {
        let namespace: String, prefix: String, name: String
        var attributes: [(namespace: String, prefix: String, name: String, value: String)] = []
        var children: [Element] = []
        var text = ""

        init(_ namespace: String, _ prefix: String, _ name: String) { (self.namespace, self.prefix, self.name) = (namespace, prefix, name) }

        func attribute(_ namespace: String, _ name: String) -> String? { attributes.first { $0.namespace == namespace && $0.name == name }?.value }
        func isRDF(_ name: String) -> Bool { namespace == MetadataTree.rdf && self.name == name }
    }

    /// How deep elements may be inside each other.
    private static let deepest = 64

    /// Reads the elements of a text; nil when it isn't well formed.
    private static func elements(_ text: [UInt8]) -> Element? {
        var at = 0
        let root = Element("", "", "")
        var open: [(element: Element, tag: String, spaces: [String: String])] = [(root, "", ["xml": MetadataTree.xml])]
        func starts(_ word: String) -> Bool { text[at...].starts(with: word.utf8) }
        func skip(past word: String) -> Bool {
            let word = Array(word.utf8)
            while at + word.count <= text.count { if text[at] == word[0], text[at...].starts(with: word) { at += word.count; return true }; at += 1 }
            return false
        }
        func isSpace(_ byte: UInt8) -> Bool { byte == 32 || (9...13).contains(byte) }
        func skipSpace() { while at < text.count, isSpace(text[at]) { at += 1 } }
        func name() -> String {
            let start = at
            while at < text.count, !isSpace(text[at]), !"=/>\"'<".utf8.contains(text[at]) { at += 1 }
            return String(decoding: text[start..<at], as: UTF8.self)
        }
        func split(_ name: String) -> (prefix: String, name: String) {
            guard let colon = name.firstIndex(of: ":") else { return ("", name) }
            return (String(name[..<colon]), String(name[name.index(after: colon)...]))
        }
        while at < text.count {
            guard text[at] == UInt8(ascii: "<") else {
                let start = at
                while at < text.count, text[at] != UInt8(ascii: "<") { at += 1 }
                open[open.count - 1].element.text += unescaped(text[start..<at])
                continue
            }
            if starts("<!--") { guard skip(past: "-->") else { return nil }; continue }
            if starts("<![CDATA[") {
                at += 9
                let start = at
                guard skip(past: "]]>") else { return nil }
                open[open.count - 1].element.text += String(decoding: text[start..<at - 3], as: UTF8.self)
                continue
            }
            if starts("<?") { guard skip(past: "?>") else { return nil }; continue }
            // No packet has a document type, whose entities could make it endless.
            if starts("<!") { return nil }
            if starts("</") {
                at += 2
                let tag = name()
                skipSpace()
                guard at < text.count, text[at] == UInt8(ascii: ">"), open.count > 1, open.removeLast().tag == tag else { return nil }
                at += 1
                continue
            }
            at += 1
            let tag = name()
            guard !tag.isEmpty else { return nil }
            var written: [(String, String)] = [], spaces = open[open.count - 1].spaces, isEmpty = false
            while true {
                skipSpace()
                guard at < text.count else { return nil }
                if text[at] == UInt8(ascii: ">") { at += 1; break }
                if starts("/>") { at += 2; isEmpty = true; break }
                let key = name()
                skipSpace()
                guard !key.isEmpty, at < text.count, text[at] == UInt8(ascii: "=") else { return nil }
                at += 1
                skipSpace()
                guard at < text.count, text[at] == UInt8(ascii: "\"") || text[at] == UInt8(ascii: "'") else { return nil }
                let mark = text[at], start = at + 1
                at = start
                while at < text.count, text[at] != mark { at += 1 }
                guard at < text.count else { return nil }
                let value = unescaped(text[start..<at])
                at += 1
                if key == "xmlns" { spaces[""] = value } else if key.hasPrefix("xmlns:") { spaces[String(key.dropFirst(6))] = value }
                else { written.append((key, value)) }
            }
            let own = split(tag)
            guard let namespace = spaces[own.prefix] ?? (own.prefix.isEmpty ? "" : nil) else { return nil }
            let element = Element(namespace, own.prefix, own.name)
            for (key, value) in written {
                let parts = split(key)
                guard let namespace = parts.prefix.isEmpty ? "" : spaces[parts.prefix] else { return nil }
                element.attributes.append((namespace, parts.prefix, parts.name, value))
            }
            open[open.count - 1].element.children.append(element)
            if !isEmpty {
                guard open.count < deepest else { return nil }
                open.append((element, tag, spaces))
            }
        }
        return open.count == 1 ? root : nil
    }

    private static func unescaped(_ bytes: ArraySlice<UInt8>) -> String {
        let text = String(decoding: bytes, as: UTF8.self)
        guard text.contains("&") else { return text }
        var result = "", rest = Substring(text)
        while let start = rest.firstIndex(of: "&") {
            result += rest[..<start]
            rest = rest[start...]
            guard let end = rest.firstIndex(of: ";") else { break }
            let name = rest[rest.index(after: rest.startIndex)..<end]
            let named = ["amp": "&", "lt": "<", "gt": ">", "quot": "\"", "apos": "'"][String(name)]
            let numbered = name.hasPrefix("#x") ? UInt32(name.dropFirst(2), radix: 16) : name.hasPrefix("#") ? UInt32(name.dropFirst()) : nil
            result += named ?? numbered.flatMap(Unicode.Scalar.init).map { String(Character($0)) } ?? String(rest[...end])
            rest = rest[rest.index(after: end)...]
        }
        return result + rest
    }

    /// Metadata from a packet; nil when it can't be read or has none.
    public static func read(_ packet: [UInt8]) -> MetadataTree? {
        // What is around the packet, padding included, isn't XML that has to be read.
        func place(_ word: String, _ from: Int = 0) -> Int? {
            let word = Array(word.utf8)
            guard packet.count >= word.count + from else { return nil }
            return (from...packet.count - word.count).first { packet[$0] == word[0] && packet[$0..<$0 + word.count].elementsEqual(word) }
        }
        guard let start = place("<") else { return nil }
        let end = place("</x:xmpmeta>", start).map { $0 + 12 } ?? packet.count
        guard let root = elements(Array(packet[start..<end])) else { return nil }
        func find(_ element: Element) -> Element? { element.isRDF("RDF") ? element : element.children.lazy.compactMap(find).first }
        guard let content = find(root) else { return nil }
        var tree = MetadataTree()
        for description in content.children where description.isRDF("Description") {
            for tag in fields(of: description) { tree.put(tag) }
        }
        guard !tree.tags.isEmpty else { return nil }
        // QUIRK: a tag says that there was a packet; it isn't written. Observed on macOS 27.0; the public test pins it.
        tree.put(MetadataTag(namespace: MetadataTree.knownNamespaces["iio"]!, prefix: "iio", name: "hasXMP", text: "True"))
        return tree
    }

    /// The attributes and the elements of a description or a structure.
    private static func fields(of element: Element) -> [MetadataTag] {
        element.attributes.filter { ![MetadataTree.rdf, MetadataTree.xml, ""].contains($0.namespace) }
            .map { MetadataTag(namespace: $0.namespace, prefix: $0.prefix, name: $0.name, text: $0.value) }
            + element.children.filter { !$0.namespace.isEmpty }.map { tag($0, named: $0.name, namespace: $0.namespace, prefix: $0.prefix) }
    }

    private static func tag(_ element: Element, named name: String, namespace: String, prefix: String) -> MetadataTag {
        var tag: MetadataTag
        if let list = element.children.first(where: { $0.isRDF("Bag") || $0.isRDF("Seq") || $0.isRDF("Alt") }) {
            var children = list.children.filter { $0.isRDF("li") }.enumerated()
                .map { self.tag($1, named: "[\($0)]", namespace: namespace, prefix: prefix) }
            var kind: MetadataKind = list.name == "Bag" ? .unorderedList : list.name == "Seq" ? .orderedList : .alternatives
            if kind == .alternatives, !children.isEmpty, children.allSatisfy({ $0.language != nil }) {
                kind = .alternativeText
                for index in children.indices { children[index].setLanguage(children[index].language!) }
            }
            tag = MetadataTag(namespace: namespace, prefix: prefix, name: name, kind: kind, children: children)
        } else if let inner = element.children.first(where: { $0.isRDF("Description") }) {
            tag = structure(fields(of: inner), name, namespace, prefix)
        } else if element.attribute(MetadataTree.rdf, "parseType") == "Resource" || !element.children.isEmpty {
            tag = structure(fields(of: element), name, namespace, prefix)
        } else if let link = element.attribute(MetadataTree.rdf, "resource") {
            tag = MetadataTag(namespace: namespace, prefix: prefix, name: name, text: link)
        } else {
            let fields = fields(of: element)
            tag = fields.isEmpty ? MetadataTag(namespace: namespace, prefix: prefix, name: name, text: element.text) : structure(fields, name, namespace, prefix)
        }
        if let language = element.attribute(MetadataTree.xml, "lang") {
            tag.qualifiers = [MetadataTag(namespace: MetadataTree.xml, prefix: "xml", name: "lang", text: language)]
        }
        return tag
    }

    /// Fields as a structure, unless one is a value of which the others only say something.
    private static func structure(_ fields: [MetadataTag], _ name: String, _ namespace: String, _ prefix: String) -> MetadataTag {
        guard var value = fields.first(where: { $0.namespace == MetadataTree.rdf && $0.name == "value" }) else {
            return MetadataTag(namespace: namespace, prefix: prefix, name: name, kind: .structure, children: fields)
        }
        (value.namespace, value.prefix, value.name) = (namespace, prefix, name)
        value.qualifiers = fields.filter { $0.namespace != MetadataTree.rdf }
        return value
    }
}
