import Testing
import CoreModel
@testable import CoreDataPrivate

@Test func childSavesIntoItsParentNotTheStore() throws {
    let parent = try Fixtures.context()
    let child = ObjectContext(parent: parent)
    #expect(child.coordinator === parent.coordinator)
    let ada = try Fixtures.person(child, "Ada")
    try child.save()
    #expect(!child.hasChanges)
    #expect(ada.objectID.isTemporary)
    #expect(parent.insertedObjects.count == 1)
    let inParent = try #require(parent.registeredObject(for: ada.objectID))
    #expect(Fixtures.name(inParent) == "Ada")
    // The store has nothing until the parent saves.
    let outside = ObjectContext(coordinator: parent.coordinator)
    #expect(try outside.count(for: ObjectFetchRequest(entityName: "Person")) == 0)
    try parent.save()
    #expect(try outside.count(for: ObjectFetchRequest(entityName: "Person")) == 1)
}

@Test func childSeesItsParentsUnsavedChanges() throws {
    let parent = try Fixtures.context()
    let ada = try Fixtures.person(parent, "Ada", age: 30)
    try parent.save()
    try ada.setAttribute(.int64(44), forKey: "age")
    let bob = try Fixtures.person(parent, "Bob", age: 50)
    let child = ObjectContext(parent: parent)
    let request = ObjectFetchRequest(entityName: "Person", predicate: compare("age", .greaterThan, .int64(40)),
                                     sortDescriptors: [sorted("age")])
    let found = try child.objects(matching: request)
    #expect(Fixtures.names(found) == ["Ada", "Bob"])
    #expect(found.allSatisfy { $0.context === child })
    // An object the parent inserted keeps its temporary ID in the child.
    #expect(found.last?.objectID == bob.objectID)
    let copy = try #require(child.object(with: ada.objectID))
    #expect(try copy.attribute("age") == .int16(44))
}

@Test func childChangesAndDeletesReachTheParent() throws {
    let parent = try Fixtures.context()
    let ada = try Fixtures.person(parent, "Ada", age: 30)
    let bob = try Fixtures.person(parent, "Bob", age: 20)
    let rex = try parent.insert(entityNamed: "Pet")
    try rex.setValue(.object(ada), forKey: "owner")
    try parent.save()

    let child = ObjectContext(parent: parent)
    let adaCopy = try child.existingObject(with: ada.objectID)
    let bobCopy = try child.existingObject(with: bob.objectID)
    try adaCopy.setAttribute(.int64(31), forKey: "age")
    try child.delete(bobCopy)
    let tom = try child.insert(entityNamed: "Pet")
    try tom.setValue(.object(adaCopy), forKey: "owner")
    try child.save()

    #expect(try ada.attribute("age") == .int16(31))
    #expect(ada.isUpdated)
    #expect(bob.isDeleted)
    #expect(try ada.related("pets").count == 2)
    try parent.save()
    let outside = ObjectContext(coordinator: parent.coordinator)
    #expect(try outside.count(for: ObjectFetchRequest(entityName: "Person")) == 1)
    #expect(try outside.count(for: ObjectFetchRequest(entityName: "Pet")) == 2)
}

@Test func childValidationAndRollbackStayInTheChild() throws {
    let parent = try Fixtures.context()
    let child = ObjectContext(parent: parent)
    try child.insert(entityNamed: "Person")
    #expect(throws: CoreDataError.self) { try child.save() }
    #expect(!parent.hasChanges)
    child.rollback()
    #expect(!child.hasChanges)
}

@Test func childrenCanMergeTheirParentsSaves() throws {
    let parent = try Fixtures.context()
    let ada = try Fixtures.person(parent, "Ada")
    try parent.save()
    let child = ObjectContext(parent: parent)
    child.automaticallyMergesChangesFromParent = true
    let copy = try child.existingObject(with: ada.objectID)
    try ada.setAttribute(.string("Augusta"), forKey: "name")
    try parent.save()
    #expect(Fixtures.name(copy) == "Augusta")
}

@Test func grandchildrenSaveUpTheChain() throws {
    let root = try Fixtures.context()
    let middle = ObjectContext(parent: root)
    let leaf = ObjectContext(parent: middle)
    try Fixtures.person(leaf, "Ada")
    try leaf.save()
    #expect(middle.insertedObjects.count == 1)
    #expect(!root.hasChanges)
    try middle.save()
    #expect(root.insertedObjects.count == 1)
    try root.save()
    #expect(try root.count(for: ObjectFetchRequest(entityName: "Person")) == 1)
}
