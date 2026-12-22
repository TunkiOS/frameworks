import Testing
@testable import CloudKitPrivate

@Suite struct NameTests {
    @Test func identifiersAreAnyTextOfSomeLength() {
        #expect(CloudName.problem(with: nil, called: "zoneName", rule: .identifier) == "zoneName can not be nil")
        #expect(CloudName.problem(with: "", called: "zoneName", rule: .identifier) == "zoneName can not be empty")
        #expect(CloudName.problem(with: String(repeating: "a", count: 256), called: "zoneName", rule: .identifier)?.hasSuffix("is too long") == true)
        for name in ["_a", "é", "a b", String(repeating: "a", count: 255)] { #expect(CloudName.problem(with: name, called: "", rule: .identifier) == nil) }
    }

    @Test func symbolsAreLettersDigitsAndUnderscores() {
        for name in ["Note", "_a", "a1", "cloudkit.share", "recordID"] { #expect(CloudName.problem(with: name, called: "recordType", rule: .symbol) == nil) }
        for name in ["a b", "1a", "é", "a.b", "a-b", "cloudkit."] {
            #expect(CloudName.problem(with: name, called: "recordType", rule: .symbol) == "recordType (\(name)) contains invalid characters")
        }
    }

    @Test func fieldsAreNotNamedAsProperties() {
        #expect(CloudName.problem(with: "recordID", called: "recordKey", rule: .field) == "\"recordID\" is a reserved key name")
        for name in ["share", "parent", "___parent", "self", "cloudkit.title"] { #expect(CloudName.problem(with: name, called: "", rule: .field) == nil) }
    }

    // As -[CKRecord allTokens] was observed to be on macOS 27.0, but for the order.
    @Test func textIsSplitInTokens() {
        #expect(CloudName.tokens(in: "Hello world, Foo-bar isn't hello 42 the") == ["hello", "world", ",", "foo", "-", "bar", "isn't", "42", "the"])
        #expect(CloudName.tokens(in: "Éa_b x@y.z") == ["éa_b", "x", "@", "y.z"])
        #expect(CloudName.tokens(in: " end. ") == ["end", "."])
    }
}

@Suite struct RecordFieldsTests {
    @Test func changesAreKept() {
        var fields = RecordFields<Int>()
        #expect(fields.set(1, for: "b", in: .plain) == nil)
        #expect(fields.set(2, for: "a", in: .plain) == nil)
        #expect(fields.set(nil, for: "b", in: .plain) == nil)
        #expect(fields.set(nil, for: "never", in: .plain) == nil)
        #expect(fields.keys(encryptedOnly: false) == ["a"] && fields.changedKeys(encryptedOnly: false) == ["b", "a", "never"])
        #expect(fields["a", .plain] == 2 && fields["b", .plain] == nil)
    }

    @Test func fieldsArePlainOrEncrypted() {
        var fields = RecordFields<Int>()
        _ = fields.set(1, for: "n", in: .plain)
        _ = fields.set(2, for: "secret", in: .encrypted)
        #expect(fields["secret", .plain] == nil && fields["secret", .encrypted] == 2)
        #expect(fields.keys(encryptedOnly: false) == ["n", "secret"] && fields.keys(encryptedOnly: true) == ["secret"])
        #expect(fields.changedKeys(encryptedOnly: true) == ["secret"])
        #expect(fields.set(3, for: "secret", in: .plain)?.contains("same key secret") == true)
        #expect(fields.set(3, for: "n", in: .encrypted) != nil)
        #expect(fields.set(3, for: "a b", in: .plain) != nil)
        #expect(fields.set(nil, for: "n", in: .plain) == nil && fields.set(3, for: "n", in: .encrypted) == nil)
    }

    @Test func anArchiveHasThemAll() {
        let fields = RecordFields(plain: ["a": 1], encrypted: ["s": 2], changes: ["a", "gone", "s"])
        #expect(fields.keys(encryptedOnly: false) == ["a", "s"] && fields.changedKeys(encryptedOnly: false) == ["a", "gone", "s"])
        #expect(fields.changedKeys(encryptedOnly: true) == ["s"])
    }

    @Test func valuesAreOfFewKinds() {
        typealias Fields = RecordFields<Int>
        #expect(Fields.problem(with: .simple, called: "NSString", in: .encrypted) == nil && Fields.problem(with: .asset, called: "CKAsset", in: .plain) == nil)
        #expect(Fields.problem(with: .reference, called: "CKReference", in: .encrypted) == "Illegal value of type CKReference for the encrypted store")
        #expect(Fields.problem(with: .unsupported, called: "NSURL", in: .plain) == "Objects of class NSURL cannot be set on CKRecordValueStore")
        #expect(Fields.problem(withMembers: []) == nil && Fields.problem(withMembers: [(.simple, "NSString"), (.simple, "NSString")]) == nil)
        #expect(Fields.problem(withMembers: [(.simple, "NSString"), (.simple, "NSNumber")]) == "Array members can't be mixed class (NSNumber != NSString)")
        #expect(Fields.problem(withMembers: [(.array, "NSArray")])?.hasPrefix("Nested arrays") == true)
    }
}

// The values were observed on macOS 27.0, with these dictionaries.
@Suite struct PushPayloadTests {
    @Test func otherNotificationsAreNotCloudKits() {
        #expect(PushPayload([:]) == nil && PushPayload(["aps": ["alert": "x"]]) == nil)
        #expect(PushPayload(["ck": ["cid": "iCloud.x"]])?.kind == .unknown)
    }

    @Test func queries() throws {
        let part: [String: Any] = ["rid": "R", "zid": "Z", "zoid": "O", "fo": 1, "sid": "S", "dbs": 2]
        let payload = try #require(PushPayload(["ck": ["cid": "iCloud.x", "nid": "n1", "ckuserid": "_u", "qry": part]]))
        #expect(payload.kind == .query && payload.container == "iCloud.x" && payload.notification == "n1" && payload.subscriber == "_u")
        #expect(payload.record == "R" && payload.zone == "Z" && payload.owner == "O" && payload.subscription == "S")
        #expect(payload.reason == 1 && payload.scope == 1 && !payload.isPruned)
    }

    @Test func zonesAndDatabases() throws {
        let zone = try #require(PushPayload(["ck": ["fet": ["dbs": 1, "sid": "S", "zid": "Z", "zoid": "O"]]]))
        #expect(zone.kind == .zone && zone.scope == 2 && zone.zone == "Z")
        let database = try #require(PushPayload(["ck": ["met": ["dbs": 2, "sid": "S"]]]))
        #expect(database.kind == .database && database.scope == 1 && database.subscription == "S")
    }
}

@Suite struct SyncTests {
    @Test func scopes() {
        typealias Scope = SyncScope<String, Int>
        #expect(Scope.allBut([]).contains(zone: "a") && !Scope.allBut(["a"]).contains(zone: "a") && !Scope.zones([]).contains(zone: "a"))
        #expect(Scope.records([1]).contains(record: 1, in: "a") && !Scope.records([1]).contains(record: 2, in: "a"))
        #expect(Scope.zones(["a"]).contains(record: 1, in: "a") && !Scope.allBut(["a"]).contains(record: 1, in: "a"))
    }

    @Test func theLastChangeIsSent() {
        var pending = PendingChanges<Int, String>()
        pending.add("save 1", to: 1)
        pending.add("save 2", to: 2)
        pending.add("save 1", to: 1)
        #expect(pending.changes == ["save 2", "save 1"])
        pending.add("delete 2", to: 2)
        #expect(pending.changes == ["save 1", "delete 2"])
        pending.remove(from: 2) { $0 == "save 2" }
        #expect(pending.changes.count == 2)
        pending.remove(from: 2) { $0 == "delete 2" }
        #expect(pending.changes == ["save 1"])
    }

    @Test func requests() {
        #expect(CloudRequest.identifier(from: 0xAB) == "00000000000000AB" && CloudRequest.identifier(from: .max).count == 16)
        #expect(CloudRequest.defaultContainer(bundle: "a.b", process: "p") == "iCloud.a.b" && CloudRequest.defaultContainer(bundle: nil, process: "p") == "iCloud.p")
        #expect(CloudRequest.firesEver(options: 1) && !CloudRequest.firesEver(options: 8) && !CloudRequest.firesEver(options: 0))
    }
}
