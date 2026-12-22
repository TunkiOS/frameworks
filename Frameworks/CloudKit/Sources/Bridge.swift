import CloudKitPrivate
import Foundation

// The functions of Values.h, in Foundation's types.

private func text(_ value: String?) -> Unmanaged<NSString>? { value.map { .passRetained($0 as NSString) } }
private func list(_ value: [Any]) -> Unmanaged<NSArray> { .passRetained(value as NSArray) }

@_cdecl("CKNameProblem")
func nameProblem(_ name: NSString?, _ label: NSString, _ rule: Int) -> Unmanaged<NSString>? {
    text(CloudName.problem(with: name as String?, called: label as String, rule: CloudName.Rule(rawValue: rule) ?? .identifier))
}

@_cdecl("CKTokens")
func tokens(_ value: NSString) -> Unmanaged<NSArray> { list(CloudName.tokens(in: value as String)) }

// MARK: Fields

private final class Fields: NSObject {
    var fields: RecordFields<AnyObject>
    init(_ fields: RecordFields<AnyObject>) { self.fields = fields }
}
private func box(_ value: AnyObject) -> Fields { value as! Fields }
private func store(_ number: Int) -> RecordFields<AnyObject>.Store { number == 0 ? .plain : .encrypted }
private func kind(_ number: Int) -> RecordFields<AnyObject>.Kind { RecordFields<AnyObject>.Kind(rawValue: number) ?? .unsupported }

@_cdecl("CKNewFields")
func newFields() -> Unmanaged<AnyObject> { .passRetained(Fields(RecordFields())) }

@_cdecl("CKFieldsFrom")
func fieldsFrom(_ plain: NSDictionary?, _ encrypted: NSDictionary?, _ changes: NSArray?) -> Unmanaged<AnyObject> {
    func values(_ dictionary: NSDictionary?) -> [String: AnyObject] { (dictionary as? [String: AnyObject]) ?? [:] }
    return .passRetained(Fields(RecordFields(plain: values(plain), encrypted: values(encrypted), changes: (changes as? [String]) ?? [])))
}

@_cdecl("CKCopyFields")
func copyFields(_ fields: AnyObject) -> Unmanaged<AnyObject> { .passRetained(Fields(box(fields).fields)) }

@_cdecl("CKFieldValue")
func fieldValue(_ fields: AnyObject, _ key: NSString, _ number: Int) -> Unmanaged<AnyObject>? {
    box(fields).fields[key as String, store(number)].map { .passRetained($0) }
}

@_cdecl("CKSetField")
func setField(_ fields: AnyObject, _ key: NSString, _ value: AnyObject?, _ number: Int) -> Unmanaged<NSString>? {
    text(box(fields).fields.set(value, for: key as String, in: store(number)))
}

@_cdecl("CKFieldKeys")
func fieldKeys(_ fields: AnyObject, _ encryptedOnly: Bool, _ changed: Bool) -> Unmanaged<NSArray> {
    let fields = box(fields).fields
    return list(changed ? fields.changedKeys(encryptedOnly: encryptedOnly) : fields.keys(encryptedOnly: encryptedOnly))
}

@_cdecl("CKValueProblem")
func valueProblem(_ number: Int, _ name: NSString, _ place: Int) -> Unmanaged<NSString>? {
    text(RecordFields<AnyObject>.problem(with: kind(number), called: name as String, in: store(place)))
}

@_cdecl("CKMemberProblem")
func memberProblem(_ kinds: NSArray, _ names: NSArray) -> Unmanaged<NSString>? {
    let members = zip(kinds as! [Int], names as! [String]).map { (kind: kind($0), name: $1) }
    return text(RecordFields<AnyObject>.problem(withMembers: members))
}

// MARK: Requests

@_cdecl("CKReadPush")
func readPush(_ dictionary: NSDictionary) -> Unmanaged<NSDictionary>? {
    guard let payload = PushPayload((dictionary as? [String: Any]) ?? [:]) else { return nil }
    var values: [String: Any] = ["kind": payload.kind.rawValue, "reason": payload.reason, "scope": payload.scope, "isPruned": payload.isPruned]
    values["container"] = payload.container
    values["notification"] = payload.notification
    values["subscription"] = payload.subscription
    values["subscriber"] = payload.subscriber
    values["record"] = payload.record
    values["zone"] = payload.zone
    values["owner"] = payload.owner
    // The fields that the subscription asked for are values of a property list, which the rules have no part in.
    values["fields"] = ((dictionary["ck"] as? NSDictionary)?["qry"] as? NSDictionary)?["af"]
    return .passRetained(values as NSDictionary)
}

@_cdecl("CKFailureReason")
func failureReason(_ code: Int) -> Unmanaged<NSString>? { text(CloudRequest.Failure(rawValue: code).map(CloudRequest.reason)) }

@_cdecl("CKNewIdentifier")
func newIdentifier() -> Unmanaged<NSString>? { text(CloudRequest.identifier(from: .random(in: 0 ... .max))) }

@_cdecl("CKDefaultContainerName")
func defaultContainerName() -> Unmanaged<NSString>? {
    text(CloudRequest.defaultContainer(bundle: Bundle.main.bundleIdentifier, process: ProcessInfo.processInfo.processName))
}

@_cdecl("CKFiresEver")
func firesEver(_ options: UInt) -> Bool { CloudRequest.firesEver(options: options) }

// MARK: Sync

@_cdecl("CKScopeHas")
func scopeHas(_ zones: NSSet?, _ excluded: NSSet?, _ records: NSSet?, _ record: NSObject?, _ zone: NSObject) -> Bool {
    func objects(_ set: NSSet?) -> Set<NSObject>? { set as? Set<NSObject> }
    let scope: SyncScope<NSObject, NSObject> = objects(records).map { .records($0) } ?? objects(zones).map { .zones($0) } ?? .allBut(objects(excluded) ?? [])
    return record.map { scope.contains(record: $0, in: zone) } ?? scope.contains(zone: zone)
}

private final class Pending: NSObject {
    var changes = PendingChanges<NSObject, NSObject>()
}

@_cdecl("CKNewPending")
func newPending() -> Unmanaged<AnyObject> { .passRetained(Pending()) }

@_cdecl("CKAddPending")
func addPending(_ pending: AnyObject, _ change: NSObject, _ identifier: NSObject) { (pending as! Pending).changes.add(change, to: identifier) }

@_cdecl("CKRemovePending")
func removePending(_ pending: AnyObject, _ change: NSObject, _ identifier: NSObject) {
    (pending as! Pending).changes.remove(from: identifier) { $0.isEqual(change) }
}

@_cdecl("CKPending")
func pending(_ pending: AnyObject) -> Unmanaged<NSArray> { list((pending as! Pending).changes.changes) }
