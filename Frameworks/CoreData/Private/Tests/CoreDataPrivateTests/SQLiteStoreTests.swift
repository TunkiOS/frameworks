#if canImport(FoundationEssentials)
import FoundationEssentials
#else
import Foundation
#endif
import Testing
import CoreModel
@testable import CoreDataPrivate

/// SQLite stores, in a temporary directory. Serialized: each call into the
/// database waits for its actor.
@Suite(.serialized) struct SQLiteStoreTests {
    @Test func objectsPersistAcrossCoordinators() throws {
        let directory = try Fixtures.temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = directory.appendingPathComponent("Shop.sqlite")
        let uuid = UUID()
        var adaURI = "", storeID = ""
        do {
            let context = ObjectContext(coordinator: try Fixtures.coordinator(.sqlite, url: url))
            let ada = try Fixtures.person(context, "Ada", age: 36)
            try ada.setAttribute(.uuid(uuid), forKey: "id")
            let rex = try context.insert(entityNamed: "Pet")
            try rex.setAttribute(.string("Rex"), forKey: "name")
            try rex.setValue(.object(ada), forKey: "owner")
            let tag = try context.insert(entityNamed: "Tag")
            try tag.setValue(.objects([ada]), forKey: "people")
            let car = try context.insert(entityNamed: "Car")
            try ada.setValue(.object(car), forKey: "car")
            try fillPeople(context)
            adaURI = ada.objectID.uri
            storeID = try #require(context.coordinator.primaryStore).identifier
        }
        let coordinator = try Fixtures.coordinator(.sqlite, url: url)
        #expect(coordinator.primaryStore?.identifier == storeID)
        let context = ObjectContext(coordinator: coordinator)
        let id = try #require(coordinator.objectID(forURI: adaURI))
        let ada = try context.existingObject(with: id)
        #expect(try ada.attribute("age") == .int16(36))
        #expect(try ada.attribute("id") == .uuid(uuid))
        #expect(Fixtures.names(try ada.related("pets")) == ["Rex"])
        #expect(try ada.related("tags").count == 1)
        #expect(try ada.related("car").count == 1)
        let request = ObjectFetchRequest(entityName: "Person", predicate: compare("age", .greaterThan, .int64(35)),
                                         sortDescriptors: [sorted("age")], fetchLimit: 2)
        #expect(Fixtures.names(try context.objects(matching: request)) == ["Ada", "Cy"])
        #expect(try context.count(for: ObjectFetchRequest(entityName: "Person")) == 6)
        #expect(Fixtures.names(try context.objects(matching: ObjectFetchRequest(entityName: "Employee"))) == ["Ed"])
        // New rows continue the numbering.
        let fay = try Fixtures.person(context, "Fay")
        #expect(fay.rowKey.rawValue == "Person/p6")
        #expect(try context.objects(matching: ObjectFetchRequest(entityName: "Person",
                                                                 predicate: compare("id", .equalTo, .uuid(uuid)))).first === ada)
    }

    @Test func deletesAndRulesReachTheDatabase() throws {
        let directory = try Fixtures.temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = directory.appendingPathComponent("Rules.sqlite")
        let coordinator = try Fixtures.coordinator(.sqlite, url: url)
        let context = ObjectContext(coordinator: coordinator)
        let ada = try Fixtures.person(context, "Ada")
        let bob = try Fixtures.person(context, "Bob")
        for owner in [ada, ada, bob] {
            let pet = try context.insert(entityNamed: "Pet")
            try pet.setValue(.object(owner), forKey: "owner")
        }
        try context.save()
        try context.delete(ada)
        try context.save()
        let reader = ObjectContext(coordinator: try Fixtures.coordinator(.sqlite, url: url))
        #expect(try reader.count(for: ObjectFetchRequest(entityName: "Pet")) == 1)
        #expect(Fixtures.names(try reader.objects(matching: ObjectFetchRequest(entityName: "Person"))) == ["Bob"])
        // Changes and conflicts work against the database too.
        let bobCopy = try reader.existingObject(with: bob.objectID)
        try bobCopy.setAttribute(.string("Robert"), forKey: "name")
        try reader.save()
        try bob.setAttribute(.int64(5), forKey: "age")
        #expect(throws: CoreDataError.self) { try context.save() }
        context.mergePolicy = .mergeByPropertyObjectTrump
        try context.save()
        let last = ObjectContext(coordinator: try Fixtures.coordinator(.sqlite, url: url))
        let stored = try last.existingObject(with: bob.objectID)
        #expect(Fixtures.name(stored) == "Robert")
        #expect(try stored.attribute("age") == .int16(5))
        // A batch delete clears the remaining rows.
        guard case .count(let removed) = try last.execute(BatchDeleteRequest(.matching(entityName: "Pet", predicate: nil),
                                                                             resultType: .count)) else { return }
        #expect(removed == 1)
    }

    @Test func metadataAndDestroyingStores() throws {
        let directory = try Fixtures.temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = directory.appendingPathComponent("Meta.sqlite")
        #expect(throws: CoreDataError.self) { try StoreCoordinator.metadata(ofStoreAt: url, type: .sqlite) }
        let coordinator = try Fixtures.coordinator(.sqlite, url: url)
        let store = try #require(coordinator.primaryStore)
        try store.setMetadata(["version": "3"])
        #expect(store.metadata["version"] == "3")
        #expect(store.metadata[PersistentStore.typeKey] == "SQLite")
        #expect(coordinator.store(at: url) === store)
        let read = try StoreCoordinator.metadata(ofStoreAt: url, type: .sqlite)
        #expect(read[PersistentStore.identifierKey] == store.identifier)
        #expect(read["version"] == "3")
        try store.setMetadata([:])
        #expect(store.metadata["version"] == nil)
        coordinator.removeStore(store)
        #expect(coordinator.stores.isEmpty)
        try StoreCoordinator.destroyStore(at: url, type: .sqlite)
        #expect(!FileManager.default.fileExists(atPath: url.path))
        #expect(throws: CoreDataError.self) {
            try StoreCoordinator(model: Fixtures.model).addStore(type: .sqlite, url: URL(string: "https://example.com/x.sqlite"))
        }
    }

    @Test func containerUsesAnSQLiteFileByDefault() throws {
        let directory = try Fixtures.temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let container = PersistentContainer(name: "Notes", model: Fixtures.model, directory: directory.appendingPathComponent("Nested"))
        var failure: CoreDataError?
        container.loadPersistentStores { failure = $1 }
        #expect(failure == nil)
        try Fixtures.person(container.viewContext, "Ada")
        try container.viewContext.save()
        #expect(FileManager.default.fileExists(atPath: directory.appendingPathComponent("Nested/Notes.sqlite").path))
    }
}
