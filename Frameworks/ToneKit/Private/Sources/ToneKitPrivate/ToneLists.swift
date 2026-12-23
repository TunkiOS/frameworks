/// A tone to pick.
public struct PickedTone: Equatable, Sendable {
    public var identifier: String, name: String
    public init(_ identifier: String, _ name: String) { (self.identifier, self.name) = (identifier, name) }
}

/// The names of files in the folders of tones.
public struct ToneFiles: Sendable {
    public var ringtones: [String], newAlerts: [String], modernAlerts: [String], classicAlerts: [String]
    public init(ringtones: [String] = [], newAlerts: [String] = [], modernAlerts: [String] = [], classicAlerts: [String] = []) {
        (self.ringtones, self.newAlerts, self.modernAlerts, self.classicAlerts) = (ringtones, newAlerts, modernAlerts, classicAlerts)
    }
}

/// The tones that are offered for a type of alert, each list by name.
///
/// QUIRK: which types get ringtones, and which alerts count as classics, is as Apple's picker has it on macOS 27.0; `ToneListTests`
/// pins it.
public struct ToneLists: Equatable, Sendable {
    public var main: [PickedTone] = [], classic: [PickedTone] = []

    private static let newer = "-EncoreInfinitum"
    private static let types = 1..<30, ringingTypes = [1, 13, 14, 28], appNotification = 17
    /// Alerts that are only known by what they are for.
    private static let identifiers = [
        "Swoosh": "Sent Mail", "Tweet": "Sent Tweet", "Swish": "Sharing Post", "Chord": "Calendar Alert", "Pulse": "Air Drop Invitation",
        "Ding": "New Mail", "Tri-Tone": "Tri-tone",
    ]
    /// The older alerts that still are in the main list.
    private static let kept = ["Chord", "Note"]

    /// No tones.
    public init() {}
    public init(type: Int, files: ToneFiles) {
        guard Self.types.contains(type) else { return }
        if Self.ringingTypes.contains(type) {
            let names = Self.stems(files.ringtones), new = names.filter { $0.hasSuffix(Self.newer) }.map(Self.short)
            main = new.sorted().map { PickedTone("system:" + $0, $0) }
            classic = names.filter { !$0.hasSuffix(Self.newer) && !new.contains($0) }.sorted().map { PickedTone("system:" + $0, $0) }
            return
        }
        let new = Self.stems(files.newAlerts).filter { $0.hasSuffix(Self.newer) }.map(Self.short), old = Self.stems(files.modernAlerts + files.classicAlerts)
        main = Self.alerts(new + old.filter(Self.kept.contains))
        classic = Self.alerts(old.filter { !Self.kept.contains($0) && !new.contains($0) })
        // The former tone of apps stays at hand for them.
        if type == Self.appNotification, let place = classic.firstIndex(where: { $0.name == "Tri-tone" }) { main.insert(classic.remove(at: place), at: 0) }
    }

    private static func stems(_ files: [String]) -> [String] {
        files.filter { $0.hasSuffix(".m4r") || $0.hasSuffix(".caf") }.map { String($0.dropLast(4)) }
    }
    private static func short(_ name: String) -> String { String(name.dropLast(newer.count)) }
    private static func alerts(_ files: [String]) -> [PickedTone] {
        files.map { PickedTone("texttone:" + (identifiers[$0] ?? $0), $0 == "Tri-Tone" ? "Tri-tone" : $0) }.sorted { $0.name < $1.name }
    }
}
