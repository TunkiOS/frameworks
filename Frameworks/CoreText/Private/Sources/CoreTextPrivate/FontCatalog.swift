private import CFontConfig
private import FontConfig
import Foundation

/// The fonts there are: the machine's, which FontConfig finds, and those the program registers.
public final class FontCatalog: Sendable {
    /// The fonts of this machine and program.
    public static let shared = FontCatalog()

    /// A font there is, without its file being opened.
    public struct Entry: Hashable, Sendable {
        /// Its PostScript name.
        public var name: String
        /// The names of its family and its style, and the two together.
        public var family: String, style: String, fullName: String
        /// How it differs from others of its family.
        public var traits: FontTraits
        /// Where it is.
        public var location: Typeface.Location

        /// Whether it is kept from lists of fonts, as the system's own are.
        public var isHidden: Bool { name.hasPrefix(".") || family.hasPrefix(".") }
    }

    /// Why a file couldn't be registered or unregistered.
    public enum RegistrationError: Error { case fileNotFound, unrecognizedFormat, alreadyRegistered, notRegistered }

    private struct State {
        var listed: [Entry]?
        var byName: [String: Int] = [:]
        var disabled: Set<String> = []
        var registered: [String] = []
        /// Fonts registered that are in no file.
        var added: [Entry] = []
        /// The numbers of each family's fonts in the list.
        var families: [String: [Int]] = [:]
    }

    private let state = Guarded(State())
    /// The fonts found so far that stand in for others.
    let foundFallbacks = Guarded<[FallbackKey: Typeface?]>([:])

    /// Fonts of the system that are in none of the folders FontConfig looks in.
    private static let otherFiles = ["/System/Library/PrivateFrameworks/FontServices.framework/Resources/Reserved/PingFangUI.ttc"]

    // MARK: Listing

    /// Every font, one for each PostScript name.
    public var entries: [Entry] { state { list(&$0) } }

    private func list(_ state: inout State) -> [Entry] {
        if let listed = state.listed { return listed }
        let keys: [Pattern.Key] = [.family, .familyLanguage, .style, .styleLanguage, .fullName, .fullNameLanguage, .postScriptName, .file, .index, .weight, .slant, .width, .spacing]
        // Both a file's whole variable font and its named places are listed; the tables say where those are.
        var entries: [Entry] = [], byName: [String: Int] = [:]
        let found = FontConfiguration.current.fonts(keys: keys).compactMap(FontCatalog.entry) + FontCatalog.otherFiles.flatMap(FontCatalog.entries(inFile:))
        for entry in found.sorted(by: { $0.name < $1.name }) where byName[entry.name.lowercased()] == nil {
            byName[entry.name.lowercased()] = entries.count
            entries.append(entry)
        }
        for entry in state.added where byName[entry.name.lowercased()] == nil {
            byName[entry.name.lowercased()] = entries.count
            entries.append(entry)
        }
        // A font's own name finds it before another's full name does.
        for (index, entry) in entries.enumerated() {
            for name in [entry.fullName, "\(entry.family) \(entry.style)"].map({ $0.lowercased() }) where byName[name] == nil { byName[name] = index }
        }
        (state.listed, state.byName, state.families) = (entries, byName, Dictionary(grouping: entries.indices) { entries[$0].family })
        return entries
    }

    /// The fonts of a file, with a variable one's at each place it names.
    private static func entries(inFile path: String) -> [Entry] {
        guard let file = FontFile(path: path) else { return [] }
        return (0 ..< file.faceCount).flatMap { index -> [Entry] in
            guard let plain = FontTables(file: file, face: index, variations: [:]) else { return [] }
            let places = plain.instances.isEmpty ? [plain] : plain.instances.map { plain.at($0.location) }
            return places.compactMap { tables in
                // The place of the file's own defaults is beside the weight it is nearest.
                guard let name = tables.variedPostScriptName, !name.hasSuffix("-Default") else { return nil }
                return Entry(name: name, family: tables.family ?? name, style: tables.style ?? "Regular", fullName: tables.fullName ?? name, traits: tables.traits(ofSystemFont: true),
                             location: .init(.file(path), index: index, variations: tables.variations))
            }
        }
    }

    /// The font of a name, without its file being opened.
    func entry(named name: String) -> Entry? {
        state { state in
            let entries = list(&state)
            return state.byName[name.lowercased()].map { entries[$0] }
        }
    }

    /// The fonts of a family, hidden or not.
    func entries(ofFamily family: String) -> [Entry] {
        state { state in
            let entries = list(&state)
            return state.families[family]?.map { entries[$0] } ?? []
        }
    }

    /// The names of the fonts FontConfig knows to have some characters.
    static func names(having characters: [Unicode.Scalar]) -> Set<String> {
        let pattern = Pattern()
        pattern.withUnsafePointer { pointer in
            guard let set = FcCharSetCreate() else { return }
            for scalar in characters { FcCharSetAddChar(set, scalar.value) }
            FcPatternAddCharSet(pointer, FC_CHARSET, set)
            FcCharSetDestroy(set)
        }
        return Set(FontConfiguration.current.fonts(matching: pattern, keys: [.postScriptName]).compactMap(\.postScriptName))
    }

    /// Forgets what was found among the fonts there were.
    private func changed(_ state: inout State) {
        state.listed = nil
        foundFallbacks { $0 = [:] }
    }

    private static func entry(_ pattern: Pattern) -> Entry? {
        guard var name = pattern.postScriptName, let path = pattern.file else { return nil }
        /// A name in English, which may be after others.
        func english(_ key: Pattern.Key, _ language: Pattern.Key) -> String? {
            // One of no language is what a font has in place of English.
            let languages = pattern.strings(for: language)
            return (languages.firstIndex(of: "en") ?? languages.firstIndex(of: "und")).flatMap { pattern.string(for: key, at: Int32($0)) } ?? pattern.string(for: key)
        }
        let family = english(.family, .familyLanguage) ?? name, index = Int(pattern.index ?? 0), instance = index >> 16
        var style = english(.style, .styleLanguage) ?? "Regular", fullName = english(.fullName, .fullNameLanguage) ?? "\(family) \(style)"
        var location = Typeface.Location(.file(path), index: index & 0xFFFF)
        func number(_ key: Pattern.Key) -> Double? { pattern.double(for: key) ?? pattern.integer(for: key).map(Double.init) }
        var traits = FontTraits(weight: FontTraits.weight(class: number(.weight).map(FontCatalog.weightClass) ?? 400, ofSystemFont: location.isOfSystem),
                                width: (FontTraits.width(class: FontTraits.widthClass(percent: number(.width) ?? 100)) * 10).rounded() / 10,
                                slant: (number(.slant) ?? 0) > 0 ? FontTraits.italicSlant : 0)
        if traits.slant > 0 { traits.symbolic |= FontTraits.italic }
        if traits.weight >= FontTraits.boldWeight { traits.symbolic |= FontTraits.bold }
        if traits.width >= FontTraits.expandedWidth { traits.symbolic |= FontTraits.expanded }
        if traits.width <= -FontTraits.expandedWidth { traits.symbolic |= FontTraits.condensed }
        if (number(.spacing) ?? 0) >= 90 { traits.symbolic |= FontTraits.monoSpace }
        if instance > 0 {
            guard let plain = Typeface.open(location)?.tables, instance <= plain.instances.count else { return nil }
            let tables = plain.at(plain.instances[instance - 1].location)
            // The place that is the default is the font's own.
            guard tables.isVaried, let varied = tables.variedPostScriptName else { return nil }
            (name, style, fullName, location.variations) = (varied, tables.style ?? style, tables.fullName ?? varied, tables.variations)
        } else if pattern.isVariable == true {
            // Listed for its axes; its default is listed too.
            return nil
        }
        if location.isOfSystem { traits = KnownFonts.traits(traits, ofFont: name, family: family) }
        return Entry(name: name, family: family, style: style, fullName: fullName, traits: traits, location: location)
    }

    /// The OS/2 class of one of FontConfig's weights.
    private static func weightClass(_ weight: Double) -> Double {
        let points: [(Double, Double)] = [(0, 100), (40, 200), (50, 300), (80, 400), (100, 500), (180, 600), (200, 700), (205, 800), (210, 900), (215, 1000)]
        for (low, high) in zip(points, points.dropFirst()) where weight <= high.0 {
            return low.1 + (high.1 - low.1) * max(weight - low.0, 0) / (high.0 - low.0)
        }
        return 1000
    }

    /// The languages a font has the letters of, in order.
    public func languages(of face: Typeface) -> [String] {
        guard let path = face.location.path else { return [] }
        let wanted = Pattern()
        wanted.setString(path, for: .file)
        return FontConfiguration.current.fonts(matching: wanted, keys: [.index, .languages]).first { Int($0.index ?? 0) & 0xFFFF == face.location.index }?
            .languages().sorted() ?? []
    }

    /// Whether a font found by asking may be used.
    public func isEnabled(_ name: String) -> Bool { state { !$0.disabled.contains(name) } }

    /// Lets a font be found by asking, or not.
    public func setEnabled(_ name: String, _ isEnabled: Bool) {
        state { state in
            if isEnabled { state.disabled.remove(name) } else { state.disabled.insert(name) }
        }
    }

    // MARK: Finding

    /// The font of a PostScript name, a full name, or a variable font's name with a place on its axes.
    public func typeface(named name: String) -> Typeface? {
        func known(_ name: String) -> Typeface? {
            state { state in
                let entries = list(&state)
                return state.byName[name.lowercased()].map { entries[$0].location }
            }.flatMap(Typeface.open)
        }
        if let face = known(name) { return face }
        for index in name.indices.reversed() where name[index] == "_" && index > name.startIndex {
            guard let base = known(String(name[..<index])), let place = base.tables.location(named: String(name[name.index(after: index)...])) else { continue }
            return base.varied(place)
        }
        return nil
    }

    /// The fonts a request is for, but for those disabled and the system's own.
    public func matches(_ request: FontRequest, ignoringTraits: Bool = false) -> [Entry] {
        if let name = request.name, name.contains("_"), state({ _ = list(&$0); return $0.byName[name.lowercased()] }) == nil, let face = typeface(named: name) {
            return [FontCatalog.entry(face)]
        }
        let entries = entries, disabled = state { $0.disabled }
        let own = entries.filter { !disabled.contains($0.name) && (!$0.isHidden || request.name?.hasPrefix(".") == true || request.family?.hasPrefix(".") == true) }
        // A font that has just the name comes before a family of that name.
        if let name = request.name, case let exact = own.filter({ $0.name == name }), !exact.isEmpty {
            return exact.filter { request.matches($0, ignoringTraits: ignoringTraits) }
        }
        return FontCatalog.ordered(own.filter { request.matches($0, ignoringTraits: ignoringTraits) })
    }

    /// Fonts with each family's together, the plainest first.
    static func ordered(_ entries: [Entry]) -> [Entry] {
        // QUIRK: a family's regular fonts are first, then the others from light to heavy, and those of other widths
        // last; upright ones are before slanted. Observed on macOS 27.0.1 with Helvetica Neue, Avenir Next and Gill
        // Sans; checkCollections pins it.
        var families: [String: Int] = [:]
        for entry in entries where families[entry.family] == nil { families[entry.family] = families.count }
        func key(_ index: Int) -> (Int, Int, Double, Double, Int) {
            let entry = entries[index], traits = entry.traits
            return (families[entry.family]!, traits.width != 0 ? 2 : traits.weight != 0 ? 1 : 0, traits.weight, abs(traits.slant), index)
        }
        return entries.indices.sorted { key($0) < key($1) }.map { entries[$0] }
    }

    /// An open face, as the list would have it.
    public static func entry(_ face: Typeface) -> Entry {
        Entry(name: face.name, family: face.family, style: face.style, fullName: face.fullName, traits: face.traits, location: face.location)
    }

    /// The font most like some traits: first as wide, then as slanted, then as heavy.
    public static func best(_ entries: [Entry], like traits: FontTraits) -> Entry? {
        func distance(_ entry: Entry) -> Double {
            abs(entry.traits.width - traits.width) * 40 + ((entry.traits.slant > 0) != (traits.slant > 0) ? 3 : 0) + abs(entry.traits.weight - traits.weight) * 2
                + ((entry.traits.symbolic ^ traits.symbolic) & FontTraits.monoSpace != 0 ? 0.5 : 0) + (entry.location.variations.isEmpty ? 0 : 0.01)
        }
        return entries.enumerated().min { (distance($0.element), $0.offset) < (distance($1.element), $1.offset) }?.element
    }

    /// The font a request is best answered with. Traits none has are let go, unless they must be had.
    public func best(_ request: FontRequest, needsTraits: Bool = false) -> Entry? {
        let found = matches(request)
        return FontCatalog.best(found.isEmpty && !needsTraits ? matches(request, ignoringTraits: true) : found, like: request.traits)
    }

    /// The face of a family with some of the traits of another and some changed; nil where none has them.
    public func face(ofFamily family: String, like traits: FontTraits, setting value: UInt32 = 0, in mask: UInt32 = 0) -> Entry? {
        let faceMask = mask & FontTraits.faceBits, wanted = (traits.symbolic & ~faceMask | value & faceMask) & FontTraits.faceBits
        var traits = traits
        let changed = (traits.symbolic ^ wanted) & faceMask
        if changed & FontTraits.bold != 0 { traits.weight = wanted & FontTraits.bold != 0 ? 0.4 : 0 }
        if changed & FontTraits.italic != 0 { traits.slant = wanted & FontTraits.italic != 0 ? FontTraits.italicSlant : 0 }
        if changed & (FontTraits.condensed | FontTraits.expanded) != 0 {
            traits.width = wanted & FontTraits.condensed != 0 ? -FontTraits.expandedWidth : wanted & FontTraits.expanded != 0 ? FontTraits.expandedWidth : 0
        }
        traits.symbolic = wanted
        let faces = matches(FontRequest(family: family)).filter { ($0.traits.symbolic ^ wanted) & changed == 0 }
        return FontCatalog.best(faces, like: traits)
    }

    // MARK: Standing in

    /// The font used where the one asked for isn't there.
    public var defaultTypeface: Typeface? { face(for: ["Helvetica", "LiberationSans", "Arimo-Regular", "NimbusSans-Regular", "DejaVuSans"], generic: "sans-serif") }
    /// The font whose letters are all as wide, for user interfaces.
    public var monospacedTypeface: Typeface? { face(for: ["Menlo-Regular", "LiberationMono", "DejaVuSansMono"], generic: "monospace") }
    /// The font of user interfaces.
    public var systemTypeface: Typeface? { face(for: [".SFNS-Regular", ".SFUI-Regular", "Inter-Regular"], generic: nil) ?? defaultTypeface }

    private func face(for names: [String], generic: String?) -> Typeface? {
        for name in names { if let face = typeface(named: name) { return face } }
        guard let generic else { return nil }
        let pattern = Pattern()
        pattern.family = generic
        return FontCatalog.match(pattern) ?? entries.lazy.filter { !$0.isHidden }.compactMap { Typeface.open($0.location) }.first
    }

    private static func match(_ pattern: Pattern) -> Typeface? {
        let configuration = FontConfiguration.current
        _ = configuration.substitute(pattern: pattern, kind: FcMatchPattern)
        pattern.defaultSubstitutions()
        return configuration.match(pattern).flatMap(typeface)
    }

    /// The face of a font FontConfig has prepared for use.
    private static func typeface(_ pattern: Pattern) -> Typeface? {
        guard let path = pattern.file else { return nil }
        var place: [UInt32: Double] = [:]
        for axis in pattern.string(for: "fontvariations")?.split(separator: ",") ?? [] {
            let parts = axis.split(separator: "=")
            if parts.count == 2, let value = Double(parts[1]) { place[FontFile.tag(String(parts[0]))] = value }
        }
        return Typeface.open(.init(.file(path), index: Int(pattern.index ?? 0) & 0xFFFF, variations: place))
    }

    // MARK: Registering

    /// The files the program has registered, in order.
    public var registeredPaths: [String] { state { $0.registered } }

    /// Adds a font file's fonts to those there are.
    public func register(path: String) throws(RegistrationError) {
        guard FileManager.default.isReadableFile(atPath: path) else { throw .fileNotFound }
        guard !registeredPaths.contains(path) else { throw .alreadyRegistered }
        Typeface.forget(path: path)
        guard !Typeface.faces(.file(path)).isEmpty else { throw .unrecognizedFormat }
        state { state in
            state.registered.append(path)
            FontConfiguration.current.addApplicationFont(file: path)
            changed(&state)
        }
    }

    /// Adds a font that is in memory. One that is there already may be added again.
    public func register(_ face: Typeface) {
        let entry = FontCatalog.entry(face)
        state { state in
            if !state.added.contains(entry) { state.added.append(entry) }
            changed(&state)
        }
    }

    /// Takes a font that was added away.
    public func unregister(_ face: Typeface) throws(RegistrationError) {
        let wasThere = state { state -> Bool in
            guard let index = state.added.firstIndex(where: { $0.name == face.name }) else { return false }
            state.added.remove(at: index)
            changed(&state)
            return true
        }
        if !wasThere { throw .notRegistered }
    }

    /// Takes a registered file's fonts away.
    public func unregister(path: String) throws(RegistrationError) {
        let wasThere = state { state -> Bool in
            guard let index = state.registered.firstIndex(of: path) else { return false }
            state.registered.remove(at: index)
            // FontConfig takes away all of a program's fonts or none.
            FontConfiguration.current.removeApplicationFonts()
            for path in state.registered { FontConfiguration.current.addApplicationFont(file: path) }
            changed(&state)
            return true
        }
        if !wasThere { throw .notRegistered }
    }
}

private extension Pattern.Key {
    /// The languages of a font's names, in the order the names are.
    static let familyLanguage = Pattern.Key(rawValue: "familylang"), styleLanguage = Pattern.Key(rawValue: "stylelang"), fullNameLanguage = Pattern.Key(rawValue: "fullnamelang")
}
