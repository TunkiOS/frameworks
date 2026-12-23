import Foundation

/// The pages of a history, each with its address and when it was last seen.
public struct VisitedPages<Page> {
    private struct Visit {
        let page: Page
        let address: String
        let date: Date
        let order: Int
    }
    private var visits: [String: Visit] = [:]
    private var count = 0

    public init() {}

    /// Adds a page, in place of the one with the same address.
    public mutating func add(_ page: Page, address: String, date: Date) {
        count += 1
        visits[address] = Visit(page: page, address: address, date: date, order: count)
    }
    public mutating func remove(address: String) { visits[address] = nil }
    public mutating func removeAll() { visits = [:] }
    public func page(address: String) -> Page? { visits[address]?.page }

    /// Every page, the last one that was seen first.
    public var pages: [Page] { newest.map(\.page) }
    private var newest: [Visit] { visits.values.sorted { ($0.date, $0.order) > ($1.date, $1.order) } }

    /// The days on which pages were last seen, by their beginnings, the last one first.
    public func days(calendar: Calendar) -> [Date] {
        newest.reduce(into: []) { days, visit in
            let day = calendar.startOfDay(for: visit.date)
            if days.last != day { days.append(day) }
        }
    }
    public func pages(on day: Date, calendar: Calendar) -> [Page] {
        newest.filter { calendar.isDate($0.date, inSameDayAs: day) }.map(\.page)
    }

    /// Which of some saved pages to keep, by the dates when they were seen: those of the last days, and no more than so many.
    ///
    /// QUIRK: the limits only count when pages are read from a file. Observed on macOS 27.0 with WebHistory; `limits` pins it.
    public static func kept(dates: [Date], now: Date, days: Int, limit: Int, calendar: Calendar) -> [Int] {
        let oldest = calendar.date(byAdding: .day, value: -days, to: calendar.startOfDay(for: now)) ?? .distantPast
        return Array(dates.indices.filter { dates[$0] >= oldest }.sorted { dates[$0] > dates[$1] }.prefix(max(limit, 0)))
    }
}
