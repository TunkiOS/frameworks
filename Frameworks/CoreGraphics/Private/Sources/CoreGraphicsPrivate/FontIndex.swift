import Foundation

/// Finds the machine's fonts by name. Their files are looked through once, and only their names are read.
public final class FontIndex: Sendable {
    private struct Entry: Sendable {
        var path: String, face: Int
        var variations: [UInt32: Double] = [:]
        /// How far it is from its family's regular font.
        var distance: Int
    }

    private let exact: [String: Entry]
    private let families: [String: Entry]

    /// The fonts in the folders the system keeps them in.
    public static let shared = FontIndex(folders: ["/System/Library/Fonts", "/Library/Fonts", NSHomeDirectory() + "/Library/Fonts",
                                                   "/usr/share/fonts", "/usr/local/share/fonts"])

    /// Reads the names of the fonts in some folders and those in them. Of fonts with one name, the first is found.
    public init(folders: [String]) {
        var postScript: [String: Entry] = [:], full: [String: Entry] = [:], families: [String: Entry] = [:]
        func add(_ entry: Entry, _ name: String?, to names: inout [String: Entry]) {
            if let name = name?.lowercased(), names[name] == nil { names[name] = entry }
        }
        for path in folders.flatMap(Self.files) {
            guard let data = try? Data(contentsOf: URL(fileURLWithPath: path), options: .mappedIfSafe) else { continue }
            for face in 0 ..< FontTableDirectory.faceCount(data) {
                guard let tables = FontTableDirectory(data, face: face) else { continue }
                let entry = Entry(path: path, face: face, distance: Self.distance(tables))
                let name = tables.name(6), family = tables.family
                add(entry, name, to: &postScript)
                add(entry, tables.name(4), to: &full)
                if let family { add(entry, tables.style.map { family + " " + $0 }, to: &full) }
                for family in Set([family, tables.name(1)].compactMap { $0?.lowercased() }) where entry.distance < families[family]?.distance ?? .max { families[family] = entry }
                for instance in tables.instances {
                    var named = entry
                    named.variations = instance.values
                    add(named, instance.postScriptName ?? name.map { FontTableDirectory.instanceName($0, instance.style) }, to: &postScript)
                    if let family { add(named, family + " " + instance.style, to: &full) }
                }
            }
        }
        exact = postScript.merging(full) { first, _ in first }
        self.families = families
    }

    /// The font of a PostScript name or a full one, or a family's regular font; nil without one. Capitals don't matter.
    public func font(named name: String) -> GraphicsFont? {
        let name = name.lowercased()
        guard let entry = exact[name] ?? families[name], let data = try? Data(contentsOf: URL(fileURLWithPath: entry.path), options: .mappedIfSafe) else { return nil }
        return GraphicsFont(data: data, face: entry.face, variations: entry.variations)
    }

    private static func files(_ folder: String) -> [String] {
        guard let names = FileManager.default.enumerator(atPath: folder) else { return [] }
        return names.compactMap { $0 as? String }.filter { name in
            [".ttf", ".otf", ".ttc", ".otc"].contains { name.lowercased().hasSuffix($0) }
        }.sorted().map { folder + "/" + $0 }
    }

    private static func distance(_ tables: FontTableDirectory) -> Int {
        guard let table = tables.bytes("OS/2"), let weight = table.u16(4), let width = table.u16(6) else { return 0 }
        let isSlanted = (table.u16(62) ?? 0) & 0x201 != 0
        return abs(weight - 400) + abs(width - 5) * 1000 + (isSlanted ? 10000 : 0)
    }
}
