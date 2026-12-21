import Testing
import CoreModel
@testable import CoreDataPrivate

/// A saved context of people aged 20 to 60 (Ada 30, Bob 20, Cy 40, Di 50, Ed 60), Ed an employee.
func peopleContext(_ type: StoreType = .inMemory) throws -> ObjectContext {
    let context = try Fixtures.context(type)
    try fillPeople(context)
    return context
}

func fillPeople(_ context: ObjectContext) throws {
    for (name, age) in [("Ada", 30), ("Bob", 20), ("Cy", 40), ("Di", 50)] { try Fixtures.person(context, name, age: age) }
    let ed = try context.insert(entityNamed: "Employee")
    try ed.setAttribute(.string("Ed"), forKey: "name")
    try ed.setAttribute(.int64(60), forKey: "age")
    try ed.setAttribute(.double(1000), forKey: "salary")
    try context.save()
}

func sorted(_ key: String, ascending: Bool = true) -> FetchRequest.SortDescriptor {
    FetchRequest.SortDescriptor(property: PropertyKey(rawValue: key), ascending: ascending)
}

func compare(_ key: String, _ type: FetchRequest.Predicate.Comparison.Operator, _ value: AttributeValue,
             options: Set<FetchRequest.Predicate.Comparison.Option> = []) -> FetchRequest.Predicate {
    .comparison(.init(left: .keyPath(PredicateKeyPath(rawValue: key)), right: .attribute(value), type: type, options: options))
}

@Test func predicatesAndSortsAreApplied() throws {
    let context = try peopleContext()
    var request = ObjectFetchRequest(entityName: "Person", predicate: compare("age", .greaterThanOrEqualTo, .int64(30)),
                                     sortDescriptors: [sorted("age", ascending: false)])
    #expect(Fixtures.names(try context.objects(matching: request)) == ["Ed", "Di", "Cy", "Ada"])
    request.predicate = .compound(.and([compare("age", .lessThan, .int64(50)), compare("name", .beginsWith, .string("a"), options: [.caseInsensitive])]))
    #expect(Fixtures.names(try context.objects(matching: request)) == ["Ada"])
    request.predicate = .compound(.not(compare("name", .equalTo, .string("Ada"))))
    request.sortDescriptors = [sorted("name")]
    #expect(Fixtures.names(try context.objects(matching: request)) == ["Bob", "Cy", "Di", "Ed"])
    request.predicate = .value(false)
    #expect(try context.objects(matching: request).isEmpty)
}

@Test func limitsAndOffsetsPage() throws {
    let context = try peopleContext()
    var request = ObjectFetchRequest(entityName: "Person", sortDescriptors: [sorted("age")], fetchLimit: 2, fetchOffset: 1)
    #expect(Fixtures.names(try context.objects(matching: request)) == ["Ada", "Cy"])
    request.fetchOffset = 4
    #expect(Fixtures.names(try context.objects(matching: request)) == ["Ed"])
    request.fetchOffset = 10
    #expect(try context.objects(matching: request).isEmpty)
    request.fetchOffset = 0
    request.fetchLimit = 0
    #expect(try context.count(for: request) == 5)
}

@Test func subentitiesAreIncludedUnlessExcluded() throws {
    let context = try peopleContext()
    var request = ObjectFetchRequest(entityName: "Person", sortDescriptors: [sorted("name")])
    #expect(try context.count(for: request) == 5)
    request.includesSubentities = false
    #expect(try context.count(for: request) == 4)
    let employees = try context.objects(matching: ObjectFetchRequest(entityName: "Employee"))
    #expect(Fixtures.names(employees) == ["Ed"])
    #expect(employees.first?.entityName == "Employee")
    #expect(try employees.first?.attribute("salary") == .double(1000))
    // An abstract entity finds its subentities' objects.
    let pet = try context.insert(entityNamed: "Pet")
    try pet.setAttribute(.string("Rex"), forKey: "name")
    #expect(try context.count(for: ObjectFetchRequest(entityName: "Animal")) == 1)
    request.includesSubentities = true
    request.fetchLimit = 2
    request.fetchOffset = 3
    #expect(Fixtures.names(try context.objects(matching: request)) == ["Di", "Ed"])
}

@Test func unsavedChangesCountUnlessExcluded() throws {
    let context = try peopleContext()
    let ada = try #require(try context.objects(matching: ObjectFetchRequest(entityName: "Person",
                                                                            predicate: compare("name", .equalTo, .string("Ada")))).first)
    try ada.setAttribute(.int64(99), forKey: "age")
    let bob = try #require(try context.objects(matching: ObjectFetchRequest(entityName: "Person",
                                                                            predicate: compare("name", .equalTo, .string("Bob")))).first)
    try context.delete(bob)
    try Fixtures.person(context, "Fay", age: 45)
    var request = ObjectFetchRequest(entityName: "Person", predicate: compare("age", .greaterThan, .int64(35)),
                                     sortDescriptors: [sorted("age")])
    #expect(Fixtures.names(try context.objects(matching: request)) == ["Cy", "Fay", "Di", "Ed", "Ada"])
    request.fetchLimit = 2
    request.fetchOffset = 1
    #expect(Fixtures.names(try context.objects(matching: request)) == ["Fay", "Di"])
    request.fetchLimit = 0
    request.fetchOffset = 0
    request.includesPendingChanges = false
    request.resultType = .count
    #expect(try context.fetch(request).count == 3)
    #expect(try context.count(for: ObjectFetchRequest(entityName: "Person")) == 5)
}

@Test func resultTypesShapeTheResults() throws {
    let context = try peopleContext()
    var request = ObjectFetchRequest(entityName: "Person", predicate: compare("age", .lessThanOrEqualTo, .int64(30)),
                                     sortDescriptors: [sorted("age")], resultType: .managedObjectID)
    guard case .objectIDs(let ids) = try context.fetch(request) else { Issue.record("expected IDs"); return }
    #expect(ids.count == 2)
    #expect(ids.allSatisfy { !$0.isTemporary })
    request.resultType = .count
    guard case .count(let count) = try context.fetch(request) else { Issue.record("expected a count"); return }
    #expect(count == 2)
    request.resultType = .dictionary
    request.propertiesToFetch = ["name"]
    guard case .dictionaries(let rows) = try context.fetch(request) else { Issue.record("expected dictionaries"); return }
    #expect(rows == [["name": .attribute(.string("Bob"))], ["name": .attribute(.string("Ada"))]])
    request.propertiesToFetch = []
    guard case .dictionaries(let full) = try context.fetch(request) else { return }
    #expect(full.first?["age"] == .attribute(.int16(20)))
    #expect(full.first?["scratch"] == nil)
}

@Test func distinctDictionariesDropRepeats() throws {
    let context = try Fixtures.context()
    for name in ["A", "B", "C"] { try Fixtures.person(context, name, age: 10) }
    try context.save()
    var request = ObjectFetchRequest(entityName: "Person", resultType: .dictionary)
    request.propertiesToFetch = ["age"]
    #expect(try context.fetch(request).count == 3)
    request.returnsDistinctResults = true
    #expect(try context.fetch(request).count == 1)
}

@Test func dictionariesGiveRelatedObjectIDs() throws {
    let context = try Fixtures.context()
    let ada = try Fixtures.person(context, "Ada")
    let rex = try context.insert(entityNamed: "Pet")
    try rex.setValue(.object(ada), forKey: "owner")
    try context.save()
    var request = ObjectFetchRequest(entityName: "Pet", resultType: .dictionary)
    request.propertiesToFetch = ["owner"]
    guard case .dictionaries(let rows) = try context.fetch(request) else { return }
    #expect(rows == [["owner": .objectID(ada.objectID)]])
}

@Test func closuresFilterAndOrderInMemory() throws {
    let context = try peopleContext()
    var request = ObjectFetchRequest(entityName: "Person", fetchLimit: 2, fetchOffset: 1)
    request.filter = { object in Fixtures.name(object)?.count == 2 }
    request.sortComparator = { Fixtures.name($0)! > Fixtures.name($1)! }
    #expect(Fixtures.names(try context.objects(matching: request)) == ["Di", "Cy"])
    request.resultType = .count
    #expect(try context.fetch(request).count == 2)
}

@Test func predicatesFollowRelationships() throws {
    let context = try Fixtures.context()
    let ada = try Fixtures.person(context, "Ada")
    let bob = try Fixtures.person(context, "Bob")
    for (name, owner) in [("Rex", ada), ("Tom", bob), ("Fido", ada)] {
        let pet = try context.insert(entityNamed: "Pet")
        try pet.setAttribute(.string(name), forKey: "name")
        try pet.setValue(.object(owner), forKey: "owner")
    }
    try context.save()
    let byOwner = ObjectFetchRequest(entityName: "Pet",
                                     predicate: .comparison(.init(left: .keyPath("owner"), right: .relationship(.toOne(ada.rowKey)))),
                                     sortDescriptors: [sorted("name")])
    #expect(Fixtures.names(try context.objects(matching: byOwner)) == ["Fido", "Rex"])
    let byOwnerName = ObjectFetchRequest(entityName: "Pet", predicate: compare("owner.name", .equalTo, .string("Bob")))
    #expect(Fixtures.names(try context.objects(matching: byOwnerName)) == ["Tom"])
}

@Test func fetchesRegisterOneObjectPerRow() throws {
    let context = try peopleContext()
    let first = try context.objects(matching: ObjectFetchRequest(entityName: "Person", sortDescriptors: [sorted("name")]))
    let second = try context.objects(matching: ObjectFetchRequest(entityName: "Person", sortDescriptors: [sorted("name")]))
    #expect(zip(first, second).allSatisfy { $0 === $1 })
    #expect(throws: CoreDataError.self) { try context.fetch(ObjectFetchRequest(entityName: "Nothing")) }
}
