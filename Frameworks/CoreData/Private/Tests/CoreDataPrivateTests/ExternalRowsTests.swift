#if canImport(FoundationEssentials)
import FoundationEssentials
#else
import Foundation
#endif
import Testing
import CoreModel
@testable import CoreDataPrivate

// Rows of stores a program keeps itself, imported into the engine's copy of the store.

@Test func externalIDsNameTheirRows() {
    let plain = ManagedObjectID.external(entityName: "Person", storeIdentifier: "S", row: "first")
    #expect(plain.uri == "x-coredata://S/Person/pfirst")
    #expect(ManagedObjectID.external(entityName: "Person", storeIdentifier: "S", row: "a/b c").uri == "x-coredata://S/Person/pa%2Fb%20c")
    #expect(ManagedObjectID.external(entityName: "Person", storeIdentifier: "S", row: "first", alternate: true).uri
            == "x-coredata://S/Person/rfirst")
}

@Test func importedRowsAreFetchedAndExported() throws {
    let coordinator = StoreCoordinator(model: Fixtures.model)
    let store = try coordinator.addStore(type: StoreType(rawValue: "Custom"), identifier: "CUSTOM")
    #expect(store.identifier == "CUSTOM")
    let ada = ManagedObjectID.external(entityName: "Person", storeIdentifier: "CUSTOM", row: "ada")
    let rex = ManagedObjectID.external(entityName: "Pet", storeIdentifier: "CUSTOM", row: "rex")
    try coordinator.importRows([
        ExternalRow(id: ada, attributes: ["name": .string("Ada"), "age": .int16(36)], relationships: ["pets": [rex]]),
        ExternalRow(id: rex, attributes: ["name": .string("Rex")], relationships: ["owner": [ada]]),
    ], into: store)
    let context = ObjectContext(coordinator: coordinator)
    let people = try context.objects(matching: ObjectFetchRequest(entityName: "Person"))
    #expect(people.map(Fixtures.name) == ["Ada"])
    let exported = try #require(try coordinator.exportRow(rex, from: store))
    #expect(exported.attributes["name"] == .string("Rex"))
    #expect(exported.relationships["owner"] == [ada])
    try coordinator.removeRows([rex], from: store)
    #expect(try coordinator.exportRow(rex, from: store) == nil)
}
