#if os(macOS)
import Foundation
import SecurityPrivate

// The interface of files of keychains, over the one place that items are in here. That is the default keychain, the only one in the list of
// those that are searched, and always unlocked.

/// What is behind a SecKeychainRef: the default keychain, or a file that nothing can be done with.
final class Keychain: SecurityObject {
    override class var type: CFTypeID { ObjectType.keychain }
    static let `default` = Keychain(NSHomeDirectory() + "/Library/Keychains/Items.json")
    let path: String
    init(_ path: String) { self.path = path }
    override func isEqual(_ object: Any?) -> Bool { (object as? Keychain)?.path == path }
    override var hash: Int { path.hashValue }

    /// Makes sure that a keychain, or one of an array, is the one that there is. None stands for it too.
    static func check(_ object: AnyObject?) throws {
        guard let object else { return }
        let all = (object as? [AnyObject]) ?? [object]
        guard all.allSatisfy({ $0 is Keychain }) else { throw Failure(errSecParam) }
        guard all.isEmpty || all.contains(where: { `default`.isEqual($0) }) else { throw Failure(-25294) }
    }
}

@_cdecl("SecKeychainOpen") public func openKeychain(_ path: UnsafePointer<CChar>?, _ result: Output) -> OSStatus {
    guard let path else { return errSecParam }
    result.give(Keychain(String(cString: path)))
    return errSecSuccess
}

@_cdecl("SecKeychainCopyDefault") public func copyDefaultKeychain(_ result: Output) -> OSStatus {
    result.give(Keychain.default)
    return errSecSuccess
}

@_cdecl("SecKeychainSetDefault") public func setDefaultKeychain(_ keychain: AnyObject?) -> OSStatus { status { try Keychain.check(keychain) } }

@_cdecl("SecKeychainCopySearchList") public func copySearchList(_ result: Output) -> OSStatus {
    result.give([Keychain.default] as NSArray)
    return errSecSuccess
}

@_cdecl("SecKeychainGetStatus") public func keychainStatus(_ keychain: AnyObject?, _ result: UnsafeMutablePointer<UInt32>?) -> OSStatus {
    status {
        try Keychain.check(keychain)
        // Unlocked, readable and writable.
        result?.pointee = 1 | 2 | 4
    }
}

@_cdecl("SecKeychainGetPath")
public func keychainPath(_ keychain: AnyObject?, _ length: UnsafeMutablePointer<UInt32>?, _ path: UnsafeMutablePointer<CChar>?) -> OSStatus {
    status {
        guard let length, let path, keychain == nil || keychain is Keychain else { throw Failure(errSecParam) }
        let bytes = Array((keychain as? Keychain ?? .default).path.utf8CString)
        guard bytes.count <= length.pointee else { throw Failure(-25301) }
        path.update(from: bytes, count: bytes.count)
        length.pointee = UInt32(bytes.count - 1)
    }
}

/// Whether the user may be asked, which nothing here does.
private let interaction = Guarded(true)

@_cdecl("SecKeychainSetUserInteractionAllowed") public func setInteractionAllowed(_ allows: DarwinBoolean) -> OSStatus {
    interaction.value = allows.boolValue
    return errSecSuccess
}
@_cdecl("SecKeychainGetUserInteractionAllowed") public func interactionAllowed(_ allows: UnsafeMutablePointer<DarwinBoolean>?) -> OSStatus {
    allows?.pointee = DarwinBoolean(interaction.value)
    return errSecSuccess
}

// Events of keychains aren't told to anyone, so that the callbacks are only kept to answer rightly.
private let callbacks = Guarded<Set<UInt>>([])

@_cdecl("SecKeychainAddCallback") public func addCallback(_ function: UnsafeRawPointer?, _ events: UInt32, _ context: UnsafeMutableRawPointer?) -> OSStatus {
    guard let function else { return errSecParam }
    return callbacks.access { $0.insert(UInt(bitPattern: function)).inserted } ? errSecSuccess : -25297
}
@_cdecl("SecKeychainRemoveCallback") public func removeCallback(_ function: UnsafeRawPointer?) -> OSStatus {
    callbacks.access { $0.remove(UInt(bitPattern: function)) } != nil ? errSecSuccess : -25298
}

// MARK: Attributes

/// An attribute as it is in memory, and the list of them.
private struct OldAttribute {
    var tag: UInt32, length: UInt32
    var data: UnsafeMutableRawPointer?
}
private struct OldAttributeList {
    var count: UInt32
    var attributes: UnsafeMutablePointer<OldAttribute>?
    var all: UnsafeMutableBufferPointer<OldAttribute> { UnsafeMutableBufferPointer(start: attributes, count: attributes == nil ? 0 : Int(count)) }
}

private func attributes(_ list: UnsafeRawPointer?) -> [(tag: UInt32, data: Data)] {
    list?.load(as: OldAttributeList.self).all.map { ($0.tag, copy($0.data, Int($0.length))) } ?? []
}

/// The item that an object stands for, as it is now.
private func current(_ object: AnyObject?) throws -> KeychainItem {
    guard let object, let query = makeQuery(object) else { throw Failure(errSecInvalidItemRef) }
    if let item = try withItems({ $0.find(query)?.first }) { return item }
    // A key or certificate can also be asked without a keychain.
    guard let item = newItem(object) else { throw Failure(errSecInvalidItemRef) }
    return item
}

private func giveData(_ item: KeychainItem, _ length: UnsafeMutablePointer<UInt32>?, _ data: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) {
    length?.pointee = UInt32(item.data?.count ?? 0)
    data?.pointee = allocated(item.data ?? Data())
}

private func fill(_ attribute: inout OldAttribute, _ item: KeychainItem) {
    let value = LegacyAttribute.bytes(item, attribute.tag)
    attribute.length = UInt32(value?.count ?? 0)
    attribute.data = value.map(allocated)
}

@_cdecl("SecKeychainItemCopyContent")
public func copyItemContent(_ object: AnyObject?, _ itemClass: UnsafeMutablePointer<UInt32>?, _ list: UnsafeMutableRawPointer?,
                            _ length: UnsafeMutablePointer<UInt32>?, _ data: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> OSStatus {
    status {
        let item = try current(object)
        itemClass?.pointee = LegacyItemClass.code(item)
        if let all = list?.load(as: OldAttributeList.self).all { for index in all.indices { fill(&all[index], item) } }
        if data != nil || length != nil { length?.pointee = UInt32(item.data?.count ?? 0) }
        if data != nil { giveData(item, length, data) }
    }
}

@_cdecl("SecKeychainItemFreeContent") public func freeItemContent(_ list: UnsafeMutableRawPointer?, _ data: UnsafeMutableRawPointer?) -> OSStatus {
    if let all = list?.load(as: OldAttributeList.self).all {
        for index in all.indices {
            free(all[index].data)
            all[index].data = nil
        }
    }
    free(data)
    return errSecSuccess
}

/// Like the function above, but with a list that is made for the attributes that are asked for.
@_cdecl("SecKeychainItemCopyAttributesAndData")
public func copyItemAttributes(_ object: AnyObject?, _ info: UnsafeRawPointer?, _ itemClass: UnsafeMutablePointer<UInt32>?,
                               _ list: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ length: UnsafeMutablePointer<UInt32>?,
                               _ data: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> OSStatus {
    status {
        let item = try current(object)
        itemClass?.pointee = LegacyItemClass.code(item)
        if let list, let info {
            let count = Int(info.load(as: UInt32.self)), tags = info.load(fromByteOffset: 8, as: UnsafePointer<UInt32>?.self)
            let result = malloc(MemoryLayout<OldAttributeList>.size)!, all = calloc(max(count, 1), MemoryLayout<OldAttribute>.stride)!
                .bindMemory(to: OldAttribute.self, capacity: max(count, 1))
            for index in 0..<(tags == nil ? 0 : count) {
                all[index].tag = tags![index]
                fill(&all[index], item)
            }
            result.storeBytes(of: OldAttributeList(count: UInt32(count), attributes: all), as: OldAttributeList.self)
            list.pointee = result
        }
        if data != nil { giveData(item, length, data) }
    }
}

@_cdecl("SecKeychainItemFreeAttributesAndData") public func freeItemAttributes(_ list: UnsafeMutableRawPointer?, _ data: UnsafeMutableRawPointer?) -> OSStatus {
    _ = freeItemContent(list, data)
    free(list?.load(as: OldAttributeList.self).attributes)
    free(list)
    return errSecSuccess
}

/// The attributes in a list as an item has them.
private func newAttributes(_ list: UnsafeRawPointer?) throws -> [String: ItemValue] {
    var result: [String: ItemValue] = [:]
    for (tag, data) in attributes(list) {
        guard let (name, value) = LegacyAttribute.value(tag, data) else { throw Failure(-25303) }
        result[name] = value
    }
    return result
}

@_cdecl("SecKeychainItemModifyAttributesAndData")
public func modifyItem(_ object: AnyObject?, _ list: UnsafeRawPointer?, _ length: UInt32, _ data: UnsafeRawPointer?) -> OSStatus {
    status {
        guard let object, let query = makeQuery(object) else { throw Failure(errSecInvalidItemRef) }
        let new = try newAttributes(list)
        let result = try withItems { $0.update(query, attributes: new, data: data.map { copy($0, Int(length)) }, time: Date().timeIntervalSinceReferenceDate) }
        try check(result == ItemStatus.notFound ? errSecInvalidItemRef : result)
    }
}

@_cdecl("SecKeychainItemModifyContent")
public func modifyItemContent(_ object: AnyObject?, _ list: UnsafeRawPointer?, _ length: UInt32, _ data: UnsafeRawPointer?) -> OSStatus {
    modifyItem(object, list, length, data)
}

@_cdecl("SecKeychainItemDelete") public func deleteItem(_ object: AnyObject?) -> OSStatus {
    status {
        guard let object, let query = makeQuery(object) else { throw Failure(errSecInvalidItemRef) }
        let result = try withItems { $0.delete(query) }
        try check(result == ItemStatus.notFound ? errSecInvalidItemRef : result)
    }
}

@_cdecl("SecKeychainItemCreateFromContent")
public func createItem(_ itemClass: UInt32, _ list: UnsafeRawPointer?, _ length: UInt32, _ data: UnsafeRawPointer?, _ keychain: AnyObject?,
                       _ access: AnyObject?, _ result: Output) -> OSStatus {
    status {
        try Keychain.check(keychain)
        guard let names = LegacyItemClass.names(itemClass) else { throw Failure(-25306) }
        try add(names.itemClass, try newAttributes(list), copy(data, Int(length)), result)
    }
}

private func add(_ itemClass: String, _ attributes: [String: ItemValue], _ data: Data, _ result: Output) throws {
    var item = KeychainItem(itemClass: itemClass, attributes: attributes, data: data)
    try withItems { try check($0.add(&item, group: ownGroup, time: Date().timeIntervalSinceReferenceDate)) }
    result.give(makeReference(item))
}

@_cdecl("SecKeychainItemCopyKeychain") public func copyItemKeychain(_ object: AnyObject?, _ result: Output) -> OSStatus {
    status {
        _ = try current(object)
        result.give(Keychain.default)
    }
}

@_cdecl("SecKeychainItemCreatePersistentReference") public func createPersistentReference(_ object: AnyObject?, _ result: Output) -> OSStatus {
    status {
        guard let object, let query = makeQuery(object), let item = try withItems({ $0.find(query)?.first }) else { throw Failure(errSecInvalidItemRef) }
        result.give(item.persistentReference as NSData)
    }
}

@_cdecl("SecKeychainItemCopyFromPersistentReference") public func copyItem(_ reference: AnyObject?, _ result: Output) -> OSStatus {
    status {
        guard let reference = reference as? Data else { throw Failure(errSecParam) }
        var query = ItemQuery(itemClass: nil, attributes: [:])
        query.persistentReference = reference
        guard let item = try withItems({ $0.find(query)?.first }) else { throw Failure(errSecItemNotFound) }
        result.give(makeReference(item))
    }
}

// MARK: Passwords

private func text(_ pointer: UnsafeRawPointer?, _ length: UInt32) -> ItemValue? {
    pointer.map { .string(String(decoding: copy($0, Int(length)), as: UTF8.self)) }
}

/// The attributes that are given. A protocol, port or way to authenticate of zero is none.
private func internet(_ server: ItemValue?, _ domain: ItemValue?, _ account: ItemValue?, _ path: ItemValue?, _ port: UInt16, _ scheme: UInt32, _ authentication: UInt32)
    -> [String: ItemValue] {
    var result: [String: ItemValue] = [:]
    result["srvr"] = server
    result["sdmn"] = domain
    result[ItemKey.account] = account
    result["path"] = path
    if port != 0 { result["port"] = .number(Int64(port)) }
    if scheme != 0 { result["ptcl"] = .string(FourCharacters.text(scheme)) }
    if authentication != 0 { result["atyp"] = .string(FourCharacters.text(authentication)) }
    return result
}

private func find(_ itemClass: String, _ attributes: [String: ItemValue], _ keychains: AnyObject?, _ length: UnsafeMutablePointer<UInt32>?,
                  _ data: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ result: Output) -> OSStatus {
    status {
        try Keychain.check(keychains)
        guard let item = try withItems({ $0.find(ItemQuery(itemClass: itemClass, attributes: attributes))?.first }) else { throw Failure(errSecItemNotFound) }
        if data != nil { giveData(item, length, data) }
        result.give(makeReference(item))
    }
}

@_cdecl("SecKeychainAddGenericPassword")
public func addGenericPassword(_ keychain: AnyObject?, _ serviceLength: UInt32, _ service: UnsafeRawPointer?, _ accountLength: UInt32, _ account: UnsafeRawPointer?,
                               _ length: UInt32, _ password: UnsafeRawPointer?, _ result: Output) -> OSStatus {
    status {
        try Keychain.check(keychain)
        var attributes: [String: ItemValue] = [:]
        attributes[ItemKey.service] = text(service, serviceLength)
        attributes[ItemKey.account] = text(account, accountLength)
        // The label is the service's name unless there is another.
        attributes[ItemKey.label] = attributes[ItemKey.service]
        try add(ItemKey.genericPassword, attributes, copy(password, Int(length)), result)
    }
}

@_cdecl("SecKeychainFindGenericPassword")
public func findGenericPassword(_ keychains: AnyObject?, _ serviceLength: UInt32, _ service: UnsafeRawPointer?, _ accountLength: UInt32, _ account: UnsafeRawPointer?,
                                _ length: UnsafeMutablePointer<UInt32>?, _ password: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ result: Output) -> OSStatus {
    var attributes: [String: ItemValue] = [:]
    attributes[ItemKey.service] = text(service, serviceLength)
    attributes[ItemKey.account] = text(account, accountLength)
    return find(ItemKey.genericPassword, attributes, keychains, length, password, result)
}

@_cdecl("SecKeychainAddInternetPassword")
public func addInternetPassword(_ keychain: AnyObject?, _ serverLength: UInt32, _ server: UnsafeRawPointer?, _ domainLength: UInt32, _ domain: UnsafeRawPointer?,
                                _ accountLength: UInt32, _ account: UnsafeRawPointer?, _ pathLength: UInt32, _ path: UnsafeRawPointer?, _ port: UInt16,
                                _ scheme: UInt32, _ authentication: UInt32, _ length: UInt32, _ password: UnsafeRawPointer?, _ result: Output) -> OSStatus {
    status {
        try Keychain.check(keychain)
        var attributes = internet(text(server, serverLength), text(domain, domainLength), text(account, accountLength), text(path, pathLength), port, scheme, authentication)
        attributes[ItemKey.label] = attributes["srvr"]
        try add(ItemKey.internetPassword, attributes, copy(password, Int(length)), result)
    }
}

@_cdecl("SecKeychainFindInternetPassword")
public func findInternetPassword(_ keychains: AnyObject?, _ serverLength: UInt32, _ server: UnsafeRawPointer?, _ domainLength: UInt32, _ domain: UnsafeRawPointer?,
                                 _ accountLength: UInt32, _ account: UnsafeRawPointer?, _ pathLength: UInt32, _ path: UnsafeRawPointer?, _ port: UInt16,
                                 _ scheme: UInt32, _ authentication: UInt32, _ length: UnsafeMutablePointer<UInt32>?,
                                 _ password: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ result: Output) -> OSStatus {
    find(ItemKey.internetPassword, internet(text(server, serverLength), text(domain, domainLength), text(account, accountLength), text(path, pathLength),
                                            port, scheme, authentication), keychains, length, password, result)
}

// MARK: Searches

/// Goes through the items that were found when the search was made.
final class KeychainSearch: SecurityObject {
    override class var type: CFTypeID { ObjectType.search }
    var rest: ArraySlice<KeychainItem>
    init(_ items: [KeychainItem]) { rest = items[...] }
}

@_cdecl("SecKeychainSearchCreateFromAttributes")
public func createKeychainSearch(_ keychains: AnyObject?, _ itemClass: UInt32, _ list: UnsafeRawPointer?, _ result: Output) -> OSStatus {
    status {
        try Keychain.check(keychains)
        let wanted = attributes(list)
        // Zero is any class of item.
        let names = LegacyItemClass.names(itemClass)
        guard names != nil || itemClass == 0 else { throw Failure(-25306) }
        result.give(KeychainSearch(try withItems { list in
            list.items.filter { item in
                if let names, item.itemClass != names.itemClass { return false }
                if names?.keyClass != nil, LegacyItemClass.code(item) != itemClass { return false }
                return wanted.allSatisfy { LegacyAttribute.matches(item, $0.tag, $0.data) }
            }
        }))
    }
}

@_cdecl("SecKeychainSearchCopyNext") public func nextItem(_ search: AnyObject?, _ result: Output) -> OSStatus {
    status {
        guard let search = search as? KeychainSearch else { throw Failure(errSecInvalidSearchReference) }
        guard let next = search.rest.popFirst() else { throw Failure(errSecItemNotFound) }
        result.give(makeReference(next))
    }
}
#endif
