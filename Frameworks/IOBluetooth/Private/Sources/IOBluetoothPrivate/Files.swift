/// What IOBluetooth does with the names of files that devices send.
public enum Files {
    /// Whether a name ends as those of cards, calendars and messages do. The case matters.
    public static func isPersonalInformation(_ name: String) -> Bool {
        guard let dot = name.lastIndex(of: ".") else { return false }
        return ["vcf", "vcard", "vcs", "vcal", "vmsg"].contains(String(name[name.index(after: dot)...]))
    }

    /// The name, or the first with a number after its base that isn't taken: "a#1.txt".
    public static func unique(_ name: String, isTaken: (String) -> Bool) -> String {
        guard isTaken(name) else { return name }
        let dot = name.lastIndex(of: ".") ?? name.endIndex
        var number = 1
        while true {
            let next = "\(name[..<dot])#\(number)\(name[dot...])"
            if !isTaken(next) { return next }
            number += 1
        }
    }
}
