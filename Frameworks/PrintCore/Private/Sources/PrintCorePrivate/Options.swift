/// Print settings as the options of the lp command.
public enum JobOptions {
    /// The options in one line, sorted by name, each followed by a space.
    ///
    /// QUIRK: the names "AP_D_InputSlot" (empty) and "pserrorhandler-requested" (standard) are always there, and
    /// every setting is there under its own key with a mark for its kind. Observed on macOS 27.0 with
    /// PMPrintSettingsToOptions; pinned by "options of the usual settings". The system also adds a number for the
    /// printer's color device, which is left out here.
    public static func line(_ settings: SettingsModel, format: PageFormatModel? = nil) -> String {
        var options: [String: String] = ["AP_D_InputSlot": "", "pserrorhandler-requested": "standard"]
        for (key, value) in settings.ticket.values where key != Ticket.typeKey { add(value, key, &options) }
        let copies = (try? settings.copies()) ?? 1
        options["copies"] = String(copies)
        options["collate"] = copies > 1 && (try? settings.collate()) == true ? "True" : "False"
        if let duplex = try? settings.duplex() {
            options["sides"] = duplex == 2 ? "two-sided-long-edge" : duplex == 3 ? "two-sided-short-edge" : "one-sided"
        }
        if let format {
            if let paper = format.paper {
                options["media"] = paper.descriptionName ?? "Custom.\(fixed(paper.width))x\(fixed(paper.height))"
            }
            switch (try? format.orientation()).flatMap(Orientation.init(rawValue:)) {
            case .landscape: options["orientation-requested"] = "5"
            case .reversePortrait: options["orientation-requested"] = "6"
            case .reverseLandscape: options["orientation-requested"] = "4"
            default: break
            }
        }
        return options.sorted { Array($0.key.utf8).lexicographicallyPrecedes(Array($1.key.utf8)) }
            .map { "\($0.key)=\(quoted($0.value)) " }.joined()
    }

    private static func add(_ value: TicketValue, _ key: String, _ options: inout [String: String]) {
        switch value {
        case .integer(let number): options[key + "..n."] = String(number)
        case .real(let number):
            let whole = Int64(exactly: number)
            options[key + "..n."] = whole.map { String($0) } ?? String(number)
        case .flag(let flag): options[key + "..b."] = flag ? "True" : "False"
        case .text(let text): options[key] = text
        case .data(let bytes):
            let digits = Array("0123456789abcdef")
            options[key + "..D."] = String(bytes.flatMap { [digits[Int($0 >> 4)], digits[Int($0 & 15)]] })
        case .date: break
        case .list(let values):
            for (index, item) in values.enumerated() { add(item, "\(key)..a.\(index)", &options) }
        case .record(let values):
            for (name, item) in values { add(item, "\(key)..d.\(name)", &options) }
        }
    }

    /// A value with a space goes in single quotes, where a quote or backslash needs a backslash before it.
    private static func quoted(_ value: String) -> String {
        guard value.contains(where: \.isWhitespace) else { return value }
        var result = "'"
        for character in value {
            if character == "'" || character == "\\" { result.append("\\") }
            result.append(character)
        }
        return result + "'"
    }

    /// A length with two decimals.
    private static func fixed(_ value: Double) -> String {
        let hundredths = Int64(clamping: (value * 100).rounded())
        let rest = abs(hundredths % 100)
        return "\(hundredths < 0 ? "-" : "")\(abs(hundredths / 100)).\(rest < 10 ? "0" : "")\(rest)"
    }
}
