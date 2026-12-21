#if canImport(FoundationEssentials)
import FoundationEssentials
#else
import Foundation
#endif
import Testing
import CoreModel
@testable import CoreDataPrivate

/// Persistent history of SQLite stores added with tracking.
@Suite(.serialized) struct HistoryTests {
    /// A tracking SQLite store in the directory, and a context on it.
    private func tracked(_ url: URL, tracking: Bool = true) throws -> ObjectContext {
        let coordinator = StoreCoordinator(model: Fixtures.model)
        try coordinator.addStore(type: .sqlite, url: url, options: tracking ? [HistoryLayout.trackingOption: "1"] : [:])
        let context = ObjectContext(coordinator: coordinator)
        context.name = "editor"
        context.transactionAuthor = "tester"
        context.historySaver = ("com.example.tests", "tests")
        return context
    }

    @Test func savesBecomeTransactions() throws {
        let directory = try Fixtures.temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let context = try tracked(directory.appendingPathComponent("History.sqlite"))
        let store = try #require(context.coordinator.primaryStore)
        #expect(store.tracksHistory)
        #expect(try store.lastHistoryTransactionNumber() == 0)

        let ada = try Fixtures.person(context, "Ada", age: 36)
        try context.save()
        try ada.setAttribute(.int16(37), forKey: "age")
        try context.save()
        try context.delete(ada)
        try context.save()

        let transactions = try store.historyTransactions()
        #expect(transactions.map(\.number) == [1, 2, 3])
        #expect(transactions.allSatisfy { $0.author == "tester" && $0.contextName == "editor" && $0.bundleID == "com.example.tests" })
        #expect(transactions.allSatisfy { $0.storeIdentifier == store.identifier && $0.processID == "tests" })
        let changes = transactions.flatMap(\.changes)
        #expect(changes.map(\.number) == [1, 2, 3])
        #expect(changes.map(\.kind) == [.insert, .update, .delete])
        #expect(changes[1].updatedProperties == ["age"])
        #expect(Set(changes.map(\.objectID)).count == 1)
        #expect(try store.lastHistoryTransactionNumber() == 3)
    }

    @Test func deletingKeepsNumbering() throws {
        let directory = try Fixtures.temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = directory.appendingPathComponent("History.sqlite")
        do {
            let context = try tracked(url)
            _ = try Fixtures.person(context, "Ada")
            try context.save()
            _ = try Fixtures.person(context, "Grace")
            try context.save()
            let store = try #require(context.coordinator.primaryStore)
            #expect(try store.deleteHistory { $0.number < 2 } == 1)
            #expect(try store.historyTransactions().map(\.number) == [2])
            #expect(try store.deleteHistory { _ in true } == 1)
            _ = try Fixtures.person(context, "Alan")
            try context.save()
            #expect(try store.historyTransactions().map(\.number) == [3])
        }
        let reopened = try tracked(url)
        _ = try Fixtures.person(reopened, "Edsger")
        try reopened.save()
        let store = try #require(reopened.coordinator.primaryStore)
        #expect(try store.historyTransactions().map(\.number) == [3, 4])
        #expect(try store.historyTransactions().last?.changes.map(\.number) == [4])
    }

    @Test func untrackedStoresRecordNothing() throws {
        let directory = try Fixtures.temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let context = try tracked(directory.appendingPathComponent("Plain.sqlite"), tracking: false)
        _ = try Fixtures.person(context, "Ada")
        try context.save()
        let store = try #require(context.coordinator.primaryStore)
        #expect(!store.tracksHistory)
        #expect(try store.historyTransactions().isEmpty)
        let memory = StoreCoordinator(model: Fixtures.model)
        #expect(try !memory.addStore(type: .inMemory, options: [HistoryLayout.trackingOption: "1"]).tracksHistory)
    }

    @Test func tombstonesKeepTaggedValues() {
        let values: [AttributeValue] = [.null, .string("a=b\nc%"), .bool(true), .int16(-3), .int32(7), .int64(1 << 40),
                                         .float(1.5), .double(-2.25), .data(Data([1, 2, 3])), .date(Date(timeIntervalSinceReferenceDate: 12)),
                                         .uuid(UUID()), .url(URL(string: "https://example.com/a?b=c")!), .decimal(Decimal(string: "1.25")!)]
        for value in values {
            #expect(HistoryText.decode(HistoryText.unescape(HistoryText.escape(HistoryText.encode(value)))) == value)
        }
        #expect(HistoryText.decode("nonsense") == .null)
    }
}
