import CloudKit
import Foundation

// The sync engine's state, which goes from one run of a program to the next.

@available(macOS 14, iOS 17, macCatalyst 17, *)
final class Delegate: NSObject, CKSyncEngineDelegate {
    let saved = Box<[__CKSyncEngineStateSerialization]>([])
    func syncEngine(_ syncEngine: __CKSyncEngine, handleEvent event: __CKSyncEngineEvent) {
        if event.type == .stateUpdate { saved.value += [event.stateUpdateEvent.stateSerialization] }
    }
    func syncEngine(_ syncEngine: __CKSyncEngine, nextRecordZoneChangeBatch context: __CKSyncEngineSendChangesContext) -> __CKSyncEngineRecordZoneChangeBatch? { nil }
}

@available(macOS 14, iOS 17, macCatalyst 17, *)
func syncEngine() throws {
    let database = CKContainer(identifier: "iCloud.example").privateCloudDatabase, delegate = Delegate()
    func engine(_ state: __CKSyncEngineStateSerialization?) -> __CKSyncEngine {
        __CKSyncEngine(__CKSyncEngineConfiguration(database: database, stateSerialization: state, delegate: delegate))
    }
    let first = engine(nil), ids = ["a", "b"].map { CKRecord.ID(recordName: $0, zoneID: zone) }
    let saves = ids.map { __CKSyncEnginePendingRecordZoneChange($0, type: .saveRecord) }
    first.state.add(pendingRecordZoneChanges: saves + saves)
    first.state.add(pendingRecordZoneChanges: [__CKSyncEnginePendingRecordZoneChange(ids[0], type: .deleteRecord)])
    first.state.add(pendingDatabaseChanges: [__CKSyncEnginePendingZoneSave(CKRecordZone(zoneID: zone))])
    check(first.state.pendingRecordZoneChanges.map(\.recordID) == [ids[1], ids[0]] && first.state.pendingDatabaseChanges.count == 1, "the last changes")
    wait("updates") { delegate.saved.value.count == 3 }

    let second = engine(try archived(delegate.saved.value[2]))
    check(second.state.pendingRecordZoneChanges == first.state.pendingRecordZoneChanges, "the records of an earlier run")
    check(second.state.pendingDatabaseChanges == first.state.pendingDatabaseChanges, "the zones of an earlier run")
    second.state.remove(pendingRecordZoneChanges: [saves[1]])
    check(second.state.pendingRecordZoneChanges.map(\.type) == [.deleteRecord], "a change that was sent")

    let failed = Box(false)
    second.sendChanges { failed.value = isSignedOut($0) }
    wait("a failure") { failed.value }

    let scope = __CKSyncEngineSendChangesScope(zoneIDs: [zone])
    check(scope.containsRecordID(ids[0]) && !scope.containsRecordID(CKRecord.ID(recordName: "a")), "a scope")
    check(__CKSyncEngineFetchChangesScope(excludedZoneIDs: []).containsZoneID(zone), "every zone")
    let root = CKRecord(recordType: "Note", recordID: ids[0])
    let batch = __CKSyncEngineRecordZoneChangeBatch(pendingChanges: first.state.pendingRecordZoneChanges) { _ in root }
    check(batch?.recordsToSave == [root] && batch?.recordIDsToDelete == [ids[0]] && batch?.atomicByZone == false, "a batch")
    check(__CKSyncEngineRecordZoneChangeBatch(pendingChanges: saves) { _ in nil } == nil, "nothing to send")
}
