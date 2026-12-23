import Foundation
import OpenDirectoryPrivate

// The functions of Bridge.h: the private module's directory, in Foundation's types.

private let directory = SystemDirectory()
private let passwords = Passwords()

/// Holds an entry for the Objective-C classes.
private final class EntryBox: NSObject {
    let entry: Entry
    init(_ entry: Entry) { self.entry = entry }
}

private func entry(_ box: AnyObject) -> Entry { (box as! EntryBox).entry }

@_cdecl("ODDirectoryNodeNames")
func nodeNames() -> NSArray { Nodes.listed as NSArray }

@_cdecl("ODDirectoryNodeName")
func nodeName(_ type: UInt32) -> NSString? { Nodes.name(type: type) as NSString? }

@_cdecl("ODDirectoryHasNode")
func hasNode(_ name: NSString) -> Bool { Nodes.isKnown(name as String) }

@_cdecl("ODDirectoryRecordTypes")
func recordTypes() -> NSArray { RecordTypes.all as NSArray }

@_cdecl("ODDirectoryAttributes")
func attributes(_ type: NSString?) -> NSArray? { Attributes.known(for: type as String?) as NSArray? }

@_cdecl("ODDirectoryEntry")
func directoryEntry(_ type: NSString, _ name: NSString) -> AnyObject? {
    directory.record(type: type as String, name: name as String).map(EntryBox.init)
}

@_cdecl("ODDirectoryFind")
func find(_ types: NSArray?, _ attribute: NSString?, _ match: UInt32, _ values: NSArray?, _ limit: Int) -> NSArray? {
    let query = Query(types: types as? [String], attribute: attribute as String?, match: Match(rawValue: match),
                      values: values?.map { "\($0)" }, limit: limit)
    return query.isValid ? query.run(in: directory).map(EntryBox.init) as NSArray : nil
}

@_cdecl("ODDirectoryCheckPassword")
func checkPassword(_ user: NSString, _ password: NSString) -> Int {
    switch passwords.check(password as String, user: user as String) {
    case .right: 0
    case .wrong: 5000
    case .unsupported: 5100
    }
}

@_cdecl("ODEntryName")
func entryName(_ box: AnyObject) -> NSString { entry(box).name as NSString }

@_cdecl("ODEntryType")
func entryType(_ box: AnyObject) -> NSString { entry(box).type as NSString }

@_cdecl("ODEntryFound")
func entryFound(_ box: AnyObject, _ asked: NSArray?) -> NSDictionary {
    entry(box).found(asking: asked as? [String], in: directory) as NSDictionary
}

@_cdecl("ODEntryAttributes")
func entryAttributes(_ box: AnyObject, _ asked: NSArray) -> NSDictionary {
    entry(box).attributes(asking: asked as? [String] ?? [], in: directory) as NSDictionary
}

@_cdecl("ODEntryHasMember")
func entryHasMember(_ box: AnyObject, _ other: AnyObject) -> Bool { entry(box).hasMember(entry(other)) }

@_cdecl("ODEntryDescription")
func entryDescription(_ attributes: NSDictionary) -> NSString {
    let attributes = attributes as? [String: [String]] ?? [:]
    let parts = attributes.sorted { $0.key < $1.key }.map { name, values in
        let list = values.map { "'\($0)'" }.joined(separator: ", ")
        return "'\(name)': " + (values.count == 1 ? list : "[\(list)]")
    }
    return "{\(parts.joined(separator: ", "))}" as NSString
}

@_cdecl("ODTrustAccountName")
func trustAccountName(_ host: NSString?) -> NSString {
    TrustAccount.name(host: host as String? ?? ProcessInfo.processInfo.hostName) as NSString
}

@_cdecl("ODTrustPassword")
func trustPassword(_ length: Int) -> NSString { TrustAccount.password(length: length) as NSString }
