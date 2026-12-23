import Foundation

/// Finds the files and names of tones in a folder, which has the ringtones in "Ringtones" and the shorter alerts in "AlertTones".
///
/// QUIRK: which folder and which spelling a tone is found under, what a name stands for, and what comes back for unknown tones are as
/// Apple's TLToneManager does it on macOS 27.0; `ToneCatalogTests` and Tests/main.swift pin it.
public struct ToneCatalog: Sendable {
    /// The newer recordings have this after their name.
    private static let newer = "-EncoreInfinitum"
    private static let usual = "Reflection"
    /// Alerts that are named after what they are for, and the files they stand for. A file that is here isn't found by its own name.
    private static let aliases = [
        "Sent Mail": "Swoosh", "Sent Tweet": "Tweet", "Sharing Post": "Swish", "Photos Sharing Post": nil, "Calendar Alert": "Chord",
        "Reminder Alert": "Chord", "Air Drop Invitation": "Pulse", "New Mail": "Ding", "Tri-tone": "Tri-Tone",
    ]

    private let folder: String
    private let exists: @Sendable (String) -> Bool

    public init(folder: String, exists: @escaping @Sendable (String) -> Bool = { FileManager.default.fileExists(atPath: $0) }) {
        (self.folder, self.exists) = (folder, exists)
    }

    /// What an identifier stands for.
    public struct Tone: Equatable, Sendable {
        public var isValid: Bool, name: String? = nil, path: String? = nil
    }

    public func tone(_ identifier: String?) -> Tone {
        guard let identifier, !identifier.isEmpty else { return Tone(isValid: false) }
        switch identifier {
        case "<default>": return Tone(isValid: true, name: Self.usual, path: usualPath)
        case AlertKinds.none: return Tone(isValid: true, name: "None", path: usualPath)
        default: break
        }
        if let name = rest(of: identifier, after: "system:") { return ringtone(name) }
        if let name = rest(of: identifier, after: "texttone:") { return alert(name) }
        if identifier.hasPrefix("itunes:") { return Tone(isValid: false, name: Self.usual, path: usualPath) }
        return Tone(isValid: false, name: identifier, path: identifier)
    }

    /// The names of the ringtones, the newer ones and then the older ones. One that has both is with the newer.
    public static func ringtones(files: [String]) -> (newer: [String], older: [String]) {
        let names = files.filter { $0.hasSuffix(".m4r") }.map { String($0.dropLast(4)) }
        let new = names.filter { $0.hasSuffix(newer) }.map { String($0.dropLast(newer.count)) }
        return (new.sorted(), names.filter { !$0.hasSuffix(newer) && !new.contains($0) }.sorted())
    }
    public var ringtones: (newer: [String], older: [String]) { Self.ringtones(files: (try? FileManager.default.contentsOfDirectory(atPath: folder + "/Ringtones")) ?? []) }

    private var usualPath: String { folder + "/Ringtones/" + Self.usual + Self.newer + ".m4r" }

    private func rest(of identifier: String, after prefix: String) -> String? { identifier.hasPrefix(prefix) ? String(identifier.dropFirst(prefix.count)) : nil }

    private func ringtone(_ name: String) -> Tone {
        // A name can't lead out of the folder.
        guard !name.isEmpty, !name.contains("/") else { return Tone(isValid: false, name: name.isEmpty ? Self.usual : nil, path: usualPath) }
        let paths = [name + Self.newer, name].map { folder + "/Ringtones/" + $0 + ".m4r" }
        let found = paths.first(where: exists)
        return Tone(isValid: found != nil, name: name, path: found ?? paths[1])
    }

    private func alert(_ name: String) -> Tone {
        let unknown = Tone(isValid: false, path: usualPath)
        guard !name.isEmpty, !name.contains("/") else { return unknown }
        // This one has a file of its own, and no name.
        if name == "Text-Message-Alert-In-Conversation" {
            let path = folder + "/AlertTones/ReceivedMessage.caf"
            return exists(path) ? Tone(isValid: true, path: path) : unknown
        }
        let file: String
        if let alias = Self.aliases[name] {
            guard let alias else { return Tone(isValid: true, path: usualPath) }
            file = alias
        } else if Self.aliases.values.contains(name) {
            return unknown
        } else {
            file = name
        }
        let paths = ["Modern/\(file).m4r", "Classic/\(file).m4r", "EncoreInfinitum/\(file)\(Self.newer).caf"].map { folder + "/AlertTones/" + $0 }
        // "Tri-tone" goes by its own spelling.
        return paths.first(where: exists).map { Tone(isValid: true, name: file == "Tri-Tone" ? name : file, path: $0) } ?? unknown
    }
}
