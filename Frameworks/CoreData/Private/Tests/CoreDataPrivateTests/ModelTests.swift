#if canImport(FoundationEssentials)
import FoundationEssentials
#else
import Foundation
#endif
import Testing
import CoreModel
@testable import CoreDataPrivate

@Test func attributeKindsUseTheSDKRawValues() {
    let expected: [(AttributeKind, UInt)] = [
        (.undefined, 0), (.integer16, 100), (.integer32, 200), (.integer64, 300), (.decimal, 400), (.double, 500),
        (.float, 600), (.string, 700), (.boolean, 800), (.date, 900), (.binaryData, 1000), (.uuid, 1100),
        (.uri, 1200), (.transformable, 1800), (.objectID, 2000), (.composite, 2100),
    ]
    for (kind, raw) in expected { #expect(kind.rawValue == raw) }
    #expect(AttributeKind(code: 12345) == .undefined)
    #expect(DeleteRule.allCases.map(\.rawValue) == [0, 1, 2, 3])
    #expect(MergePolicy.allCases.map(\.rawValue) == [0, 1, 2, 3, 4])
    #expect(FetchResultType.count.rawValue == 4 && FetchResultType.dictionary.rawValue == 2)
}

@Test func kindsMapToStoredTypes() {
    #expect(AttributeKind.integer16.storedType == .int16)
    #expect(AttributeKind.transformable.storedType == .data)
    #expect(AttributeKind.uri.storedType == .url)
    #expect(AttributeKind.boolean.storedType == .bool)
    #expect(AttributeKind.integer32.valueClassName == "NSNumber")
    #expect(AttributeKind.undefined.valueClassName == nil)
    #expect(!AttributeKind.undefined.isStored)
}

@Test func coercionConvertsBetweenNumericKinds() {
    #expect(AttributeKind.integer16.coerce(.int64(70000)) == .int16(Int16(truncatingIfNeeded: 70000)))
    #expect(AttributeKind.double.coerce(.int32(3)) == .double(3))
    #expect(AttributeKind.boolean.coerce(.int64(2)) == .bool(true))
    #expect(AttributeKind.integer64.coerce(.string("x")) == .null)
    #expect(AttributeKind.uuid.coerce(.string("not a uuid")) == .null)
    #expect(AttributeKind.date.coerce(.double(10)) == .date(Date(timeIntervalSinceReferenceDate: 10)))
    #expect(AttributeKind.string.coerce(.null) == .null)
}

@Test func inheritanceResolvesProperties() {
    let model = Fixtures.model
    let names = model.properties(of: "Employee").map(\.name)
    #expect(names.prefix(4) == ["name", "age", "id", "scratch"])
    #expect(names.last == "salary")
    #expect(model.isEntity("Employee", kindOf: "Person"))
    #expect(!model.isEntity("Person", kindOf: "Employee"))
    #expect(model.descendants(of: "Animal").map(\.name) == ["Animal", "Pet"])
    #expect(model.subentities(of: "Person").map(\.name) == ["Employee"])
    #expect(model.rootEntity(of: "Pet")?.name == "Animal")
    #expect(model.relationships(of: "Pet").map(\.name) == ["owner"])
}

@Test func redeclaredPropertyReplacesInheritedOne() {
    let model = ManagedModel(entities: [
        ModelEntity(name: "A", properties: [.attribute(ModelAttribute(name: "x", kind: .string)),
                                            .attribute(ModelAttribute(name: "y", kind: .string))]),
        ModelEntity(name: "B", superentityName: "A", properties: [.attribute(ModelAttribute(name: "x", kind: .integer64))]),
    ])
    #expect(model.properties(of: "B").map(\.name) == ["x", "y"])
    #expect(model.attributes(of: "B").first?.kind == .integer64)
}

@Test func duplicateEntitiesAndMissingSuperentitiesAreDropped() {
    let model = ManagedModel(entities: [
        ModelEntity(name: "A"), ModelEntity(name: "A", className: "Other"),
        ModelEntity(name: "B", superentityName: "Nowhere"),
    ])
    #expect(model.entities.count == 2)
    #expect(model.entity(named: "A")?.className == "NSManagedObject")
    #expect(model.entity(named: "B")?.superentityName == nil)
    let merged = model.merged(with: ManagedModel(entities: [ModelEntity(name: "C")]))
    #expect(merged.entities.map(\.name) == ["A", "B", "C"])
}

@Test func storedModelRenamesReservedNamesAndAddsInverses() throws {
    let stored = Fixtures.model.storedModel
    let person = try #require(stored.entities.first { $0.id.rawValue == "Person" })
    let attributeNames = person.attributes.map(\.id.rawValue)
    #expect(attributeNames.contains("_property_id"))
    #expect(!attributeNames.contains("scratch"))
    #expect(!attributeNames.contains("anything"))
    let car = try #require(person.relationships.first { $0.id.rawValue == "car" })
    #expect(car.inverseRelationship.rawValue == "_inverse_Person_car")
    let carEntity = try #require(stored.entities.first { $0.id.rawValue == "Car" })
    // Employee inherits the relationship, and gets an inverse of its own.
    #expect(carEntity.relationships.map(\.id.rawValue) == ["_inverse_Person_car", "_inverse_Employee_car"])
    #expect(carEntity.relationships.first?.type == .toMany)
    // Employee's table carries Person's properties too.
    let employee = try #require(stored.entities.first { $0.id.rawValue == "Employee" })
    #expect(employee.attributes.map(\.id.rawValue).contains("name"))
    #expect(stored.entities.contains { $0.id.rawValue == StoredName.metadataEntity })
    #expect(StoredName.propertyName(StoredName.key("ID")) == "ID")
    #expect(StoredName.keyPath("owner.id") == "owner._property_id")
}

// MARK: - Compiled models

/// A model archive laid out as the model compiler writes one: Person with
/// name, age (default 7) and a to-many cascade pets; Pet (abstract) with a
/// to-one deny owner; Dog inherits from Pet.
func sampleModelArchive() -> [UInt8] {
    let builder = ArchiveBuilder()
    let model = builder.reserve()
    let person = builder.reserve(), pet = builder.reserve(), dog = builder.reserve()
    let pets = builder.reserve(), owner = builder.reserve()
    let entityClass = ["NSEntityDescription", "NSObject"]
    let attributeClass = ["NSAttributeDescription", "NSPropertyDescription", "NSObject"]
    let relationshipClass = ["NSRelationshipDescription", "NSPropertyDescription", "NSObject"]
    let personName = builder.add(.string("Person")), petName = builder.add(.string("Pet")), dogName = builder.add(.string("Dog"))
    let nameKey = builder.add(.string("name")), ageKey = builder.add(.string("age"))
    let petsKey = builder.add(.string("pets")), ownerKey = builder.add(.string("owner"))
    let name = builder.add(builder.object(attributeClass, [
        ("NSPropertyName", .uid(nameKey)), ("NSAttributeType", .integer(700)), ("NSEntity", .uid(person)),
        ("NSDefaultValue", .uid(builder.add(.string("Anon")))),
    ]))
    let age = builder.add(builder.object(attributeClass, [
        ("NSPropertyName", .uid(ageKey)), ("NSAttributeType", .integer(100)), ("NSIsOptional", .bool(true)),
        ("NSDefaultValue", .uid(builder.add(.integer(7)))), ("NSEntity", .uid(person)),
    ]))
    builder.set(pets, builder.object(relationshipClass, [
        ("NSPropertyName", .uid(petsKey)), ("NSIsOptional", .bool(true)), ("NSDeleteRule", .integer(2)),
        ("NSMaxCount", .integer(0)), ("NSDestinationEntity", .uid(pet)), ("NSInverseRelationship", .uid(owner)),
        ("NSEntity", .uid(person)),
    ]))
    builder.set(owner, builder.object(relationshipClass, [
        ("NSPropertyName", .uid(ownerKey)), ("NSDeleteRule", .integer(3)), ("NSMaxCount", .integer(1)),
        ("NSDestinationEntity", .uid(person)), ("NSInverseRelationship", .uid(pets)), ("NSEntity", .uid(pet)),
    ]))
    builder.set(person, builder.object(entityClass, [
        ("NSEntityName", .uid(personName)), ("NSClassNameForEntity", .uid(personName)), ("NSSuperentity", .uid(0)),
        ("NSProperties", .uid(builder.add(builder.dictionary([(nameKey, name), (ageKey, age), (petsKey, pets)])))),
        ("NSManagedObjectModel", .uid(model)),
    ]))
    builder.set(pet, builder.object(entityClass, [
        ("NSEntityName", .uid(petName)), ("NSIsAbstract", .bool(true)),
        ("NSProperties", .uid(builder.add(builder.dictionary([(ownerKey, owner)])))),
    ]))
    builder.set(dog, builder.object(entityClass, [
        ("NSEntityName", .uid(dogName)), ("NSClassNameForEntity", .uid(dogName)), ("NSSuperentity", .uid(pet)),
        ("NSProperties", .uid(builder.add(builder.dictionary([])))),
    ]))
    builder.set(model, builder.object(["NSManagedObjectModel", "NSObject"], [
        ("NSEntities", .uid(builder.add(builder.dictionary([(personName, person), (petName, pet), (dogName, dog)])))),
    ]))
    return builder.bytes()
}

@Test func compiledModelArchiveDecodes() throws {
    let model = try ManagedModel(archive: sampleModelArchive())
    #expect(model.entities.map(\.name) == ["Person", "Pet", "Dog"])
    let person = try #require(model.entity(named: "Person"))
    #expect(person.className == "Person")
    #expect(person.superentityName == nil)
    let name = try #require(model.property(named: "name", in: "Person")?.attribute)
    #expect(name.kind == .string && !name.isOptional && name.defaultValue == .string("Anon"))
    let age = try #require(model.property(named: "age", in: "Person")?.attribute)
    #expect(age.kind == .integer16 && age.isOptional && age.defaultValue == .int16(7))
    let pets = try #require(model.property(named: "pets", in: "Person")?.relationship)
    #expect(pets.isToMany && pets.deleteRule == .cascade && pets.destinationEntity == "Pet" && pets.inverseName == "owner")
    let owner = try #require(model.property(named: "owner", in: "Dog")?.relationship)
    #expect(!owner.isToMany && owner.deleteRule == .deny && !owner.isOptional)
    #expect(model.entity(named: "Pet")?.isAbstract == true)
    #expect(model.entity(named: "Pet")?.className == "NSManagedObject")
    #expect(model.isEntity("Dog", kindOf: "Pet"))
}

@Test func nonArchivesAreRejected() {
    #expect(throws: (any Error).self) { try ManagedModel(archive: Array("not a plist at all, really not".utf8)) }
    let empty = ArchiveBuilder().bytes()
    #expect(throws: ModelFileError.noModel) { try ManagedModel(archive: empty) }
}

@Test func modelDirectoriesResolveTheCurrentVersion() throws {
    let directory = try Fixtures.temporaryDirectory()
    defer { try? FileManager.default.removeItem(at: directory) }
    let bundle = directory.appendingPathComponent("Shop.momd")
    try FileManager.default.createDirectory(at: bundle, withIntermediateDirectories: true)
    let bytes = Data(sampleModelArchive())
    try bytes.write(to: bundle.appendingPathComponent("Shop.mom"))
    try bytes.write(to: bundle.appendingPathComponent("Shop 2.mom"))
    #expect(ModelFiles.compiledModel(at: bundle.path) == bundle.path + "/Shop.mom")
    let info = PropertyListWriter.write(.dictionary([(.string("NSManagedObjectModel_CurrentVersionName"), .string("Shop 2"))]))
    try Data(info).write(to: bundle.appendingPathComponent("VersionInfo.plist"))
    #expect(ModelFiles.compiledModel(at: bundle.path) == bundle.path + "/Shop 2.mom")
    try bytes.write(to: directory.appendingPathComponent("Other.mom"))
    #expect(ModelFiles.models(inDirectory: directory.path).count == 2)
    let loaded = try ManagedModel(contentsOf: bundle)
    #expect(loaded.entity(named: "Dog") != nil)
    #expect(ModelFiles.compiledModel(at: directory.appendingPathComponent("x.txt").path) == nil)
    #expect(throws: ModelFileError.self) { try ManagedModel(contentsOf: directory.appendingPathComponent("x.txt")) }
    // Two copies of the same entities merge into one set.
    #expect(ManagedModel.merged(inDirectory: directory).entities.count == 3)
}

#if os(macOS)
import Foundation

/// Compiles a model description with the model compiler, when one is
/// installed, and reads the result: black-box confirmation of the layout
/// the hand-built archive above follows.
@Test func modelCompilerOutputDecodes() throws {
    guard FileManager.default.fileExists(atPath: "/usr/bin/xcrun") else { return }
    let directory = try Fixtures.temporaryDirectory()
    defer { try? FileManager.default.removeItem(at: directory) }
    let source = directory.appendingPathComponent("Sample.xcdatamodel")
    try FileManager.default.createDirectory(at: source, withIntermediateDirectories: true)
    let contents = """
    <?xml version="1.0" encoding="UTF-8" standalone="yes"?>
    <model type="com.apple.IDECoreDataModeler.DataModel" documentVersion="1.0" minimumToolsVersion="Automatic" sourceLanguage="Swift">
        <entity name="Person" representedClassName="Person">
            <attribute name="name" attributeType="String" defaultValueString="Anon"/>
            <attribute name="age" optional="YES" attributeType="Integer 16" defaultValueString="7" usesScalarValueType="YES"/>
            <attribute name="scratch" optional="YES" transient="YES" attributeType="String"/>
            <relationship name="pets" optional="YES" toMany="YES" deletionRule="Cascade" destinationEntity="Pet" inverseName="owner" inverseEntity="Pet"/>
        </entity>
        <entity name="Employee" representedClassName="Employee" parentEntity="Person">
            <attribute name="salary" optional="YES" attributeType="Double" defaultValueString="0.0" usesScalarValueType="YES"/>
        </entity>
        <entity name="Pet" representedClassName="Pet">
            <relationship name="owner" maxCount="1" deletionRule="Deny" destinationEntity="Person" inverseName="pets" inverseEntity="Person"/>
        </entity>
    </model>
    """
    try Data(contents.utf8).write(to: source.appendingPathComponent("contents"))
    let output = directory.appendingPathComponent("Sample.mom")
    let process = Process()
    process.executableURL = URL(fileURLWithPath: "/usr/bin/xcrun")
    process.arguments = ["momc", source.path, output.path]
    process.standardError = FileHandle.nullDevice
    process.standardOutput = FileHandle.nullDevice
    try process.run()
    process.waitUntilExit()
    guard process.terminationStatus == 0, FileManager.default.fileExists(atPath: output.path) else { return }
    let model = try ManagedModel(contentsOf: output)
    #expect(Set(model.entities.map(\.name)) == ["Person", "Employee", "Pet"])
    #expect(model.entity(named: "Employee")?.superentityName == "Person")
    let name = try #require(model.property(named: "name", in: "Employee")?.attribute)
    #expect(!name.isOptional && name.defaultValue == .string("Anon") && name.kind == .string)
    #expect(model.property(named: "age", in: "Person")?.attribute?.defaultValue == .int16(7))
    #expect(model.property(named: "scratch", in: "Person")?.isTransient == true)
    let pets = try #require(model.property(named: "pets", in: "Person")?.relationship)
    #expect(pets.isToMany && pets.deleteRule == .cascade && pets.inverseName == "owner" && pets.destinationEntity == "Pet")
    let owner = try #require(model.property(named: "owner", in: "Pet")?.relationship)
    #expect(!owner.isToMany && owner.deleteRule == .deny && !owner.isOptional)
}
#endif
