#if canImport(FoundationEssentials)
import FoundationEssentials
#else
import Foundation
#endif
import Testing
import CoreModel
@testable import CoreDataPrivate

@Test func insertAppliesDefaultsAndTracksTheObject() throws {
    let context = try Fixtures.context()
    var events: [LifecycleEvent] = []
    context.lifecycleHandler = { _, event in events.append(event) }
    let person = try context.insert(entityNamed: "Person")
    #expect(try person.attribute("age") == .int16(7))
    #expect(try person.attribute("name") == .null)
    #expect(try person.related("pets").isEmpty)
    #expect(person.isInserted && !person.isUpdated && !person.isDeleted)
    #expect(person.objectID.isTemporary)
    #expect(person.objectID.uri.hasPrefix("x-coredata:///Person/t"))
    #expect(context.hasChanges)
    #expect(context.insertedObjects.count == 1)
    #expect(events == [.awakeFromInsert])
    #expect(throws: CoreDataError.self) { try context.insert(entityNamed: "Nothing") }
    let abstract = #expect(throws: CoreDataError.self) { try context.insert(entityNamed: "Animal") }
    #expect(abstract?.code == CoreDataError.abstractEntity)
}

@Test func saveMakesIDsPermanentAndClearsChanges() throws {
    let context = try Fixtures.context()
    var saved: SavedChanges?
    context.didSave = { saved = $0 }
    let person = try Fixtures.person(context, "Ada")
    let changes = try context.save()
    #expect(changes.inserted.count == 1)
    #expect(saved?.inserted.first === person)
    #expect(!context.hasChanges)
    #expect(!person.isInserted)
    #expect(!person.objectID.isTemporary)
    let store = try #require(context.coordinator.primaryStore)
    #expect(person.objectID.uri == "x-coredata://\(store.identifier)/Person/p1")
    #expect(context.coordinator.objectID(forURI: person.objectID.uri) == person.objectID)
    #expect(context.coordinator.objectID(forURI: "x-coredata://nowhere/Person/p1") == nil)
    #expect(context.coordinator.objectID(forURI: "x-coredata:///Person/t123") == nil)
    // Saving again with nothing changed writes nothing.
    #expect(try context.save().isEmpty)
}

@Test func updatesAreTrackedAndChangedValuesReported() throws {
    let context = try Fixtures.context()
    let person = try Fixtures.person(context, "Ada")
    try context.save()
    try person.setAttribute(.string("Ada"), forKey: "name")
    #expect(!person.isUpdated)
    try person.setAttribute(.string("Grace"), forKey: "name")
    #expect(person.isUpdated)
    #expect(context.updatedObjects.count == 1)
    let changed = try person.changedValues()
    #expect(Array(changed.keys) == ["name"])
    #expect(changed["name"]?.attributeValue == .string("Grace"))
    #expect(person.committedValues()["name"] == .string("Ada"))
    try context.save()
    #expect(try person.changedValues().isEmpty)
}

@Test func valuesAreConvertedAndCheckedByKey() throws {
    let context = try Fixtures.context()
    let person = try Fixtures.person(context, "Ada")
    try person.setAttribute(.int64(41), forKey: "age")
    #expect(try person.attribute("age") == .int16(41))
    let undefined = #expect(throws: CoreDataError.self) { try person.value(forKey: "nickname") }
    #expect(undefined?.code == CoreDataError.undefinedKey)
    #expect(undefined?.key == "nickname")
    #expect(throws: CoreDataError.self) { try person.setValue(.objects([]), forKey: "name") }
    // An attribute of undefined kind keeps whatever it is given.
    try person.setValue(.opaque([1, 2, 3]), forKey: "anything")
    if case .opaque(let item) = try person.value(forKey: "anything") {
        #expect(item as? [Int] == [1, 2, 3])
    } else {
        Issue.record("expected an opaque value")
    }
    // The key named "id" is stored under another name and read back.
    let uuid = UUID()
    try person.setAttribute(.uuid(uuid), forKey: "id")
    try context.save()
    context.refresh(person, mergeChanges: false)
    #expect(try person.attribute("id") == .uuid(uuid))
}

@Test func rollbackRestoresSavedState() throws {
    let context = try Fixtures.context()
    let ada = try Fixtures.person(context, "Ada")
    let bob = try Fixtures.person(context, "Bob")
    try context.save()
    try ada.setAttribute(.string("Changed"), forKey: "name")
    try context.delete(bob)
    let fresh = try Fixtures.person(context, "New")
    context.rollback()
    #expect(!context.hasChanges)
    #expect(try ada.attribute("name") == .string("Ada"))
    #expect(!ada.isUpdated)
    #expect(!bob.isDeleted)
    #expect(fresh.context == nil)
    #expect(context.registeredObject(for: bob.objectID) === bob)
}

@Test func resetForgetsEverything() throws {
    let context = try Fixtures.context()
    let person = try Fixtures.person(context, "Ada")
    person.owner = context
    try context.save()
    context.reset()
    #expect(context.registeredObjects.isEmpty)
    #expect(person.context == nil)
    #expect(person.owner == nil)
    let again = try #require(context.object(with: person.objectID))
    #expect(again !== person)
    #expect(again.isFault)
    #expect(try again.attribute("name") == .string("Ada"))
    #expect(!again.isFault)
}

@Test func faultsAreFilledOnFirstUseAndMissingRowsFail() throws {
    let coordinator = try Fixtures.coordinator()
    let writer = ObjectContext(coordinator: coordinator)
    let person = try Fixtures.person(writer, "Ada")
    try writer.save()
    let reader = ObjectContext(coordinator: coordinator)
    var events: [LifecycleEvent] = []
    reader.lifecycleHandler = { _, event in events.append(event) }
    let fault = try #require(reader.object(with: person.objectID))
    #expect(fault.isFault)
    #expect(events.isEmpty)
    #expect(Fixtures.name(fault) == "Ada")
    #expect(events == [.awakeFromFetch])
    #expect(try reader.existingObject(with: person.objectID) === fault)

    try writer.delete(person)
    try writer.save()
    let other = ObjectContext(coordinator: coordinator)
    let gone = try #require(other.object(with: person.objectID))
    let failure = #expect(throws: CoreDataError.self) { try gone.attribute("name") }
    #expect(failure?.code == CoreDataError.referentialIntegrity)
    #expect(throws: CoreDataError.self) { try other.existingObject(with: person.objectID) }
}

@Test func refreshDropsOrMergesChanges() throws {
    let coordinator = try Fixtures.coordinator()
    let first = ObjectContext(coordinator: coordinator)
    let person = try Fixtures.person(first, "Ada", age: 30)
    try first.save()
    let second = ObjectContext(coordinator: coordinator)
    let copy = try second.existingObject(with: person.objectID)
    try copy.setAttribute(.int64(31), forKey: "age")
    try second.save()

    // Merging keeps the local change to name and takes the stored age.
    try person.setAttribute(.string("Countess"), forKey: "name")
    first.refresh(person, mergeChanges: true)
    #expect(try person.attribute("age") == .int16(31))
    #expect(try person.attribute("name") == .string("Countess"))
    #expect(person.isUpdated)

    // Not merging drops the change and turns the object into a fault.
    var events: [LifecycleEvent] = []
    first.lifecycleHandler = { _, event in events.append(event) }
    first.refresh(person, mergeChanges: false)
    #expect(person.isFault && !person.isUpdated)
    #expect(events == [.willTurnIntoFault, .didTurnIntoFault])
    #expect(try person.attribute("name") == .string("Ada"))
    #expect(!first.hasChanges)
}

@Test func obtainingPermanentIDsBeforeSaving() throws {
    let context = try Fixtures.context()
    let person = try Fixtures.person(context, "Ada")
    let key = person.rowKey
    try context.obtainPermanentIDs(for: [person])
    #expect(!person.objectID.isTemporary)
    #expect(person.rowKey == key)
    try context.save()
    #expect(person.objectID.rowKey == key)
}

@Test func savingWithoutAStoreFails() throws {
    let context = ObjectContext(coordinator: StoreCoordinator(model: Fixtures.model))
    let person = try Fixtures.person(context, "Ada")
    #expect(person.rowKey.rawValue == "Person/d1")
    let failure = #expect(throws: CoreDataError.self) { try context.save() }
    #expect(failure?.code == CoreDataError.general)
    // A fetch with no store finds the inserted objects.
    #expect(try context.count(for: ObjectFetchRequest(entityName: "Person")) == 1)
}

@Test func readOnlyStoresRefuseSaves() throws {
    let coordinator = StoreCoordinator(model: Fixtures.model)
    try coordinator.addStore(type: .inMemory, isReadOnly: true)
    let context = ObjectContext(coordinator: coordinator)
    try Fixtures.person(context, "Ada")
    let failure = #expect(throws: CoreDataError.self) { try context.save() }
    #expect(failure?.code == CoreDataError.storeSave)
}

@Test func validationReportsMissingValues() throws {
    let context = try Fixtures.context()
    let person = try context.insert(entityNamed: "Person")
    let one = #expect(throws: CoreDataError.self) { try context.save() }
    #expect(one?.code == CoreDataError.missingMandatoryProperty)
    #expect(one?.key == "name")
    #expect(one?.object === person)
    try context.insert(entityNamed: "Department")
    let many = #expect(throws: CoreDataError.self) { try context.save() }
    #expect(many?.code == CoreDataError.multipleValidationErrors)
    #expect(many?.details.count == 2)
    #expect(context.hasChanges)
}

@Test func transientValuesAreNotStored() throws {
    let coordinator = try Fixtures.coordinator()
    let context = ObjectContext(coordinator: coordinator)
    let person = try Fixtures.person(context, "Ada")
    try person.setAttribute(.string("note"), forKey: "scratch")
    try context.save()
    #expect(try person.attribute("scratch") == .string("note"))
    let other = ObjectContext(coordinator: coordinator)
    let copy = try other.existingObject(with: person.objectID)
    #expect(try copy.attribute("scratch") == .null)
}

@Test func keyPathsFollowToOneRelationships() throws {
    let context = try Fixtures.context()
    let person = try Fixtures.person(context, "Ada")
    let pet = try context.insert(entityNamed: "Pet")
    try pet.setValue(.object(person), forKey: "owner")
    #expect(try pet.value(forKeyPath: "owner.name")?.attributeValue == .string("Ada"))
    try pet.setValue(.object(nil), forKey: "owner")
    #expect(try pet.value(forKeyPath: "owner.name") == nil)
}

@Test func objectIDsParseAndCompare() {
    let id = ManagedObjectID(entityName: "Person", storeIdentifier: "S", rowKey: ObjectID(rawValue: "Person/p4"))
    #expect(id.uri == "x-coredata://S/Person/p4")
    #expect(id.rowName == "p4")
    let parts = ManagedObjectID.parse(uri: id.uri)
    #expect(parts?.store == "S" && parts?.entity == "Person" && parts?.row == "p4")
    #expect(ManagedObjectID.parse(uri: "http://x/y/z") == nil)
    #expect(ManagedObjectID.parse(uri: "x-coredata://S/Person") == nil)
    let temporary = ManagedObjectID.temporary(entityName: "Person", rowKey: ObjectID(rawValue: "Person/p4"))
    #expect(temporary != id)
    #expect(temporary.isTemporary)
    #expect(id == ManagedObjectID(entityName: "Person", storeIdentifier: "S", rowKey: ObjectID(rawValue: "Person/p4")))
}

extension PropertyValue: Equatable {
    public static func == (lhs: PropertyValue, rhs: PropertyValue) -> Bool {
        switch (lhs, rhs) {
        case (.attribute(let a), .attribute(let b)): return a == b
        case (.object(let a), .object(let b)): return a === b
        case (.objects(let a), .objects(let b)): return a.count == b.count && zip(a, b).allSatisfy { $0 === $1 }
        case (.opaque(nil), .opaque(nil)): return true
        default: return false
        }
    }
}
