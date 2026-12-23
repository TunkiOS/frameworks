import Foundation
import Testing
@testable import SecurityPrivate

private func password(_ account: String, _ data: String = "secret", _ more: [String: ItemValue] = [:]) -> KeychainItem {
    KeychainItem(itemClass: ItemKey.genericPassword, attributes: [ItemKey.account: .string(account), ItemKey.service: .string("s")].merging(more) { $1 }, data: Data(data.utf8))
}

private func query(_ attributes: [String: ItemValue] = [:], _ itemClass: String? = ItemKey.genericPassword) -> ItemQuery { ItemQuery(itemClass: itemClass, attributes: attributes) }

private func list(_ items: KeychainItem...) -> ItemList {
    var list = ItemList()
    for item in items {
        var item = item
        #expect(list.add(&item, group: "g", time: 0) == 0)
    }
    return list
}

@Test func addingItems() throws {
    var items = list(password("a"), password("b"))
    var same = password("a", "other"), elsewhere = password("a", "other", [ItemKey.group: .string("h")]), unknown = KeychainItem(itemClass: "zzzz", attributes: [:], data: nil)
    #expect(items.add(&same, group: "g", time: 1) == ItemStatus.duplicate && items.items.count == 2)
    #expect(items.add(&elsewhere, group: "g", time: 1) == 0 && elsewhere.id == 3)
    #expect(items.add(&unknown, group: "g", time: 1) == ItemStatus.parameter)
    let item = items.items[0]
    #expect(item.attributes[ItemKey.group] == .string("g") && item.attributes[ItemKey.accessible] == .string("ak") && item.attributes[ItemKey.created] == .date(0))
}

@Test func findingItems() throws {
    let items = list(password("a"), password("b"), password("c", "x", [ItemKey.synchronizable: .flag(true)]))
    #expect(items.find(query())?.count == 2)
    #expect(items.find(query([ItemKey.account: .data(Data("b".utf8))]))?.map(\.id) == [2])
    var all = query(), only = query(), reference = query([:], nil)
    (all.synchronizing, only.synchronizing, reference.persistentReference) = (.any, .only, items.items[2].persistentReference)
    #expect(items.find(all)?.count == 3 && items.find(only)?.map(\.id) == [3] && items.find(reference)?.map(\.id) == [3])
    reference.persistentReference = Data("junk".utf8)
    #expect(items.find(reference) == [])
    #expect(items.find(query([:], nil)) == nil && items.find(query([:], "zzzz")) == nil && items.find(query([ItemKey.label: .string("x")])) == [])
}

@Test func changingItems() {
    var items = list(password("a"), password("b"))
    let before = items
    #expect(items.update(query([ItemKey.account: .string("a")]), attributes: [ItemKey.account: .string("b")], data: nil, time: 5) == ItemStatus.duplicate)
    #expect(items.update(query(), attributes: [ItemKey.account: .string("c")], data: nil, time: 5) == ItemStatus.duplicate)
    #expect(items.update(query([ItemKey.account: .string("z")]), attributes: [:], data: nil, time: 5) == ItemStatus.notFound)
    #expect(items == before)
    #expect(items.update(query([ItemKey.account: .string("a")]), attributes: [ItemKey.label: .string("l")], data: Data([1]), time: 5) == 0)
    #expect(items.items[0].data == Data([1]) && items.items[0].attributes[ItemKey.modified] == .date(5) && items.items[1] == before.items[1])
    #expect(items.delete(query([ItemKey.account: .string("a")])) == 0 && items.delete(query([ItemKey.account: .string("a")])) == ItemStatus.notFound)
    #expect(items.delete(query()) == 0 && items.items.isEmpty)
}

@Test func keysAndCertificatesAsItems() throws {
    let file = try PKCS12(Samples.data("identity"), password: "secret"), key = file.keys[0].value, certificate = file.certificates[0].value
    let items = list(KeychainItem(itemClass: ItemKey.key, attributes: KeychainItem.attributes(of: key).merging([ItemKey.tag: .data(Data("t".utf8))]) { $1 }, data: key.external),
                     KeychainItem(itemClass: ItemKey.certificate, attributes: KeychainItem.attributes(of: certificate), data: certificate.der))
    #expect(items.items[0].keyMaterial?.external == key.external && items.items[1].keyMaterial == nil)
    #expect(items.identities(query([:], ItemKey.identity)).count == 1)
    #expect(items.identities(query([ItemKey.tag: .data(Data("t".utf8))], ItemKey.identity)).first?.certificate.id == 2)
    #expect(items.identities(query([ItemKey.tag: .data(Data("u".utf8))], ItemKey.identity)).isEmpty)
    let bare = KeychainItem(itemClass: ItemKey.key, attributes: [ItemKey.keyType: .string("73")], data: key.publicKey.external)
    #expect(bare.keyMaterial?.isPrivate == false)
}

@Test func filesOfItems() throws {
    let directory = NSTemporaryDirectory() + UUID().uuidString, store = ItemStore(directory: directory), path = directory + "/Items.json"
    defer { try? FileManager.default.removeItem(atPath: directory) }
    #expect(store.access { $0.items.count } == 0)
    #expect(!FileManager.default.fileExists(atPath: path))
    var item = password("a")
    #expect(store.access { $0.add(&item, group: "g", time: 0) } == 0)
    #expect(ItemStore(directory: directory).access { $0.items } == [item])
    let attributes = try FileManager.default.attributesOfItem(atPath: path)
    #expect((attributes[.posixPermissions] as? NSNumber)?.intValue == 0o600)
    // A damaged file isn't replaced.
    try Data("{".utf8).write(to: URL(fileURLWithPath: path))
    #expect(store.access { $0.add(&item, group: "g", time: 0) } == nil)
    #expect(try Data(contentsOf: URL(fileURLWithPath: path)) == Data("{".utf8))
}

@Test func manyWritersAtOnce() async throws {
    let directory = NSTemporaryDirectory() + UUID().uuidString, store = ItemStore(directory: directory)
    defer { try? FileManager.default.removeItem(atPath: directory) }
    await withTaskGroup(of: Void.self) { group in
        for number in 0..<20 {
            group.addTask {
                var item = password(String(number))
                #expect(store.access { $0.add(&item, group: "g", time: 0) } == 0)
            }
        }
    }
    #expect(store.access { Set($0.items.map(\.id)).count } == 20)
}

@Test func attributesAsBytes() {
    func word(_ value: UInt32) -> Data { withUnsafeBytes(of: value) { Data($0) } }
    let code = FourCharacters.code
    #expect(code("acct") == 0x6163_6374 && FourCharacters.text(0x6163_6374) == "acct" && code("ab") == 0x6162_0000)
    let item = KeychainItem(itemClass: ItemKey.internetPassword, attributes: [
        "acct": .string("me"), "ptcl": .string("htps"), "port": .number(443), "invi": .flag(true), "cdat": .date(0), "atyp": .string("dflt"), "gena": .data(Data([1, 2])),
    ], data: nil)
    #expect(LegacyAttribute.bytes(item, code("acct")) == Data("me".utf8) && LegacyAttribute.bytes(item, code("ptcl")) == word(code("htps")))
    #expect(LegacyAttribute.bytes(item, code("port")) == word(443) && LegacyAttribute.bytes(item, code("invi")) == word(1))
    #expect(LegacyAttribute.bytes(item, code("cdat")) == Data("20010101000000Z\0".utf8) && LegacyAttribute.bytes(item, code("labl")) == nil)
    #expect(LegacyAttribute.matches(item, code("acct"), Data("me\0".utf8)) && !LegacyAttribute.matches(item, code("acct"), Data("you".utf8)))
    #expect(LegacyAttribute.matches(item, code("port"), Data([0xbb, 1])) && LegacyAttribute.matches(item, code("ptcl"), word(0)))
    #expect(LegacyAttribute.matches(item, code("cdat"), word(3_061_152_000)) && !LegacyAttribute.matches(item, code("cdat"), word(3_061_152_001)))
    #expect(LegacyAttribute.matches(item, code("atyp"), Data("dflt".utf8)) && LegacyAttribute.matches(item, code("gena"), Data([1, 2])))
    #expect(LegacyAttribute.value(code("ptcl"), word(code("http")))?.value == .string("http") && LegacyAttribute.value(code("cdat"), Data()) == nil)
    #expect(LegacyAttribute.value(code("invi"), word(1))?.value == .flag(true) && LegacyAttribute.value(code("port"), Data([1, 2, 3])) == nil)
    for number in [LegacyItemClass.internetPassword, LegacyItemClass.genericPassword, LegacyItemClass.certificate, LegacyItemClass.publicKey, LegacyItemClass.privateKey] {
        let names = LegacyItemClass.names(number)!
        #expect(LegacyItemClass.code(KeychainItem(itemClass: names.itemClass, attributes: names.keyClass.map { [ItemKey.keyClass: .string($0)] } ?? [:], data: nil)) == number)
    }
}

@Test func datesAsText() {
    #expect(LegacyAttribute.zulu(0) == "20010101000000Z" && LegacyAttribute.zulu(-1) == "20001231235959Z")
    #expect(LegacyAttribute.zulu(1_546_300_799) == "20500101000000Z" || LegacyAttribute.zulu(1_546_300_799) == "20491231235959Z")
    // Every day for a while, there and back.
    for day in stride(from: -40_000.0, to: 80_000, by: 1) {
        let time = day * 86400 + 12_345, text = LegacyAttribute.zulu(time)
        #expect(DERElement(Data(DER.element(0x18, [UInt8](text.utf8))))?.time == time)
    }
}
