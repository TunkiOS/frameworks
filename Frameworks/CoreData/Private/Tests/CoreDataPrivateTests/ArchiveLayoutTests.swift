import Testing
@testable import CoreDataPrivate

// The archive layout, as archives of the system framework and its model compiler show it.

@Test func archiveKeysAreTheCompilersNames() {
    #expect(ArchiveKey.entities.rawValue == "NSEntities")
    #expect(ArchiveKey.className.rawValue == "NSClassNameForEntity")
    #expect(ArchiveKey.destinationEntityName.rawValue == "_NSDestinationEntityName")
    #expect(ArchiveKey.uniquenessConstraints.rawValue == "NSUniqueTuples")
    #expect(Set(ArchiveKey.allCases.map(\.rawValue)).count == ArchiveKey.allCases.count)
}

@Test func renamingIdentifiersDefaultToTheName() {
    #expect(ArchiveLayout.archivedRenamingIdentifier(nil, name: "title") == "title")
    #expect(ArchiveLayout.archivedRenamingIdentifier("old", name: "title") == "old")
    #expect(ArchiveLayout.renamingIdentifier(archived: "title", name: "title") == nil)
    #expect(ArchiveLayout.renamingIdentifier(archived: "old", name: "title") == "old")
}

@Test func valueClassNamesFollowTheType() {
    #expect(ArchiveLayout.valueClassName(forAttributeType: 300) == "NSNumber")
    #expect(ArchiveLayout.valueClassName(forAttributeType: 700) == "NSString")
    #expect(ArchiveLayout.valueClassName(forAttributeType: 1800) == nil)
    #expect(ArchiveLayout.explicitValueClassName(archived: "NSString", attributeType: 700) == nil)
    #expect(ArchiveLayout.explicitValueClassName(archived: "NSArray", attributeType: 1800) == "NSArray")
    #expect(ArchiveLayout.deleteRule(code: 2) == .cascade)
    #expect(ArchiveLayout.deleteRule(code: 99) == .nullify)
}
