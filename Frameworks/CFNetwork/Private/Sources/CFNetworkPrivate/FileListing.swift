import Foundation

/// A line of the listing that an FTP server gives of a folder, which looks like that of `ls -l`.
public struct FileListing: Equatable, Sendable {
    /// Of the kinds that `dirent.h` numbers; 0 for others.
    public let type: Int
    public let mode: Int
    public let owner, group: String
    public let size: Int64
    public let date: Date
    public let name: String
    /// What a symbolic link points to, or nothing.
    public let link: String

    /// What a line says.
    @frozen public enum Line: Equatable, Sendable {
        case file(FileListing)
        /// Another kind of listing, of which nothing but the text is known.
        case text(String)
        /// The line describes no file.
        case nothing
    }

    /// The first line that says something, and how many bytes were read to know it: 0 if there is no whole line.
    ///
    /// QUIRK: lines that describe no file are passed over as long as others follow. Observed on macOS 27.0; TestListings pins it.
    public static func first(in bytes: some Collection<UInt8>, now: Date = Date(), zone: TimeZone = .current) -> (line: Line, length: Int) {
        var start = bytes.startIndex, found = Line.nothing
        while found == .nothing, let end = bytes[start...].firstIndex(of: 10) {
            var line = Array(bytes[start..<end])
            while line.last == 13 { line.removeLast() }
            found = read(line, now: now, zone: zone)
            start = bytes.index(after: end)
        }
        return (found, bytes.distance(from: bytes.startIndex, to: start))
    }

    static func read(_ bytes: [UInt8], now: Date, zone: TimeZone) -> Line {
        // Servers don't say how names are written. Those that aren't UTF-8 are read as the old encoding of the Mac.
        let text = String(validating: bytes, as: UTF8.self) ?? String(data: Data(bytes), encoding: .macOSRoman) ?? ""
        var words: [(text: Substring, end: String.Index)] = [], index = text.startIndex
        while index < text.endIndex {
            guard let start = text[index...].firstIndex(where: { $0 != " " && $0 != "\t" }) else { break }
            index = text[start...].firstIndex { $0 == " " || $0 == "\t" } ?? text.endIndex
            words.append((text[start..<index], index))
        }
        guard let first = words.first, !(first.text == "total" && words.count == 2) else { return .nothing }
        guard let mode = permissions(first.text.dropFirst()) else { return .text(text) }
        // The size comes before the date, the group before the size, and the owner before the group if there are both.
        for place in stride(from: 4, to: words.count - 2, by: 1) {
            guard let month = months.firstIndex(of: words[place].text.lowercased()), let day = Int(words[place + 1].text), let size = Int64(words[place - 1].text),
                  let date = date(month: month + 1, day: day, words[place + 2].text, now: now, zone: zone) else { continue }
            var name = String(text[words[place + 2].end...].drop { $0 == " " || $0 == "\t" }), link = ""
            let type = types[first.text.first!] ?? 0
            if type == 10, let arrow = name.range(of: " -> ") { (name, link) = (String(name[..<arrow.lowerBound]), String(name[arrow.upperBound...])) }
            guard !name.isEmpty else { return .nothing }
            return .file(FileListing(type: type, mode: mode, owner: String(words[max(2, place - 3)].text), group: String(words[place - 2].text),
                                     size: size, date: date, name: name, link: link))
        }
        return .nothing
    }

    private static let types: [Character: Int] = ["p": 1, "c": 2, "d": 4, "b": 6, "-": 8, "l": 10, "s": 12]
    private static let months = ["jan", "feb", "mar", "apr", "may", "jun", "jul", "aug", "sep", "oct", "nov", "dec"]

    /// The bits of `rwxr-xr-x`, or `nil` if it is no such thing. More may follow, such as the sign of an access control list.
    static func permissions(_ text: Substring) -> Int? {
        let letters = Array(text.prefix(9))
        guard letters.count == 9 else { return nil }
        var mode = 0
        for (index, letter) in letters.enumerated() {
            let bit = 0o400 >> index, special = [2: 0o4000, 5: 0o2000, 8: 0o1000][index] ?? 0, isLast = index == 8
            switch letter {
            case "-": break
            case Array("rwx")[index % 3]: mode |= bit
            case isLast ? "t" : "s" where special != 0: mode |= bit | special
            case isLast ? "T" : "S" where special != 0: mode |= special
            default: return nil
            }
        }
        return mode
    }

    /// A line has either the year or, for the last months, the time.
    private static func date(month: Int, day: Int, _ last: Substring, now: Date, zone: TimeZone) -> Date? {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = zone
        guard (1...31).contains(day) else { return nil }
        let clock = last.split(separator: ":", omittingEmptySubsequences: false).map { Int($0) }
        if clock.count == 2, let hour = clock[0], let minute = clock[1], (0..<100).contains(hour), (0..<100).contains(minute) {
            let year = calendar.component(.year, from: now)
            let date = calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute))
            // QUIRK: a day of this year that is still to come was in the last one. Observed on macOS 27.0 with the last day of December;
            // TestListings pins it.
            guard let date, date > now else { return date }
            return calendar.date(from: DateComponents(year: year - 1, month: month, day: day, hour: hour, minute: minute))
        }
        guard clock.count == 1, let year = clock[0], year >= 1900 else { return nil }
        return calendar.date(from: DateComponents(year: year, month: month, day: day))
    }
}
