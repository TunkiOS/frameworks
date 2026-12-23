import Foundation

/// The dates of HTTP: the three formats RFC 9110 has, and the variations of them that cookies come with.
public enum HTTPDate {
    static let months = ["jan", "feb", "mar", "apr", "may", "jun", "jul", "aug", "sep", "oct", "nov", "dec"]
    static let days = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]

    /// The date in the format servers send today.
    public static func string(_ date: Date) -> String {
        let seconds = Int(date.timeIntervalSince1970.rounded(.down))
        let day = floorDivide(seconds, 86400), time = seconds - day * 86400
        let (year, month, dayOfMonth) = civil(day)
        let name = months[month - 1]
        return "\(days[((day + 4) % 7 + 7) % 7]), \(two(dayOfMonth)) \(name.prefix(1).uppercased() + name.dropFirst()) "
            + String(repeating: "0", count: max(0, 4 - "\(year)".count)) + "\(year) \(two(time / 3600)):\(two(time / 60 % 60)):\(two(time % 60)) GMT"
    }

    /// The date a header has, whatever format it is in; nil when it isn't one.
    public static func date(_ text: String) -> Date? {
        var day: Int?, month: Int?, year: Int?, time: Int?
        for token in text.split(whereSeparator: { " ,-\t".contains($0) }) {
            if token.contains(":") {
                let parts = token.split(separator: ":", omittingEmptySubsequences: false).map { Int($0) }
                guard time == nil, parts.count == 2 || parts.count == 3, let hour = parts[0], let minute = parts[1],
                      let second = parts.count == 3 ? parts[2] : 0,
                      (0..<24).contains(hour), (0..<60).contains(minute), (0...60).contains(second) else { return nil }
                time = hour * 3600 + minute * 60 + second
            } else if let number = Int(token), number >= 0 {
                if day == nil, token.count <= 2 { day = number } else if year == nil {
                    year = token.count > 2 ? number : number < 70 ? 2000 + number : 1900 + number
                } else { return nil }
            } else if month == nil, token.count >= 3, let index = months.firstIndex(of: token.prefix(3).lowercased()) {
                month = index + 1
            }
        }
        guard let day, let month, let year, let time, (1...31).contains(day), (1601...9999).contains(year) else { return nil }
        return Date(timeIntervalSince1970: Double(dayNumber(year, month, day) * 86400 + time))
    }

    private static func two(_ number: Int) -> String { number < 10 ? "0\(number)" : "\(number)" }
    private static func floorDivide(_ a: Int, _ b: Int) -> Int { a >= 0 ? a / b : -((-a + b - 1) / b) }

    /// Days from 1970 to a date, counting years from March, so that the leap day comes last.
    static func dayNumber(_ year: Int, _ month: Int, _ day: Int) -> Int {
        let y = month > 2 ? year : year - 1, m = month > 2 ? month - 3 : month + 9
        return 365 * y + floorDivide(y, 4) - floorDivide(y, 100) + floorDivide(y, 400) + (153 * m + 2) / 5 + day - 1 - 719468
    }

    static func civil(_ number: Int) -> (year: Int, month: Int, day: Int) {
        var year = 1970 + floorDivide(number, 366)
        while dayNumber(year + 1, 1, 1) <= number { year += 1 }
        var month = 12
        while dayNumber(year, month, 1) > number { month -= 1 }
        return (year, month, number - dayNumber(year, month, 1) + 1)
    }
}
