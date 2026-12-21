#if canImport(FoundationEssentials)
import FoundationEssentials
#else
import Foundation
#endif
import Testing
import CoreModel
@testable import CoreDataPrivate

@Test func batchUpdatesChangeStoredRowsOnly() throws {
    let context = try peopleContext()
    let ada = try #require(try context.objects(matching: ObjectFetchRequest(entityName: "Person",
                                                                            predicate: compare("name", .equalTo, .string("Ada")))).first)
    let request = BatchUpdateRequest(entityName: "Person", predicate: compare("age", .lessThan, .int64(35)),
                                     propertiesToUpdate: ["age": .int64(1)], resultType: .objectIDs)
    guard case .objectIDs(let ids) = try context.execute(request) else { Issue.record("expected IDs"); return }
    #expect(ids.count == 2)
    // The registered object keeps its values until it is refreshed or merged.
    #expect(try ada.attribute("age") == .int16(30))
    context.merge(updatedIDs: ids, deletedIDs: [])
    #expect(try ada.attribute("age") == .int16(1))
    var counted = request
    counted.resultType = .count
    counted.predicate = nil
    guard case .count(let all) = try context.execute(counted) else { return }
    #expect(all == 5)
    var unknown = request
    unknown.propertiesToUpdate = ["height": .int64(1)]
    #expect(throws: CoreDataError.self) { try context.execute(unknown) }
}

@Test func batchDeletesRemoveRowsAndLinks() throws {
    let context = try Fixtures.context()
    let ada = try Fixtures.person(context, "Ada")
    let rex = try context.insert(entityNamed: "Pet")
    try rex.setValue(.object(ada), forKey: "owner")
    try context.save()
    let result = try context.execute(BatchDeleteRequest(.matching(entityName: "Animal", predicate: nil), resultType: .count))
    guard case .count(let count) = result else { Issue.record("expected a count"); return }
    #expect(count == 1)
    let reader = ObjectContext(coordinator: context.coordinator)
    let copy = try reader.existingObject(with: ada.objectID)
    #expect(try copy.related("pets").isEmpty)
    let byID = try context.execute(BatchDeleteRequest(.objectIDs([ada.objectID, rex.objectID]), resultType: .objectIDs))
    guard case .objectIDs(let ids) = byID else { return }
    #expect(ids == [ada.objectID])
    guard case .status(let ok) = try context.execute(BatchDeleteRequest(.objectIDs([]))) else { return }
    #expect(ok)
}

@Test func fetchedResultsGroupIntoSections() throws {
    let context = try Fixtures.context()
    for (name, age) in [("Ann", 20), ("Abe", 20), ("Bo", 30), ("Cal", 40), ("Cy", 40)] { try Fixtures.person(context, name, age: age) }
    try context.save()
    let request = ObjectFetchRequest(entityName: "Person", sortDescriptors: [sorted("age"), sorted("name")])
    let controller = FetchedResultsController(request: request, context: context, sectionNameKeyPath: "age")
    #expect(controller.sections == nil)
    try controller.performFetch()
    let sections = try #require(controller.sections)
    #expect(sections.sections.map(\.name) == ["20", "30", "40"])
    #expect(sections.sections.map(\.elements.count) == [2, 1, 2])
    #expect(Fixtures.name(try #require(controller.object(section: 2, row: 1))) == "Cy")
    #expect(controller.object(section: 3, row: 0) == nil)
    let bo = try #require(controller.fetchedObjects?.first { Fixtures.name($0) == "Bo" })
    #expect(controller.position(of: bo)! == (1, 0))
    #expect(sections.sectionIndexTitles == ["2", "3", "4"])

    controller.sectionNameProvider = { Fixtures.name($0).map { String($0.prefix(1)) } ?? "" }
    try controller.performFetch()
    #expect(controller.sections?.sections.map(\.name) == ["A", "B", "C"])
    #expect(controller.sections?.section(forIndexTitle: "C", at: 0) == 2)
    #expect(controller.sections?.section(forIndexTitle: "Z", at: 1) == 1)

    let single = FetchedResultsController(request: request, context: context)
    try single.performFetch()
    #expect(single.sections?.sections.count == 1)
    #expect(single.sections?.sections.first?.name == "")
}

@Test func sectionNamesReadValuesAsText() {
    #expect(FetchedResultsController.text(.bool(true)) == "1")
    #expect(FetchedResultsController.text(.double(2)) == "2")
    #expect(FetchedResultsController.text(.double(2.5)) == "2.5")
    #expect(FetchedResultsController.text(.null) == "")
    #expect(ResultSections<Int>.indexTitle(for: "apple") == "A")
    #expect(ResultSections<Int>.indexTitle(for: "") == "")
}

@Test func containersLoadTheirStores() throws {
    let directory = try Fixtures.temporaryDirectory()
    defer { try? FileManager.default.removeItem(at: directory) }
    let container = PersistentContainer(name: "Shop", model: Fixtures.model, directory: directory.appendingPathComponent("Stores"))
    #expect(container.storeDescriptions.first?.url?.lastPathComponent == "Shop.sqlite")
    container.storeDescriptions = [StoreDescription(type: .inMemory)]
    var loaded: [(StoreDescription, CoreDataError?)] = []
    container.loadPersistentStores { loaded.append(($0, $1)) }
    #expect(loaded.count == 1 && loaded[0].1 == nil)
    #expect(container.viewContext === container.viewContext)
    #expect(container.viewContext.concurrencyType == .mainQueue)
    let background = container.newBackgroundContext()
    #expect(background.concurrencyType == .privateQueue)
    try Fixtures.person(background, "Ada")
    try background.save()
    #expect(try container.viewContext.count(for: ObjectFetchRequest(entityName: "Person")) == 1)
    #expect(PersistentContainer.defaultDirectory(home: "/home/me").path == "/home/me/Library/Application Support")

    let broken = PersistentContainer(name: "Broken", model: Fixtures.model, directory: directory)
    broken.storeDescriptions = [StoreDescription(type: .sqlite, url: nil)]
    var failure: CoreDataError?
    broken.loadPersistentStores { failure = $1 }
    #expect(failure?.code == CoreDataError.storeOpen)
}
