import CloudKit
import Foundation

// Records, and a program that isn't signed in, against a build of this framework.

func check(_ condition: Bool, _ what: String, line: UInt = #line) { precondition(condition, "\(what) (line \(line))") }
func wait(_ what: String, line: UInt = #line, until condition: () -> Bool) {
    let end = Date(timeIntervalSinceNow: 20)
    while !condition(), end.timeIntervalSinceNow > 0 { RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.01)) }
    check(condition(), what, line: line)
}
/// What blocks on other queues found, read after they are done.
final class Box<Value>: @unchecked Sendable {
    private let lock = NSLock()
    private var kept: Value
    init(_ value: Value) { kept = value }
    var value: Value {
        get { lock.withLock { kept } }
        // Blocks add to it at the same time.
        _modify {
            lock.lock()
            defer { lock.unlock() }
            yield &kept
        }
    }
}
func isSignedOut(_ error: (any Error)?) -> Bool { (error as? CKError)?.code == .notAuthenticated }
func archived<Object: NSObject & NSSecureCoding>(_ object: Object) throws -> Object {
    let data = try NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: true)
    return try NSKeyedUnarchiver.unarchivedObject(ofClass: Object.self, from: data)!
}

let zone = CKRecordZone.ID(zoneName: "Zone", ownerName: CKCurrentUserDefaultName)

func identifiers() throws {
    let id = CKRecord.ID(recordName: "rec")
    check(id.zoneID.zoneName == "_defaultZone" && id.zoneID.ownerName == "__defaultOwner__", "the default zone")
    check(id == CKRecord.ID(recordName: "rec") && id != CKRecord.ID(recordName: "rec", zoneID: zone) && id.copy() as AnyObject === id, "equal names")
    check(try archived(id) == id && Set([id, CKRecord.ID(recordName: "rec")]).count == 1, "an archived name")
    check(CKRecordZone.default() === CKRecordZone.default() && CKRecordZone.default().capabilities == [], "the default zone is one")
    check(CKRecordZone(zoneName: "Zone").zoneID == zone && CKRecordZone(zoneName: "Zone") != CKRecordZone(zoneName: "Zone"), "zones")
    let reference = CKRecord.Reference(recordID: id, action: .deleteSelf)
    check(reference == CKRecord.Reference(recordID: id, action: .deleteSelf) && reference != CKRecord.Reference(recordID: id, action: .none), "references")
    check(try archived(reference) == reference, "an archived reference")
}

func records() throws {
    let record = CKRecord(recordType: "Note")
    check(record.recordType == "Note" && record.recordID.zoneID.zoneName == "_defaultZone" && UUID(uuidString: record.recordID.recordName) != nil, "a record")
    check(record.recordChangeTag == nil && record.creationDate == nil && record.allKeys().isEmpty, "a new record")
    // The header says that there are always tokens.
    check(record.perform(NSSelectorFromString("allTokens")) == nil, "no tokens")
    record.setObject("Hello world" as NSString, forKey: "title")
    record.setObject(3 as NSNumber, forKey: "count")
    record.setObject(["One", "two"] as NSArray, forKey: "list")
    record.setObject(CKRecord.Reference(record: record, action: .none), forKey: "link")
    record.setObject(CKAsset(fileURL: URL(fileURLWithPath: "/etc/hosts")), forKey: "file")
    record.setObject(nil, forKey: "gone")
    check(Set(record.allKeys()) == ["title", "count", "list", "link", "file"] && Set(record.changedKeys()) == Set(record.allKeys() + ["gone"]), "its fields")
    check(record.allTokens() == ["hello", "world"], "its tokens")
    record.encryptedValues.setObject("s" as NSString, forKey: "secret")
    check(record.object(forKey: "secret") == nil && record.encryptedValues.object(forKey: "secret") as? String == "s", "an encrypted field")
    check(record.encryptedValues.allKeys() == ["secret"] && record.allKeys().contains("secret"), "encrypted names")

    let copy = record.copy() as! CKRecord
    copy.setObject(4 as NSNumber, forKey: "count")
    check(record.object(forKey: "count") as? Int == 3 && copy != record && copy.recordID == record.recordID, "a copy has its own fields")
    let read = try archived(record)
    check(read.object(forKey: "title") as? String == "Hello world" && read.object(forKey: "list") as? [String] == ["One", "two"], "archived fields")
    check(Set(read.changedKeys()) == Set(record.changedKeys()) && read.encryptedValues.object(forKey: "secret") as? String == "s", "archived changes")
    check(read.recordID == record.recordID && (read.object(forKey: "file") as? CKAsset)?.fileURL?.path == "/etc/hosts", "an archived asset")

    let coder = NSKeyedArchiver(requiringSecureCoding: true)
    record.encodeSystemFields(with: coder)
    let fields = CKRecord(coder: try NSKeyedUnarchiver(forReadingFrom: coder.encodedData))
    check(fields?.recordID == record.recordID && fields?.allKeys().isEmpty == true, "system fields alone")

    record.setParentReferenceFrom(CKRecord(recordType: "Folder"))
    check(record.parent?.referenceAction == CKRecord.ReferenceAction.none && !record.changedKeys().contains("___parent"), "a parent")
    record.parent = nil
    check(record.parent == nil, "no parent")
}

func queries() throws {
    let query = CKQuery(recordType: "Note", predicate: NSPredicate(format: "a BEGINSWITH 'x' AND b > 3"))
    query.sortDescriptors = [NSSortDescriptor(key: "a", ascending: false)]
    let read = try archived(query)
    check(read.recordType == "Note" && read.predicate == query.predicate && read.sortDescriptors == query.sortDescriptors, "an archived query")
}

func shares() throws {
    let root = CKRecord(recordType: "Note", recordID: CKRecord.ID(recordName: "root", zoneID: zone)), share = CKShare(rootRecord: root)
    check(share.recordType == "cloudkit.share" && share.recordID.recordName.hasPrefix("Share-") && share.recordID.zoneID == zone, "a share")
    check(root.share?.recordID == share.recordID && root.changedKeys().isEmpty, "the record's share")
    check(share.publicPermission == .none && share.participants.count == 1 && share.owner === share.participants[0] && share.url == nil, "a new share")
    check(share.currentUserParticipant === share.owner && share.owner.permission == .readWrite && share.owner.acceptanceStatus == .accepted, "its owner")
    share.publicPermission = .readOnly
    share.setObject("T" as NSString, forKey: CKShareTitleKey)
    let read = try archived(share)
    check(read.publicPermission == .readOnly && read.object(forKey: CKShareTitleKey) as? String == "T" && read.owner == share.owner, "an archived share")
    let copy = share.copy() as! CKShare
    copy.owner.permission = .readOnly
    check(share.owner.permission == .readWrite, "a copy has its own people")
    if #available(macOS 15, iOS 18, macCatalyst 18, *) {
        let guest = CKShare.Participant.oneTimeURLParticipant()
        check(guest.permission == .readOnly && guest.acceptanceStatus == .pending && guest.role == .privateUser, "a guest")
        share.addParticipant(guest)
        share.addParticipant(guest)
        check(share.participants.count == 2, "added once")
        share.removeParticipant(guest)
        check(share.participants.count == 1, "removed")
    }
    check(CKShare(recordZoneID: zone).recordID.recordName == CKRecordNameZoneWideShare, "a zone's share")
    check(CKUserIdentity.LookupInfo.lookupInfos(withEmails: ["a", "b"]).map(\.emailAddress) == ["a", "b"], "whom to look up")
}

func subscriptions() throws {
    let subscription = CKQuerySubscription(recordType: "Note", predicate: NSPredicate(value: true), subscriptionID: "s", options: [.firesOnRecordCreation])
    let info = CKSubscription.NotificationInfo()
    info.alertBody = "Hi"
    subscription.notificationInfo = info
    info.alertBody = "changed"
    let read = try archived(subscription)
    check(read == subscription && read.notificationInfo?.alertBody == "Hi" && read.subscriptionType == .query, "an archived subscription")
    check(CKRecordZoneSubscription(zoneID: zone).subscriptionType == .recordZone && !CKDatabaseSubscription().subscriptionID.isEmpty, "the others")
}

func notifications() {
    check(CKNotification(fromRemoteNotificationDictionary: ["aps": ["alert": "x"]]) == nil, "another's notification")
    let part: [String: Any] = ["rid": "R", "zid": "Z", "zoid": "O", "fo": 3, "sid": "S", "dbs": 1, "af": ["k": "v"]]
    let sent: [String: Any] = ["aps": ["alert": ["title": "T", "body": "B", "loc-args": ["a"]] as [String: Any], "category": "c", "badge": 2, "sound": "s"],
                               "ck": ["cid": "iCloud.x", "nid": "n", "qry": part] as [String: Any]]
    let notification = CKNotification(fromRemoteNotificationDictionary: sent) as? CKQueryNotification
    check(notification?.notificationType == .query && notification?.queryNotificationReason == .recordDeleted && notification?.databaseScope == .private, "a query's")
    check(notification?.recordID == CKRecord.ID(recordName: "R", zoneID: CKRecordZone.ID(zoneName: "Z", ownerName: "O")), "its record")
    check(notification?.recordFields?["k"] as? String == "v" && notification?.containerIdentifier == "iCloud.x" && notification?.subscriptionID == "S", "its fields")
    let shown = notification! as NSObject
    check(shown.value(forKey: "title") as? String == "T" && shown.value(forKey: "alertBody") as? String == "B" && shown.value(forKey: "category") as? String == "c", "its alert")
    check(shown.value(forKey: "badge") == nil && shown.value(forKey: "soundName") == nil, "no badge or sound")
}

func containers() {
    let container = CKContainer(identifier: "iCloud.example"), database = container.privateCloudDatabase
    check(container.containerIdentifier == "iCloud.example" && database.databaseScope == .private && database === container.database(with: .private), "a container")
    let status = Box<CKAccountStatus?>(nil), errors = Box<[(any Error)?]>([])
    container.accountStatus { found, error in status.value = error == nil ? found : nil }
    database.fetchRecord(with: CKRecord.ID(recordName: "a")) { record, error in errors.value += [record == nil ? error : nil] }
    database.save(CKRecord(recordType: "Note")) { _, error in errors.value += [error] }
    wait("answers") { status.value != nil && errors.value.count == 2 }
    check(status.value == .noAccount && errors.value.allSatisfy(isSignedOut), "no account")
}

func operations() {
    let database = CKContainer(identifier: "iCloud.example").publicCloudDatabase, log = Box<[String]>([])
    let modify = CKModifyRecordsOperation(recordsToSave: [CKRecord(recordType: "Note")], recordIDsToDelete: nil)
    check(modify.isAtomic && modify.savePolicy == .ifServerRecordUnchanged && modify.recordsToSave?.count == 1 && modify.operationID.count == 16, "an operation")
    check(modify.configuration.timeoutIntervalForRequest == 60 && modify.configuration.allowsCellularAccess && modify.qualityOfService == .default, "its configuration")
    modify.configuration.isLongLived = true
    check(modify.configuration.isLongLived, "a changed configuration")
    modify.modifyRecordsCompletionBlock = { records, _, error in log.value += [records == nil && isSignedOut(error) ? "modify" : "?"] }
    modify.completionBlock = { log.value += ["done"] }
    database.add(modify)
    wait("an end") { log.value.count == 2 }
    check(log.value == ["modify", "done"] && modify.isFinished && !modify.isExecuting && modify.database === database, "the operation's end")

    let changes = CKFetchRecordZoneChangesOperation(recordZoneIDs: [zone], configurationsByRecordZoneID: nil)
    let zones = Box<[CKRecordZone.ID]>([]), ended = Box(false)
    changes.recordZoneFetchCompletionBlock = { zone, _, _, _, error in if isSignedOut(error) { zones.value += [zone] } }
    changes.fetchRecordZoneChangesCompletionBlock = { ended.value = isSignedOut($0) }
    check(changes.fetchAllChanges, "all changes")
    let queue = OperationQueue()
    queue.addOperation(changes)
    queue.waitUntilAllOperationsAreFinished()
    check(zones.value == [zone] && ended.value, "each zone's end")

    let cancelled = CKQueryOperation(query: CKQuery(recordType: "Note", predicate: NSPredicate(value: true))), code = Box<CKError.Code?>(nil)
    cancelled.queryCompletionBlock = { _, error in code.value = (error as? CKError)?.code }
    cancelled.cancel()
    queue.addOperation(cancelled)
    queue.waitUntilAllOperationsAreFinished()
    check(code.value == .operationCancelled, "a cancelled operation")
}

try identifiers()
try records()
try queries()
try shares()
try subscriptions()
notifications()
containers()
operations()
if #available(macOS 14, iOS 17, macCatalyst 17, *) { try syncEngine() }
print("CloudKit: all tests passed")
