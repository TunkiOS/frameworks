import Foundation
import Testing
@testable import WebKitLegacyPrivate

// The expected values are what Apple's WebKitLegacy did on macOS 27.0 with the same calls.

@Suite struct BackForwardTests {
    private func pages(_ names: String..., capacity: Int = 100) -> BackForwardPages<String> {
        var pages = BackForwardPages<String>()
        pages.capacity = capacity
        names.forEach { pages.add($0) }
        return pages
    }

    @Test func moving() {
        var list = pages("1", "2", "3")
        #expect(list.backCount == 2 && list.forwardCount == 0 && list.page(at: 0) == "3" && list.page(at: -1) == "2" && list.page(at: 1) == nil && list.page(at: .min) == nil)
        list.move(by: -1)
        list.move(by: 5)
        #expect(list.page(at: 0) == "2" && list.back(limit: 9) == ["1"] && list.forward(limit: 9) == ["3"])
        list.move { $0 == "1" }
        list.move { $0 == "7" }
        #expect(list.page(at: 0) == "1")
        list.move(by: 1)
        list.add("4")
        list.add("3")
        #expect(list.pages == ["1", "2", "4", "3"] && list.back(limit: 2) == ["2", "4"] && list.back(limit: 0).isEmpty)
    }
    @Test func empty() {
        var list = pages()
        list.move(by: -1)
        list.move(by: 1)
        #expect(list.page(at: 0) == nil && list.backCount == 0 && list.forwardCount == 0)
    }
    @Test func capacity() {
        #expect(pages("1", "2", "3", capacity: 2).pages == ["2", "3"])
        var list = pages("1", "2", "4", "3")
        list.capacity = 2
        #expect(list.page(at: 0) == "2" && list.back(limit: 9) == ["1"] && list.forwardCount == 0)
        list.capacity = 0
        list.add("1")
        #expect(list.pages.isEmpty && list.page(at: 0) == nil && list.backCount == 0 && list.forwardCount == 0)
    }
}

@Suite struct VisitedTests {
    private let day = 86400.0
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return calendar
    }

    @Test func days() {
        var visited = VisitedPages<String>()
        let noon = Date(timeIntervalSinceReferenceDate: day * 100.5)
        visited.add("One", address: "1", date: noon)
        visited.add("Two", address: "2", date: noon + 50)
        visited.add("Three", address: "3", date: noon - day * 3)
        #expect(visited.days(calendar: calendar) == [Date(timeIntervalSinceReferenceDate: day * 100), Date(timeIntervalSinceReferenceDate: day * 97)])
        #expect(visited.pages(on: noon, calendar: calendar) == ["Two", "One"] && visited.pages(on: noon - day, calendar: calendar).isEmpty)
        visited.add("Again", address: "1", date: noon + 100)
        #expect(visited.pages == ["Again", "Two", "Three"] && visited.page(address: "1") == "Again")
        visited.remove(address: "3")
        visited.remove(address: "3")
        #expect(visited.days(calendar: calendar).count == 1 && visited.page(address: "3") == nil)
        visited.removeAll()
        #expect(visited.pages.isEmpty && visited.days(calendar: calendar).isEmpty)
    }
    @Test func limits() {
        let now = Date(timeIntervalSinceReferenceDate: day * 100.5), dates = [now - day * 30, now - 5, now, now - day * 3]
        #expect(VisitedPages<String>.kept(dates: dates, now: now, days: 7, limit: 1000, calendar: calendar) == [2, 1, 3])
        #expect(VisitedPages<String>.kept(dates: dates, now: now, days: 7, limit: 1, calendar: calendar) == [2])
        #expect(VisitedPages<String>.kept(dates: dates, now: now, days: 40, limit: -1, calendar: calendar).isEmpty)
    }
}

@Suite struct ViewTests {
    @Test func textScale() {
        #expect(TextScale.larger(1) == 1.2 && TextScale.larger(2) == 2.4 && TextScale.larger(2.98598) == nil)
        var scale: Float = 1, steps = 0
        while let next = TextScale.smaller(scale) { (scale, steps) = (next, steps + 1) }
        #expect(steps == 3 && abs(scale - 0.578704) < 0.00001)
    }
    @Test func types() {
        let known = Set(ContentTypes.page)
        for type in ["text/html", "text/plain", "image/png", "text/foo", "application/xhtml+xml", "application/json", "application/x-webarchive", "text/xml", "image/svg+xml"] {
            #expect(ContentTypes.isShown(type, pageTypes: known) && ContentTypes.isPage(type, pageTypes: known), "\(type)")
        }
        for type in ["application/pdf", "TEXT/HTML"] { #expect(ContentTypes.isShown(type, pageTypes: known) && !ContentTypes.isPage(type, pageTypes: known), "\(type)") }
        for type in ["foo/bar", ""] { #expect(!ContentTypes.isShown(type, pageTypes: known) && !ContentTypes.isPage(type, pageTypes: known), "\(type)") }
        for type in ["text/vcard", "text/calendar"] { #expect(!ContentTypes.isShown(type, pageTypes: known) && ContentTypes.isPage(type, pageTypes: known), "\(type)") }
    }
}
