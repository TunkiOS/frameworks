/// What a tone picker shows, and what is picked.
public struct ToneChoice: Sendable {
    public static let none = "<none>"

    /// A line of the picker.
    @frozen public enum Row: Equatable, Sendable {
        case heading(String)
        case tone(PickedTone, title: String)
        case classics([Row])
        case separator
    }
    /// Where a row is, and where in the classics.
    public struct Place: Equatable, Sendable {
        public var row: Int, classic: Int?
        public init(row: Int, classic: Int? = nil) { (self.row, self.classic) = (row, classic) }
    }

    private let lists: ToneLists
    private let usualTone: String?
    /// The name of a tone, or nil if there is no such tone.
    private let name: @Sendable (String) -> String?
    private var ownDefault: String?
    private var picked = Picked.usual

    public private(set) var topic: String?
    public var showsDefault = false { didSet { layoutChanged() } }
    public var showsNone: Bool { didSet { layoutChanged() } }
    public var noneAtTop = false { didSet { layoutChanged() } }

    public init(lists: ToneLists, usualTone: String?, name: @escaping @Sendable (String) -> String?) {
        (self.lists, self.usualTone, self.name) = (lists, usualTone, name)
        showsNone = lists != ToneLists()
        if showsNone { picked = .tone(Self.none) }
    }

    public var defaultTone: String? {
        get { ownDefault ?? usualTone }
        set { ownDefault = newValue }
    }

    /// What is picked. The default and nothing are both nil to a program, and look different.
    private enum Picked: Equatable, Sendable { case tone(String), usual, nothing }

    /// The picked tone. Nil stands for the default.
    public var selection: String? { if case .tone(let identifier) = picked { identifier } else { nil } }

    /// Picks a tone for the program. Says whether another one than that was picked, which the program should hear.
    ///
    /// QUIRK: the default gives nil, unless it has a group of its own. A tone that isn't offered gives silence, if that is offered and the
    /// default has no group, and nil otherwise. Turning a part of the picker on or off while silence is picked picks the default. As
    /// Apple's on macOS 27.0; `ToneChoiceTests` pins it.
    @discardableResult
    public mutating func select(_ identifier: String?) -> Bool {
        if identifier == nil || identifier == defaultTone && !showsDefault {
            picked = .usual
        } else if let identifier, place(of: identifier) != nil {
            picked = .tone(identifier)
        } else {
            picked = showsDefault ? .usual : showsNone ? .tone(Self.none) : .nothing
        }
        return identifier != nil && selection != identifier
    }
    /// A person picked a row.
    public mutating func pick(_ identifier: String) { picked = .tone(identifier) }
    private mutating func layoutChanged() { if picked == .tone(Self.none) { picked = .usual } }

    public var rows: [Row] {
        let usual = defaultTone.flatMap { identifier in (lists.main + lists.classic).first { $0.name == name(identifier) } }
        func rows(_ tones: [PickedTone]) -> [Row] {
            // The default comes first in its list, unless it has a group of its own.
            guard !showsDefault, let usual, tones.contains(usual) else { return tones.map { .tone($0, title: $0.name) } }
            return [.tone(usual, title: usual.name + " (Default)")] + tones.filter { $0 != usual }.map { .tone($0, title: $0.name) }
        }
        var all: [Row] = []
        if showsDefault, let usual { all += [.heading("Default"), .tone(usual, title: usual.name), .separator] }
        all += rows(lists.main)
        if !lists.classic.isEmpty { all.append(.classics(rows(lists.classic))) }
        guard showsNone else { return all }
        let silence = Row.tone(PickedTone(Self.none, "None"), title: "None")
        return noneAtTop ? [silence, .separator] + all : all + [.separator, silence]
    }

    /// The row to mark.
    public var selectedPlace: Place? {
        switch picked {
        case .tone(let identifier): place(of: identifier)
        case .usual: defaultTone.flatMap(place)
        case .nothing: nil
        }
    }

    private func place(of identifier: String) -> Place? {
        let wanted = identifier == Self.none ? "None" : name(identifier)
        guard let wanted else { return nil }
        func isWanted(_ row: Row) -> Bool {
            guard case .tone(let tone, _) = row else { return false }
            return tone.identifier == identifier || identifier != Self.none && tone.identifier != Self.none && tone.name == wanted
        }
        for (index, row) in rows.enumerated() {
            if isWanted(row) { return Place(row: index) }
            if case .classics(let classics) = row, let classic = classics.firstIndex(where: isWanted) { return Place(row: index, classic: classic) }
        }
        return nil
    }
}
