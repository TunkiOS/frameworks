import Testing
import CoreModel
@testable import CoreDataPrivate

@Test func settingOneSideUpdatesTheInverse() throws {
    let context = try Fixtures.context()
    let ada = try Fixtures.person(context, "Ada")
    let bob = try Fixtures.person(context, "Bob")
    let rex = try context.insert(entityNamed: "Pet")
    try rex.setValue(.object(ada), forKey: "owner")
    #expect(try ada.related("pets").map(\.rowKey) == [rex.rowKey])
    // Moving the pet takes it from its old owner.
    try bob.addRelated([rex], forKey: "pets")
    #expect(try ada.related("pets").isEmpty)
    #expect(try rex.related("owner").first === bob)
    try bob.removeRelated([rex], forKey: "pets")
    #expect(try rex.related("owner").isEmpty)
    // Setting a to-many relationship replaces its members.
    let tom = try context.insert(entityNamed: "Pet")
    try ada.setValue(.objects([rex, tom]), forKey: "pets")
    try ada.setValue(.objects([tom]), forKey: "pets")
    #expect(try rex.related("owner").isEmpty)
    #expect(try tom.related("owner").first === ada)
}

@Test func manyToManyLinksBothWays() throws {
    let context = try Fixtures.context()
    let ada = try Fixtures.person(context, "Ada")
    let bob = try Fixtures.person(context, "Bob")
    let tag = try context.insert(entityNamed: "Tag")
    try tag.setValue(.objects([ada, bob]), forKey: "people")
    #expect(try ada.related("tags").first === tag)
    #expect(try bob.related("tags").first === tag)
    try context.save()
    try context.delete(tag)
    try context.save()
    #expect(try ada.related("tags").isEmpty)
    #expect(try bob.related("tags").isEmpty)
}

@Test func objectsFromAnotherContextAreRefused() throws {
    let coordinator = try Fixtures.coordinator()
    let first = ObjectContext(coordinator: coordinator), second = ObjectContext(coordinator: coordinator)
    let ada = try Fixtures.person(first, "Ada")
    let rex = try second.insert(entityNamed: "Pet")
    let failure = #expect(throws: CoreDataError.self) { try rex.setValue(.object(ada), forKey: "owner") }
    #expect(failure?.code == CoreDataError.wrongContext)
    #expect(throws: CoreDataError.self) { try first.delete(rex) }
}

@Test func cascadeDeletesRelatedObjects() throws {
    let context = try Fixtures.context()
    let ada = try Fixtures.person(context, "Ada")
    let rex = try context.insert(entityNamed: "Pet"), tom = try context.insert(entityNamed: "Pet")
    try ada.setValue(.objects([rex, tom]), forKey: "pets")
    try context.save()
    try context.delete(ada)
    context.processPendingChanges()
    #expect(rex.isDeleted && tom.isDeleted)
    #expect(context.deletedObjects.count == 3)
    try context.save()
    #expect(try context.count(for: ObjectFetchRequest(entityName: "Pet")) == 0)
}

@Test func nullifyRemovesTheObjectFromTheOtherSide() throws {
    let context = try Fixtures.context()
    let ada = try Fixtures.person(context, "Ada")
    let rex = try context.insert(entityNamed: "Pet")
    try rex.setValue(.object(ada), forKey: "owner")
    try context.save()
    try context.delete(rex)
    try context.save()
    #expect(try ada.related("pets").isEmpty)
    #expect(!ada.isDeleted)
}

@Test func denyStopsTheSaveWhileObjectsRemain() throws {
    let context = try Fixtures.context()
    let department = try context.insert(entityNamed: "Department")
    try department.setAttribute(.string("Research"), forKey: "name")
    let ada = try Fixtures.person(context, "Ada")
    try ada.setValue(.object(department), forKey: "department")
    try context.save()
    try context.delete(department)
    let failure = #expect(throws: CoreDataError.self) { try context.save() }
    #expect(failure?.code == CoreDataError.relationshipDeniedDelete)
    #expect(failure?.key == "people")
    // Once its people are gone too, the department can go.
    try context.delete(ada)
    try context.save()
    #expect(try context.count(for: ObjectFetchRequest(entityName: "Department")) == 0)
}

@Test func noActionLeavesTheOtherSide() throws {
    let context = try Fixtures.context()
    let ada = try Fixtures.person(context, "Ada")
    let car = try context.insert(entityNamed: "Car")
    try car.setAttribute(.string("Volvo"), forKey: "make")
    try ada.setValue(.object(car), forKey: "car")
    try context.save()
    try context.delete(ada)
    try context.save()
    #expect(!car.isDeleted)
    #expect(try context.count(for: ObjectFetchRequest(entityName: "Car")) == 1)
}

@Test func deletingANewObjectRemovesItAtOnce() throws {
    let context = try Fixtures.context()
    let ada = try Fixtures.person(context, "Ada")
    try context.save()
    let rex = try context.insert(entityNamed: "Pet")
    try rex.setValue(.object(ada), forKey: "owner")
    try context.delete(rex)
    #expect(rex.context == nil)
    #expect(context.insertedObjects.isEmpty)
    #expect(try ada.related("pets").isEmpty)
}

@Test func relationshipCountsAreValidated() throws {
    let model = ManagedModel(entities: [
        ModelEntity(name: "Team", properties: [
            .relationship(ModelRelationship(name: "members", destinationEntity: "Member", inverseName: "team",
                                            minCount: 2, maxCount: 3, isOptional: true)),
        ]),
        ModelEntity(name: "Member", properties: [
            .relationship(ModelRelationship(name: "team", destinationEntity: "Team", inverseName: "members", isOptional: false)),
        ]),
    ])
    let coordinator = StoreCoordinator(model: model)
    try coordinator.addStore(type: .inMemory)
    let context = ObjectContext(coordinator: coordinator)
    let team = try context.insert(entityNamed: "Team")
    let members = try (0..<4).map { _ in try context.insert(entityNamed: "Member") }
    try team.setValue(.objects([members[0]]), forKey: "members")
    try context.delete(members[1]); try context.delete(members[2]); try context.delete(members[3])
    let few = #expect(throws: CoreDataError.self) { try context.save() }
    #expect(few?.code == CoreDataError.relationshipLacksMinimumCount)
    let more = try (0..<3).map { _ in try context.insert(entityNamed: "Member") }
    try team.addRelated(more, forKey: "members")
    let many = #expect(throws: CoreDataError.self) { try context.save() }
    #expect(many?.code == CoreDataError.relationshipExceedsMaximumCount)
    try team.removeRelated([more[0]], forKey: "members")
    let orphan = #expect(throws: CoreDataError.self) { try context.save() }
    #expect(orphan?.code == CoreDataError.missingMandatoryProperty)
    try context.delete(more[0])
    try context.save()
}
