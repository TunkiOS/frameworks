import CoreSpotlightPrivate
import Foundation
import Testing

private let item: [String: AttributeValue] = [
    "title": .text("Übersicht of the Big Report"), "keywords": .list([.text("Work"), .text("2026")]), "pageCount": .number(12),
    "authorNames": .list([.text("Tim Cookson"), .text("Ann")]), "completionDate": .number(1000), "empty": .list([]),
]
private func finds(_ query: String, line: Int = #line) -> Bool? { Query(query, now: Date(timeIntervalSinceReferenceDate: 1000))?.matches(item) }

@Test func texts() {
    #expect(finds("keywords == 'Work'") == true && finds("keywords == 'work'") == false && finds("keywords == \"work\"c") == true)
    #expect(finds("title == 'ubersicht*'cd") == true && finds("title == 'ubersicht*'c") == false && finds("title == '*Report'") == true)
    #expect(finds("title == '*Big*Rep*'") == true && finds("title == '*Rep*Big*'") == false && finds("title == '*'") == true)
    #expect(finds("title == 'big report'wc") == true && finds("title == 'bi'wc") == false && finds("title == 'bi* rep*'wc") == true)
    #expect(finds("authorNames != 'Ann'") == false && finds("authorNames != 'Bob'") == true && finds("title >= 'A'") == true)
    #expect(finds("keywords == 'Wo\\rk'") == true)
}

@Test func numbers() {
    #expect(finds("pageCount == 12") == true && finds("pageCount > 12") == false && finds("pageCount >= '12'") == true && finds("pageCount < 1e2") == true)
    #expect(finds("InRange(pageCount, 10, 12)") == true && finds("InRange(pageCount,13,20)") == false && finds("InRange(title,0,1)") == false)
    #expect(finds("keywords == 2026") == true && finds("pageCount == 'x'") == false)
}

@Test func combinations() {
    #expect(finds("pageCount == 1 && title == '*' || pageCount == 12") == true && finds("pageCount == 1 && (title == '*' || pageCount == 12)") == false)
    #expect(finds("!(pageCount == 1)") == true && finds("missing == *") == false && finds("missing != *") == true && finds("empty == '*'") == false)
    #expect(finds("missing == 1") == false && finds("missing != 1") == true)
    for text in ["", "title", "title ==", "title == 'a", "(title == 'a'", "title == 'a')", "title == 'a'x", "title == a", "title # 1", "InRange(pageCount, 1)", "title == 1 &&", "title > *", "$time.never == 1", "a == $time.never"] {
        #expect(Query(text) == nil, "\(text)")
    }
}

@Test func times() {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(secondsFromGMT: 0)!
    let now = Date(timeIntervalSinceReferenceDate: 40 * 86400 + 500)
    func start(_ value: String) -> Double? {
        guard case .compare(_, _, .number(let number), _)? = Query("d == \(value)", now: now, calendar: calendar) else { return nil }
        return number
    }
    #expect(start("$time.now") == 40 * 86400 + 500 && start("$time.now(-100)") == 40 * 86400 + 400)
    #expect(start("$time.today") == 40 * 86400 && start("$time.today(-10)") == 30 * 86400 && start("$time.today(+1)") == 41 * 86400)
    #expect(start("$time.this_month") == 31 * 86400 && start("$time.this_year") == 0 && start("$time.this_year(1)") == 365 * 86400)
    #expect(start("$time.iso(2001-01-02T00:00:00Z)") == 86400 && start("$time.iso(x)") == nil)
}

private func entry(_ identifier: String, _ domain: String? = nil, title: String = "t", isUpdate: Bool = false, expires: Date = .distantFuture) -> IndexEntry<Int> {
    IndexEntry(identifier: identifier, domain: domain, expiration: expires, isUpdate: isUpdate, attributes: ["title": .text(title)], payload: title.count)
}
private func makeIndex() -> SearchIndex<Int> {
    SearchIndex(hasBatches: true) { old, new in
        var result = old
        result.attributes.merge(new.attributes) { $1 }
        return result
    }
}
private func identifiers(_ index: SearchIndex<Int>) -> [String] { index.entries { _ in true }.map(\.identifier) }

@Test func changes() {
    let index = makeIndex()
    index.index([entry("b", "a.x"), entry("a", "a"), entry("c", "ab"), entry("d")])
    index.index([entry("a", title: "new", isUpdate: true), entry("e", isUpdate: true)])
    #expect(identifiers(index) == ["a", "b", "c", "d"])
    #expect(index.entries { $0["title"] == .text("new") }.map(\.payload) == [1])
    index.delete(domains: ["a"])
    #expect(identifiers(index) == ["c", "d"])
    index.delete(["d", "none"])
    index.index([entry("old", expires: Date(timeIntervalSinceNow: -1))])
    #expect(identifiers(index) == ["c"])
    index.deleteAll()
    #expect(identifiers(index) == [])
}

@Test func batches() throws {
    let index = makeIndex()
    #expect(throws: IndexFailure.unsupported) { try index.endBatch(state: Data()) }
    index.beginBatch()
    index.index([entry("a")])
    #expect(identifiers(index) == [] && index.clientState == nil)
    try index.endBatch(state: Data([1]))
    #expect(identifiers(index) == ["a"] && index.clientState == Data([1]))
    index.beginBatch()
    index.deleteAll()
    #expect(throws: IndexFailure.mismatchedClientState) { try index.endBatch(expecting: .some(nil), state: Data([2])) }
    #expect(identifiers(index) == ["a"] && index.clientState == Data([1]))
    index.beginBatch()
    try index.endBatch(expecting: Data([1]), state: Data([2]))
    index.beginBatch()
    #expect(throws: IndexFailure.invalidClientState) { try index.endBatch(state: Data(count: 250)) }
    #expect(index.clientState == Data([2]))
    index.deleteAll()
    #expect(index.clientState == nil)
}

@Test func typed() {
    #expect(UserQuery("big rep").rank(of: item) == 0 && UserQuery("tim").rank(of: item) == 6 && UserQuery("big nothing").rank(of: item) == nil)
    #expect(UserQuery("UBER").rank(of: item) == 0 && UserQuery(" ").rank(of: item) == nil)
}

@Test func keys() {
    #expect(CustomKey.isValid("my_key") && CustomKey.isValid("1x") && CustomKey.isValid("") && CustomKey.isValid("a b"))
    #expect(!CustomKey.isValid("é") && !CustomKey.isValid("com-x") && !CustomKey.isValid("a.b"))
}

@Test func expirations() {
    // 22 December 2026, 15:07:48, and the start of 22 January.
    #expect(defaultExpiration(from: Date(timeIntervalSinceReferenceDate: 819_644_868)) == Date(timeIntervalSinceReferenceDate: 822_268_800))
}
