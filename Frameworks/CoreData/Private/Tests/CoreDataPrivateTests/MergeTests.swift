import Testing
import CoreModel
@testable import CoreDataPrivate

/// Two contexts on one store holding the same person (Ada, 30); the second
/// has saved age 31 and name "Augusta". Returns the first context's copy.
func conflictingContexts() throws -> (ObjectContext, ManagedObject, ObjectContext) {
    let coordinator = try Fixtures.coordinator()
    let first = ObjectContext(coordinator: coordinator)
    let person = try Fixtures.person(first, "Ada", age: 30)
    try first.save()
    let second = ObjectContext(coordinator: coordinator)
    let copy = try second.existingObject(with: person.objectID)
    try copy.setAttribute(.int64(31), forKey: "age")
    try copy.setAttribute(.string("Augusta"), forKey: "name")
    try second.save()
    return (first, person, second)
}

func storedPerson(_ context: ObjectContext, _ object: ManagedObject) throws -> (String?, AttributeValue) {
    let reader = ObjectContext(coordinator: context.coordinator)
    let row = try reader.existingObject(with: object.objectID)
    return (Fixtures.name(row), try row.attribute("age"))
}

@Test func errorPolicyReportsConflicts() throws {
    let (first, person, _) = try conflictingContexts()
    try person.setAttribute(.string("Lovelace"), forKey: "name")
    let failure = #expect(throws: CoreDataError.self) { try first.save() }
    #expect(failure?.code == CoreDataError.merge)
    #expect(failure?.conflicts.count == 1)
    #expect(failure?.conflicts.first?.object === person)
    #expect(failure?.conflicts.first?.committedValues["name"] == .string("Ada"))
    #expect(failure?.conflicts.first?.persistedValues?["name"] == .string("Augusta"))
    #expect(first.hasChanges)
    #expect(try storedPerson(first, person).0 == "Augusta")
}

@Test func objectTrumpKeepsLocalChangesAndTakesOthers() throws {
    let (first, person, _) = try conflictingContexts()
    first.mergePolicy = .mergeByPropertyObjectTrump
    try person.setAttribute(.string("Lovelace"), forKey: "name")
    try first.save()
    let (name, age) = try storedPerson(first, person)
    #expect(name == "Lovelace")
    #expect(age == .int16(31))
    #expect(try person.attribute("age") == .int16(31))
}

@Test func storeTrumpKeepsStoredChangesAndTakesOthers() throws {
    let (first, person, _) = try conflictingContexts()
    first.mergePolicy = .mergeByPropertyStoreTrump
    try person.setAttribute(.string("Lovelace"), forKey: "name")
    try person.setAttribute(.int64(29), forKey: "age")
    try person.setAttribute(.uuid(.init()), forKey: "id")
    try first.save()
    let reader = ObjectContext(coordinator: first.coordinator)
    let row = try reader.existingObject(with: person.objectID)
    #expect(Fixtures.name(row) == "Augusta")
    #expect(try row.attribute("age") == .int16(31))
    #expect(try row.attribute("id") != .null)
}

@Test func overwriteWritesTheObjectAsItIs() throws {
    let (first, person, _) = try conflictingContexts()
    first.mergePolicy = .overwrite
    try person.setAttribute(.string("Lovelace"), forKey: "name")
    try first.save()
    let (name, age) = try storedPerson(first, person)
    #expect(name == "Lovelace")
    #expect(age == .int16(30))
}

@Test func rollbackPolicyTakesTheStoredValues() throws {
    let (first, person, _) = try conflictingContexts()
    first.mergePolicy = .rollback
    try person.setAttribute(.string("Lovelace"), forKey: "name")
    try first.save()
    #expect(Fixtures.name(person) == "Augusta")
    #expect(!person.isUpdated)
    #expect(try storedPerson(first, person).0 == "Augusta")
}

@Test func rowsDeletedElsewhereConflictToo() throws {
    let (first, person, second) = try conflictingContexts()
    let copy = try #require(second.registeredObject(for: person.objectID))
    try second.delete(copy)
    try second.save()
    try person.setAttribute(.string("Lovelace"), forKey: "name")
    let failure = #expect(throws: CoreDataError.self) { try first.save() }
    #expect(failure?.conflicts.first?.persistedValues == nil)
    first.mergePolicy = .mergeByPropertyObjectTrump
    try first.save()
    #expect(try storedPerson(first, person).0 == "Lovelace")
}

@Test func deletingAnUnchangedRowNeedsNoMerge() throws {
    let (first, person, _) = try conflictingContexts()
    first.refresh(person, mergeChanges: true)
    try first.delete(person)
    try first.save()
    #expect(try first.count(for: ObjectFetchRequest(entityName: "Person")) == 0)
}

@Test func mergingSavedChangesRefreshesAndForgets() throws {
    let coordinator = try Fixtures.coordinator()
    let first = ObjectContext(coordinator: coordinator), second = ObjectContext(coordinator: coordinator)
    let ada = try Fixtures.person(first, "Ada"), bob = try Fixtures.person(first, "Bob")
    try first.save()
    let adaCopy = try second.existingObject(with: ada.objectID)
    let bobCopy = try second.existingObject(with: bob.objectID)
    try ada.setAttribute(.string("Augusta"), forKey: "name")
    try first.delete(bob)
    let changes = try first.save()
    second.merge(changes)
    #expect(Fixtures.name(adaCopy) == "Augusta")
    #expect(bobCopy.context == nil)
    #expect(second.registeredObject(for: bob.objectID) == nil)
}

@Test func rootContextsCanMergeAutomatically() throws {
    let coordinator = try Fixtures.coordinator()
    let writer = ObjectContext(coordinator: coordinator), viewer = ObjectContext(coordinator: coordinator)
    viewer.automaticallyMergesChangesFromParent = true
    let ada = try Fixtures.person(writer, "Ada")
    try writer.save()
    let copy = try viewer.existingObject(with: ada.objectID)
    try ada.setAttribute(.string("Augusta"), forKey: "name")
    try writer.save()
    #expect(Fixtures.name(copy) == "Augusta")
}
