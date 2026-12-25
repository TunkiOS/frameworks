import Testing
import MetadataPrivate

@Suite struct SchemaTests {
    // Observed on macOS 27.0 through MDSchemaCopyMetaAttributesForAttribute.
    @Test func kinds() {
        #expect(Schema.info(for: "kMDItemFSName")?.name == "kMDItemFSName")
        #expect(Schema.info(for: "kMDItemFSName")?.kind == .string)
        #expect(Schema.info(for: "kMDItemFSName")?.isMultiValued == false)
        #expect(Schema.info(for: "kMDItemTitle")?.kind == .string)
        #expect(Schema.info(for: "kMDItemAuthors")?.kind == .string)
        #expect(Schema.info(for: "kMDItemAuthors")?.isMultiValued == true)
        #expect(Schema.info(for: "kMDItemFSSize")?.kind == .number)
        #expect(Schema.info(for: "kMDItemPixelWidth")?.kind == .number)
        #expect(Schema.info(for: "kMDItemDurationSeconds")?.kind == .number)
        #expect(Schema.info(for: "kMDItemContentCreationDate")?.kind == .date)
        #expect(Schema.info(for: "kMDItemStreamable")?.kind == .flag)
        #expect(Schema.info(for: "kMDItemStreamable")?.isMultiValued == false)
    }

    @Test func unknownNames() {
        #expect(Schema.info(for: "org.example.bogus") == nil)
        #expect(Schema.info(for: "") == nil)
        #expect(Schema.info(for: "kmditemfsname") == nil)
        #expect(Schema.displayName(for: "org.example.bogus") == nil)
    }

    @Test func names() {
        let names = Schema.names
        #expect(names.count == 149)
        #expect(names == names.sorted())
        #expect(Set(names).count == names.count)
        #expect(names.contains("kMDItemFSName") && names.contains("kMDItemTitle"))
        #expect(names.allSatisfy { Schema.info(for: $0)?.name == $0 })
    }

    @Test func displayNames() {
        #expect(Schema.displayName(for: "kMDItemTitle") == "Title")
        #expect(Schema.displayName(for: "kMDItemContentCreationDate") == "Content Creation Date")
        #expect(Schema.displayName(for: "kMDItemFSName") == "FS Name")
        #expect(Schema.displayName(for: "kMDItemPixelWidth") == "Pixel Width")
        #expect(Schema.displayName(for: "kMDItemISOSpeed") == "ISO Speed")
        #expect(Schema.displayName(for: "kMDItemEXIFVersion") == "EXIF Version")
        #expect(Schema.names.allSatisfy { !(Schema.displayName(for: $0) ?? "").isEmpty })
    }
}
