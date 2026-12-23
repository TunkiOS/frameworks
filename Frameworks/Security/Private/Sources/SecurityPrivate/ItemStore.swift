#if canImport(FoundationEssentials)
import FoundationEssentials
#else
import Foundation
#endif
#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#elseif canImport(Android)
import Android
#endif

/// The value of an attribute of a keychain item.
public enum ItemValue: Codable, Equatable, Sendable {
    case string(String)
    case data(Data)
    case number(Int64)
    case real(Double)
    case flag(Bool)
    /// Seconds since the start of 2001.
    case date(Double)

    public var truth: Bool {
        switch self {
        case .flag(let flag): flag
        case .number(let number): number != 0
        case .real(let number): number != 0
        case .string(let text): text == "1"
        case .data, .date: false
        }
    }

    /// Whether two values are the same for a search: numbers and flags by their value, and text and data by their bytes.
    func matches(_ other: ItemValue) -> Bool {
        switch (self, other) {
        case (.string(let a), .data(let b)), (.data(let b), .string(let a)): Data(a.utf8) == b
        case (.number, .flag), (.flag, .number): truth == other.truth
        case (.number(let a), .real(let b)), (.real(let b), .number(let a)): Double(a) == b
        default: self == other
        }
    }
}

/// The results of the calls on keychains that are used here.
public enum ItemStatus {
    public static let success: Int32 = 0, parameter: Int32 = -50, notAvailable: Int32 = -25291, authorizationFailed: Int32 = -25293
    public static let duplicate: Int32 = -25299, notFound: Int32 = -25300
}

/// The names of classes and attributes.
public enum ItemKey {
    public static let genericPassword = "genp", internetPassword = "inet", certificate = "cert", key = "keys", identity = "idnt"
    public static let group = "agrp", accessible = "pdmn", synchronizable = "sync", created = "cdat", modified = "mdat"
    public static let label = "labl", account = "acct", service = "svce", keyClass = "kcls", keyType = "type", tag = "atag"
    public static let keyLabel = "klbl", keySize = "bsiz", effectiveKeySize = "esiz"

    static let classes: Set<String> = [genericPassword, internetPassword, certificate, key]

    /// The attributes that no two items of a class can have all in common.
    static func primary(_ itemClass: String) -> [String] {
        switch itemClass {
        case genericPassword: [group, account, service, synchronizable]
        case internetPassword: [group, account, "sdmn", "srvr", "ptcl", "atyp", "port", "path", synchronizable]
        case certificate: [group, "ctyp", "issr", "slnr", synchronizable]
        default: [group, keyClass, keyLabel, tag, keyType, keySize, effectiveKeySize, synchronizable]
        }
    }
}

/// A password, key or certificate in the keychain.
public struct KeychainItem: Codable, Equatable, Sendable {
    /// The number that a persistent reference has.
    public internal(set) var id = 0
    public var itemClass: String
    public var attributes: [String: ItemValue]
    public var data: Data?

    public init(itemClass: String, attributes: [String: ItemValue], data: Data?) {
        (self.itemClass, self.attributes, self.data) = (itemClass, attributes, data)
    }

    private static let referencePrefix = "item:"

    /// Data by which a program can find the item later.
    public var persistentReference: Data { Data((Self.referencePrefix + String(id)).utf8) }

    static func id(persistentReference data: Data) -> Int? {
        let text = String(decoding: data, as: UTF8.self)
        return text.hasPrefix(referencePrefix) ? Int(text.dropFirst(referencePrefix.count)) : nil
    }
}

/// What a search looks for.
public struct ItemQuery: Sendable {
    /// Which items with regard to whether they go to other devices.
    public enum Synchronizing: Sendable { case any, only, none }

    public var itemClass: String?
    public var attributes: [String: ItemValue]
    /// Those that don't, unless a search says so.
    public var synchronizing = Synchronizing.none
    /// The data of a persistent reference.
    public var persistentReference: Data?
    /// The data of a key or certificate that is given itself.
    public var data: Data?

    public init(itemClass: String?, attributes: [String: ItemValue]) { (self.itemClass, self.attributes) = (itemClass, attributes) }

    /// Whether it names a class that there is, or an item.
    var isValid: Bool { itemClass.map(ItemKey.classes.contains) ?? (persistentReference != nil) }

    public func matches(_ item: KeychainItem) -> Bool {
        if let itemClass, item.itemClass != itemClass { return false }
        if let persistentReference, KeychainItem.id(persistentReference: persistentReference) != item.id { return false }
        if let data, item.data != data { return false }
        let synchronizes = item.attributes[ItemKey.synchronizable]?.truth ?? false
        // A reference is for one item, whatever it is.
        if synchronizing == .only && !synchronizes || synchronizing == .none && synchronizes && persistentReference == nil { return false }
        return attributes.allSatisfy { name, value in item.attributes[name]?.matches(value) ?? false }
    }
}

/// All items of the keychain.
public struct ItemList: Codable, Equatable, Sendable {
    var next = 1
    public internal(set) var items: [KeychainItem] = []

    public init() {}

    private func hasDuplicate(of item: KeychainItem) -> Bool {
        let names = ItemKey.primary(item.itemClass)
        return items.contains { other in
            other.id != item.id && other.itemClass == item.itemClass && names.allSatisfy { name in
                switch (item.attributes[name], other.attributes[name]) {
                case (nil, nil): true
                case (let a?, let b?): a.matches(b)
                default: false
                }
            }
        }
    }

    /// Adds an item with the attributes that all have. It gets its number if it was added.
    public mutating func add(_ item: inout KeychainItem, group: String, time: Double) -> Int32 {
        guard ItemKey.classes.contains(item.itemClass) else { return ItemStatus.parameter }
        var new = item
        new.id = next
        new.attributes.merge([ItemKey.group: .string(group), ItemKey.accessible: .string("ak")]) { given, _ in given }
        new.attributes[ItemKey.synchronizable] = .number(new.attributes[ItemKey.synchronizable]?.truth ?? false ? 1 : 0)
        (new.attributes[ItemKey.created], new.attributes[ItemKey.modified]) = (.date(time), .date(time))
        if new.itemClass == ItemKey.genericPassword {
            new.attributes.merge([ItemKey.account: .string(""), ItemKey.service: .string("")]) { given, _ in given }
        }
        guard !hasDuplicate(of: new) else { return ItemStatus.duplicate }
        items.append(new)
        next += 1
        item = new
        return ItemStatus.success
    }

    /// Those that a search finds, in the order they were added in, or nil if the search isn't one.
    public func find(_ query: ItemQuery) -> [KeychainItem]? { query.isValid ? items.filter(query.matches) : nil }

    /// Changes all that a search finds, or none if one would be the same as another.
    public mutating func update(_ query: ItemQuery, attributes: [String: ItemValue], data: Data?, time: Double) -> Int32 {
        guard query.isValid else { return ItemStatus.parameter }
        var changed = self
        var isFound = false
        for index in items.indices where query.matches(items[index]) {
            isFound = true
            changed.items[index].attributes.merge(attributes) { _, new in new }
            changed.items[index].attributes[ItemKey.modified] = .date(time)
            if let data { changed.items[index].data = data }
            guard !changed.hasDuplicate(of: changed.items[index]) else { return ItemStatus.duplicate }
        }
        guard isFound else { return ItemStatus.notFound }
        self = changed
        return ItemStatus.success
    }

    /// Deletes all that a search finds.
    public mutating func delete(_ query: ItemQuery) -> Int32 {
        guard query.isValid else { return ItemStatus.parameter }
        let count = items.count
        items.removeAll(where: query.matches)
        return items.count == count ? ItemStatus.notFound : ItemStatus.success
    }

    /// The private keys that there is a certificate for. Each attribute asked for is one of the key or of the certificate.
    public func identities(_ query: ItemQuery) -> [(key: KeychainItem, certificate: KeychainItem)] {
        let certificates = items.filter { $0.itemClass == ItemKey.certificate }
            .compactMap { item in item.data.flatMap { Certificate(der: $0) }?.key.map { (item, $0.external) } }
        return items.filter { $0.itemClass == ItemKey.key }.flatMap { item -> [(key: KeychainItem, certificate: KeychainItem)] in
            guard let key = item.keyMaterial, key.isPrivate else { return [] }
            let external = key.publicKey.external
            return certificates.filter { certificate, other in
                other == external && query.attributes.allSatisfy { name, value in (item.attributes[name] ?? certificate.attributes[name])?.matches(value) ?? false }
            }.map { (item, $0.0) }
        }
    }
}

extension KeychainItem {
    /// The attributes that a key has by itself.
    public static func attributes(of key: KeyMaterial) -> [String: ItemValue] {
        [ItemKey.keyClass: .string(key.isPrivate ? "1" : "0"), ItemKey.keyType: .string(key.isRSA ? "42" : "73"),
         ItemKey.keySize: .number(Int64(key.bits)), ItemKey.effectiveKeySize: .number(Int64(key.bits)), ItemKey.keyLabel: .data(key.label)]
    }

    /// Those of a certificate.
    public static func attributes(of certificate: Certificate) -> [String: ItemValue] {
        var result: [String: ItemValue] = ["ctyp": .number(1), "cenc": .number(3), "slnr": .data(certificate.serial),
                                           "issr": .data(certificate.issuer.der), "subj": .data(certificate.subject.der)]
        result[ItemKey.label] = certificate.summary.map { .string($0) }
        if let label = certificate.key?.label { result["pkhh"] = .data(label) }
        return result
    }

    /// The key that the item is. One that was added without saying of which side is what its data is.
    public var keyMaterial: KeyMaterial? {
        guard itemClass == ItemKey.key, let data else { return nil }
        // The types are numbers in text, and are also given as numbers.
        let isRSA: Bool
        switch attributes[ItemKey.keyType] {
        case .string("42")?, .number(42)?: isRSA = true
        case .string("73")?, .number(73)?: isRSA = false
        default: return nil
        }
        switch attributes[ItemKey.keyClass] {
        case .string("0")?, .number(0)?: return try? KeyMaterial(external: data, isRSA: isRSA, isPrivate: false)
        case .string("1")?, .number(1)?: return try? KeyMaterial(external: data, isRSA: isRSA, isPrivate: true)
        case nil:
            return (try? KeyMaterial(external: data, isRSA: isRSA, isPrivate: false)) ?? (try? KeyMaterial(external: data, isRSA: isRSA, isPrivate: true))
        default: return nil
        }
    }
}

/// The file that the items are in. All programs of a user share it, and only the user can read it. It isn't encrypted.
public struct ItemStore: Sendable {
    let path: String

    public init(directory: String) { path = directory + "/Items.json" }

    /// Gives the items to a function, and keeps what it changed. No other process or thread is at them meanwhile. The result is
    /// nil if the file can't be read or written. One that can't be read stays as it is.
    public func access<T>(_ body: (inout ItemList) -> T) -> T? {
        let directory = String(path[..<path.lastIndex(of: "/")!])
        try? FileManager.default.createDirectory(atPath: directory, withIntermediateDirectories: true, attributes: [.posixPermissions: 0o700])
        // The lock is another file, as this one is replaced.
        let lock = open(path + ".lock", O_RDWR | O_CREAT | O_CLOEXEC, 0o600)
        guard lock >= 0 else { return nil }
        defer { close(lock) }
        while flock(lock, LOCK_EX) != 0 { guard errno == EINTR else { return nil } }

        var original = ItemList()
        if fileExists(path) {
            guard let data = try? Data(contentsOf: URL(fileURLWithPath: path)), let list = try? JSONDecoder().decode(ItemList.self, from: data) else { return nil }
            original = list
        }
        var list = original
        let result = body(&list)
        if list != original {
            guard let data = try? JSONEncoder().encode(list), write(data) else { return nil }
        }
        return result
    }

    private func write(_ data: Data) -> Bool {
        let new = path + ".new"
        unlink(new)
        let file = open(new, O_WRONLY | O_CREAT | O_EXCL | O_CLOEXEC, 0o600)
        guard file >= 0 else { return false }
        let isWritten = data.withUnsafeBytes { bytes in
            var done = 0
            while done < bytes.count {
                let count = systemWrite(file, bytes.baseAddress! + done, bytes.count - done)
                if count < 0, errno == EINTR { continue }
                guard count > 0 else { return false }
                done += count
            }
            return fsync(file) == 0
        }
        close(file)
        guard isWritten, rename(new, path) == 0 else {
            unlink(new)
            return false
        }
        return true
    }
}

private func systemWrite(_ file: Int32, _ bytes: UnsafeRawPointer, _ count: Int) -> Int { write(file, bytes, count) }

/// Whether there is a file, even one that can't be read.
private func fileExists(_ path: String) -> Bool { access(path, F_OK) == 0 }
