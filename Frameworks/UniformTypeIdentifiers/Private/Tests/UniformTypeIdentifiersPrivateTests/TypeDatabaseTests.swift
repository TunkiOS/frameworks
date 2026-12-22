import Testing
@testable import UniformTypeIdentifiersPrivate

// Expected values were read through UTType's public interface on macOS 27.

private let database = TypeDatabase()

private func identifier(extension tag: String, conformingTo type: String? = "public.data") -> String? {
    database.type(tag: tag, tagClass: TagClass.filenameExtension, conformingTo: type)?.identifier
}

@Suite struct SystemTypeTests {
    @Test func everyTypeConformsToDeclaredTypesBeforeIt() {
        var seen: Set<String> = []
        for record in systemTypes {
            for parent in record.conformsTo { #expect(seen.contains(parent), "\(record.identifier): \(parent)") }
            #expect(seen.insert(record.identifier).inserted, "\(record.identifier) twice")
        }
    }

    @Test func supertypesAreFollowedAllTheWay() throws {
        let bundle = try #require(database.type("com.apple.application-bundle"))
        #expect(Set(database.supertypes(of: bundle).map(\.identifier)) == [
            "com.apple.application", "com.apple.bundle", "com.apple.localizable-name-bundle", "com.apple.package",
            "public.directory", "public.executable", "public.item"])
    }

    @Test func aTypeConformsToItselfButIsNotItsOwnSubtype() throws {
        let text = try #require(database.type("PUBLIC.text"))
        #expect(text.identifier == "public.text")
        #expect(database.conforms(text, to: "public.TEXT"))
        #expect(!database.isSubtype(text, of: "public.text"))
        #expect(database.isSubtype(text, of: "public.data"))
        #expect(!database.conforms(text, to: "public.plain-text"))
    }

    @Test func publicTypes() {
        #expect(database.type("public.text")?.isPublic == true)
        #expect(database.type("com.adobe.pdf")?.isPublic == false)
        #expect(database.type("com.adobe.pdf")?.preferredMIMEType == "application/pdf")
    }
}

@Suite struct TagTests {
    @Test func aTagLeadsToThePreferredType() {
        #expect(identifier(extension: "TXT") == "public.plain-text")
        #expect(identifier(extension: "mp4") == "public.mpeg-4")
        #expect(identifier(extension: "plist") == "com.apple.property-list")
        #expect(database.type(tag: "IMAGE/PNG", tagClass: TagClass.mimeType, conformingTo: nil)?.identifier == "public.png")
        #expect(database.type(tag: "TEXT", tagClass: TagClass.osType, conformingTo: nil)?.identifier == "com.apple.traditional-mac-plain-text")
    }

    @Test func theConformingTypeChoosesBetweenTypes() {
        #expect(identifier(extension: "app") == "com.apple.application-file")
        #expect(identifier(extension: "app", conformingTo: "public.directory") == "com.apple.application-bundle")
        #expect(identifier(extension: "rtfd", conformingTo: "com.apple.package") == "com.apple.rtfd")
        #expect(identifier(extension: "rtfd")?.hasPrefix("dyn.") == true)
    }

    @Test(arguments: ["", ".txt", "a.b", "tar.gz", "a/b"]) func notAnExtension(_ tag: String) {
        #expect(identifier(extension: tag) == nil)
    }

    @Test(arguments: ["", "garbage"]) func notAMIMEType(_ tag: String) {
        #expect(database.type(tag: tag, tagClass: TagClass.mimeType, conformingTo: nil) == nil)
    }

    @Test func everyTypeWithATag() {
        #expect(database.types(tag: "mp4", tagClass: TagClass.filenameExtension, conformingTo: nil).map(\.identifier)
            == ["public.mpeg-4", "public.mpeg-4-audio"])
        #expect(database.types(tag: "", tagClass: TagClass.filenameExtension, conformingTo: nil).isEmpty)
        #expect(database.types(tag: "zzqq", tagClass: TagClass.filenameExtension, conformingTo: nil).map(\.identifier) == ["dyn.age81y8xvse"])
    }
}

@Suite struct IdentifierTests {
    @Test(arguments: ["", "a", "not valid!", "com.example_x", "-a.b", "é.b", "dyn.", "com.example.nope"]) func unknown(_ identifier: String) {
        #expect(database.type(identifier) == nil)
    }

    @Test func undeclaredTypesAreGivenWhenAskedFor() throws {
        let type = try #require(database.type("com.example.nope", allowUndeclared: true))
        #expect(!type.isDeclared && !type.isDynamic && database.supertypes(of: type).isEmpty)
        for identifier in ["", "a", "not valid!", "com.example_x", "-a.b"] { #expect(database.type(identifier, allowUndeclared: true) == nil) }
    }

    @Test func undeclaredConstantTypesConformToNothing() {
        let type = database.constantType("com.example.nope")
        #expect(type.isDeclared && !type.isDynamic && database.supertypes(of: type).isEmpty)
        #expect(database.constantType("public.text").description == "text")
    }

    @Test func debugSummary() {
        #expect(database.type("public.text")?.debugSummary == "public.text (not dynamic, declared)")
        #expect(database.type("dyn.age81y8xvse")?.debugSummary == "dyn.age81y8xvse (dynamic, not declared)")
    }
}

@Suite struct DynamicIdentifierTests {
    @Test(arguments: [
        ("zzqq", TagClass.filenameExtension, "public.data", "dyn.ah62d4rv4ge81y8xvse"),
        ("a1", TagClass.filenameExtension, "public.data", "dyn.ah62d4rv4ge80cqk"),
        ("zzqq", TagClass.filenameExtension, "public.image", "dyn.ah62d4uv4ge81y8xvse"),
        ("zzqq", TagClass.filenameExtension, "public.directory", "dyn.ah62d4vm4ge81y8xvse"),
        ("zzqq", TagClass.filenameExtension, "public.plain-text", "dyn.ah62d4sb4ge81y8xvse"),
        ("zzqq", TagClass.filenameExtension, "public.archive", "dyn.ah62d46dzqm0gw23sqf3gg4dms3wxyqm7tm7hc6k"),
        ("application/x-zzqq", TagClass.mimeType, "public.data", "dyn.ah62d4rv4gq80c6durvy0g2pyrf106p52fz7hy6pv"),
        ("text/html; charset=utf-8", TagClass.mimeType, "public.data", "dyn.ah62d4rv4gq81k3p2su10u7drru7wa25kqf3hg3pypu81n7dgfy6a"),
        ("zZ9q", TagClass.osType, nil, "dyn.agk81y0v3se"),
        ("MyPB", TagClass.pasteboardType, nil, "dyn.agu8y48nukk"),
        ("zzqq", "com.example.tag", nil, "dyn.aqr104pxftbu046dqqy1hk2phhz7hy6pv"),
    ] as [(String, String, String?, String)])
    func dynamicIdentifiersMatchTheSystem(tag: String, tagClass: String, type: String?, identifier: String) throws {
        let made = try #require(database.type(tag: tag, tagClass: tagClass, conformingTo: type))
        #expect(made.identifier == identifier)
        #expect(made.isDynamic && !made.isDeclared && !made.isPublic)
        #expect(database.type(identifier) == made)
    }

    @Test(arguments: ["a:b", "a=b", "a,b", "a\\b", "é", "a?b"]) func tagsWithSeparatorsAreReadBack(_ tag: String) throws {
        let made = try #require(database.type(tag: tag, tagClass: TagClass.osType, conformingTo: nil))
        #expect(database.type(made.identifier)?.tags == [TagClass.osType: [tag]])
    }

    @Test(arguments: ["dyn.zzz", "dyn.a", "dyn.b", "DYN.AGE81Y8XVSE"]) func identifiersWithoutATag(_ identifier: String) throws {
        let type = try #require(database.type(identifier))
        #expect(type.isDynamic && type.tags.isEmpty && type.conformsTo.isEmpty)
    }
}

@Suite struct FileNameTests {
    @Test(arguments: [
        ("public.plain-text", "a", "txt"), ("public.plain-text", "a.txt", nil), ("public.plain-text", "a.TXT", nil),
        ("public.plain-text", "a.c", nil), ("public.plain-text", "a.png", "txt"), ("public.plain-text", "a.", "txt"),
        ("public.plain-text", "b/a", "txt"), ("public.html", "a.htm", nil), ("public.xml", "a.svg", nil),
        ("public.data", "a", nil), ("public.image", "a.txt", nil), ("com.apple.application-bundle", "a.app", nil),
        ("dyn.ah62d4rv4ge81y8xvse", "a.txt", "zzqq"),
    ] as [(String, String, String?)])
    func extensionToAppend(type: String, name: String, expected: String?) throws {
        #expect(database.extensionToAppend(to: name, for: try #require(database.type(type))) == expected)
    }
}

@Suite struct DeclarationTests {
    @Test func aBundlesTypesJoinTheSystems() throws {
        let database = TypeDatabase()
        database.declare(TypeRecord.declarations(in: [
            "UTExportedTypeDeclarations": [["UTTypeIdentifier": "com.example.note", "UTTypeConformsTo": "public.plain-text",
                                            "UTTypeDescription": "Note", "UTTypeVersion": "3", "UTTypeReferenceURL": "https://example.com",
                                            "UTTypeTagSpecification": ["public.filename-extension": ["note", "nt"], "public.mime-type": "text/x-note"]]],
            "UTImportedTypeDeclarations": [["UTTypeIdentifier": "public.text", "UTTypeDescription": "mine"], ["UTTypeConformsTo": "public.data"]],
        ] as [String: Any]))
        let note = try #require(database.type(tag: "nt", tagClass: TagClass.filenameExtension, conformingTo: "public.data"))
        #expect(note.identifier == "com.example.note" && note.version == 3 && note.referenceURL == "https://example.com")
        #expect(note.preferredFilenameExtension == "note" && note.preferredMIMEType == "text/x-note")
        #expect(database.conforms(note, to: "public.data"))
        #expect(database.type("public.text")?.description == "text")
    }
}
