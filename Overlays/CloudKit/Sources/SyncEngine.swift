// CKSyncEngine: Swift's sync engine over CloudKit's Objective-C one (the
// headers keep its classes for Swift as __CKSyncEngine and so on), its
// events, state and options as Swift values, and a delegate whose async
// methods the Objective-C delegate's synchronous ones wait for.

import Foundation

/// Keeps a local store and the CloudKit database in step: it fetches server
/// changes, sends pending local ones, and reports what happens to a delegate.
@_hasMissingDesignatedInitializers
@available(macOS 14.0, macCatalyst 17.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
final public class CKSyncEngine: Sendable {
    nonisolated(unsafe) let engine: __CKSyncEngine
    private let bridge: SyncEngineDelegateBridge

    /// Creates an engine for a configuration.
    public init(_ configuration: Configuration) {
        let bridge = SyncEngineDelegateBridge(delegate: configuration.delegate)
        let objcConfiguration = __CKSyncEngineConfiguration(database: configuration.database,
                                                           stateSerialization: configuration.stateSerialization?.serialization,
                                                           delegate: bridge)
        objcConfiguration.automaticallySync = configuration.automaticallySync
        objcConfiguration.subscriptionID = configuration.subscriptionID
        self.bridge = bridge
        engine = __CKSyncEngine(objcConfiguration)
        bridge.engine = self
    }

    /// The database the engine syncs.
    final public var database: CKDatabase { engine.database }

    /// The engine's pending changes and other resumable state.
    final public var state: State { State(engine.state) }

    deinit {}
}

/// The Objective-C delegate of a Swift sync engine: each call waits for
/// the Swift delegate's async method (CloudKit calls it on a queue of its
/// own).
@available(macOS 14.0, macCatalyst 17.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
private final class SyncEngineDelegateBridge: NSObject, __CKSyncEngineDelegate, @unchecked Sendable {
    weak var delegate: (any CKSyncEngineDelegate)?
    weak var engine: CKSyncEngine?

    init(delegate: any CKSyncEngineDelegate) {
        self.delegate = delegate
    }

    /// Runs an async body and waits for its answer.
    private func wait<T>(_ fallback: T, _ body: @escaping @Sendable (any CKSyncEngineDelegate, CKSyncEngine) async -> T) -> T {
        guard let delegate, let engine else { return fallback }
        let box = ResultsBox(fallback)
        let done = DispatchSemaphore(value: 0)
        nonisolated(unsafe) let unsafeBody = body
        Task {
            let value = await unsafeBody(delegate, engine)
            box.update { $0 = value }
            done.signal()
        }
        done.wait()
        return box.value
    }

    func syncEngine(_ syncEngine: __CKSyncEngine, handleEvent event: __CKSyncEngineEvent) {
        guard let swiftEvent = CKSyncEngine.Event(event) else { return }
        _ = wait(()) { delegate, engine in await delegate.handleEvent(swiftEvent, syncEngine: engine) }
    }

    func syncEngine(_ syncEngine: __CKSyncEngine, nextRecordZoneChangeBatch context: __CKSyncEngineSendChangesContext) -> __CKSyncEngineRecordZoneChangeBatch? {
        let swiftContext = CKSyncEngine.SendChangesContext(context)
        let batch = wait(nil as CKSyncEngine.RecordZoneChangeBatch?) { delegate, engine in
            await delegate.nextRecordZoneChangeBatch(swiftContext, syncEngine: engine)
        }
        return batch.map { batch in
            let objc = __CKSyncEngineRecordZoneChangeBatch(recordsToSave: batch.recordsToSave, recordIDsToDelete: batch.recordIDsToDelete, atomicByZone: batch.atomicByZone)
            return objc
        }
    }

    func syncEngine(_ syncEngine: __CKSyncEngine, fetchChangesOptions context: __CKSyncEngineFetchChangesContext) -> __CKSyncEngineFetchChangesOptions {
        let swiftContext = CKSyncEngine.FetchChangesContext(context)
        return wait(swiftContext.options) { delegate, engine in
            await delegate.nextFetchChangesOptions(swiftContext, syncEngine: engine)
        }.objc
    }
}

@available(macOS 14.0, macCatalyst 17.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension CKSyncEngine {
    /// Fetches the server's changes now, throwing if the fetch fails.
    final public func fetchChanges(_ options: FetchChangesOptions = .init()) async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, any Error>) in
            engine.fetchChanges(options.objc) { error in
                if let error { continuation.resume(throwing: error) } else { continuation.resume() }
            }
        }
    }

    /// Sends the pending local changes now, throwing if the send fails.
    final public func sendChanges(_ options: SendChangesOptions = .init()) async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, any Error>) in
            engine.sendChanges(options.objc) { error in
                if let error { continuation.resume(throwing: error) } else { continuation.resume() }
            }
        }
    }

    /// Cancels the engine's running operations and returns once they have stopped.
    final public func cancelOperations() async {
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            engine.cancelOperations { continuation.resume() }
        }
    }
}

@available(macOS 14.0, macCatalyst 17.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension CKSyncEngine: CustomStringConvertible {
    /// A short textual description, for debugging.
    final public var description: String {
        "<CKSyncEngine database=\(database.databaseScope.rawValue) state=\(state.description)>"
    }
}

@available(macOS 14.0, macCatalyst 17.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension CKSyncEngine {
    /// What a sync engine is created with.
    public struct Configuration: Sendable {
        /// The database the engine syncs.
        public var database: CKDatabase
        /// The saved state to resume from, or nil to start fresh.
        public var stateSerialization: State.Serialization?
        /// The delegate that receives events and supplies changes.
        public var delegate: any CKSyncEngineDelegate
        /// Whether the engine syncs by itself when it sees fit.
        public var automaticallySync: Bool
        /// The subscription's identifier.
        public var subscriptionID: CKSubscription.ID?

        /// Creates a configuration with the default settings for syncing automatically.
        public init(database: CKDatabase, stateSerialization: State.Serialization?, delegate: any CKSyncEngineDelegate) {
            self.database = database
            self.stateSerialization = stateSerialization
            self.delegate = delegate
            automaticallySync = true
            subscriptionID = nil
        }
    }
}

@available(macOS 14.0, macCatalyst 17.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension CKSyncEngine.Configuration: CustomStringConvertible {
    /// A short textual description, for debugging.
    public var description: String {
        "<Configuration database=\(database.databaseScope.rawValue) automaticallySync=\(automaticallySync) subscriptionID=\(subscriptionID ?? "nil")>"
    }
}

/// The object that receives a sync engine's events and supplies the changes to send.
@available(macOS 14.0, macCatalyst 17.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
public protocol CKSyncEngineDelegate: AnyObject, Sendable {
    /// Receives each event the engine produces.
    func handleEvent(_ event: CKSyncEngine.Event, syncEngine: CKSyncEngine) async
    /// Supplies the next batch of local changes to send, or nil when there are none.
    func nextRecordZoneChangeBatch(_ context: CKSyncEngine.SendChangesContext, syncEngine: CKSyncEngine) async -> CKSyncEngine.RecordZoneChangeBatch?
    /// Chooses how the next fetch of changes runs; by default it keeps the options the
    /// engine proposed.
    func nextFetchChangesOptions(_ context: CKSyncEngine.FetchChangesContext, syncEngine: CKSyncEngine) async -> CKSyncEngine.FetchChangesOptions
}

@available(macOS 14.0, macCatalyst 17.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension CKSyncEngineDelegate {
    /// Chooses how the next fetch of changes runs; by default it keeps the options the
    /// engine proposed.
    public func nextFetchChangesOptions(_ context: CKSyncEngine.FetchChangesContext, syncEngine: CKSyncEngine) async -> CKSyncEngine.FetchChangesOptions {
        context.options
    }
}

// MARK: - Events

@available(macOS 14.0, macCatalyst 17.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension CKSyncEngine {
    /// Something that happened during syncing, passed to the delegate.
    public enum Event: Sendable {
        /// The engine's state changed.
        case stateUpdate(StateUpdate)
        /// The signed-in account changed.
        case accountChange(AccountChange)
        /// Zone changes were fetched.
        case fetchedDatabaseChanges(FetchedDatabaseChanges)
        /// Record changes were fetched.
        case fetchedRecordZoneChanges(FetchedRecordZoneChanges)
        /// Zone changes were sent.
        case sentDatabaseChanges(SentDatabaseChanges)
        /// Record changes were sent.
        case sentRecordZoneChanges(SentRecordZoneChanges)
        /// A fetch is about to begin.
        case willFetchChanges(WillFetchChanges)
        /// One zone's fetch is about to begin.
        case willFetchRecordZoneChanges(WillFetchRecordZoneChanges)
        /// One zone's fetch ended.
        case didFetchRecordZoneChanges(DidFetchRecordZoneChanges)
        /// A fetch ended.
        case didFetchChanges(DidFetchChanges)
        /// A send is about to begin.
        case willSendChanges(WillSendChanges)
        /// A send ended.
        case didSendChanges(DidSendChanges)
    }
}

/// The CKError of an NSError.
private func ckError(_ error: any Error) -> CKError {
    error as? CKError ?? CKError(_nsError: error as NSError)
}

@available(macOS 14.0, macCatalyst 17.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension CKSyncEngine.Event {
    /// The engine's state changed and should be saved.
    public struct StateUpdate: Sendable {
        /// The saved state to resume from, or nil to start fresh.
        public let stateSerialization: CKSyncEngine.State.Serialization
    }

    /// The signed-in account changed.
    public struct AccountChange: Sendable {
        /// What happened to the signed-in account.
        public let changeType: ChangeType

        /// How the account changed.
        public enum ChangeType: Sendable {
            /// A user signed in.
            case signIn(currentUser: CKRecord.ID)
            /// The user signed out.
            case signOut(previousUser: CKRecord.ID)
            /// The user switched from one account to another.
            case switchAccounts(previousUser: CKRecord.ID, currentUser: CKRecord.ID)
        }
    }

    /// Zone changes were fetched.
    public struct FetchedDatabaseChanges: Sendable {
        /// The items added or changed.
        public let modifications: [CKDatabase.DatabaseChange.Modification]
        /// The items removed.
        public let deletions: [CKDatabase.DatabaseChange.Deletion]
    }

    /// Record changes were fetched.
    public struct FetchedRecordZoneChanges: Sendable {
        /// The items added or changed.
        public let modifications: [CKDatabase.RecordZoneChange.Modification]
        /// The items removed.
        public let deletions: [CKDatabase.RecordZoneChange.Deletion]
    }

    /// Zone changes were sent, with what saved and what failed.
    public struct SentDatabaseChanges: Sendable {
        /// The zones that were saved.
        public let savedZones: [CKRecordZone]
        /// The zone saves that failed.
        public let failedZoneSaves: [FailedZoneSave]
        /// The identifiers of the zones that were deleted.
        public let deletedZoneIDs: [CKRecordZone.ID]
        /// The zone deletions that failed, with their errors.
        public let failedZoneDeletes: [CKRecordZone.ID: CKError]

        /// A zone that could not be saved, with the error.
        public struct FailedZoneSave: Sendable {
            /// The zone.
            public let zone: CKRecordZone
            /// The error.
            public let error: CKError
        }
    }

    /// Record changes were sent, with what saved and what failed.
    public struct SentRecordZoneChanges: Sendable {
        /// The records that were saved.
        public let savedRecords: [CKRecord]
        /// The record saves that failed.
        public let failedRecordSaves: [FailedRecordSave]
        /// The identifiers of the records that were deleted.
        public let deletedRecordIDs: [CKRecord.ID]
        /// The record deletions that failed, with their errors.
        public let failedRecordDeletes: [CKRecord.ID: CKError]

        /// A record that could not be saved, with the error.
        public struct FailedRecordSave: Sendable {
            /// The record concerned.
            public let record: CKRecord
            /// The error.
            public let error: CKError
        }
    }

    /// A fetch of changes is about to begin.
    public struct WillFetchChanges: Sendable {
        /// The fetch or send this event belongs to.
        public let context: CKSyncEngine.FetchChangesContext
    }

    /// The fetch of one zone's changes is about to begin.
    public struct WillFetchRecordZoneChanges: Sendable {
        /// The zone concerned.
        public let zoneID: CKRecordZone.ID
    }

    /// The fetch of one zone's changes ended.
    public struct DidFetchRecordZoneChanges: Sendable {
        /// The zone concerned.
        public let zoneID: CKRecordZone.ID
        /// The error.
        public let error: CKError?
    }

    /// A fetch of changes ended.
    public struct DidFetchChanges: Sendable {
        /// The fetch or send this event belongs to.
        public let context: CKSyncEngine.FetchChangesContext
    }

    /// A send of changes is about to begin.
    public struct WillSendChanges: Sendable {
        /// The fetch or send this event belongs to.
        public let context: CKSyncEngine.SendChangesContext
    }

    /// A send of changes ended.
    public struct DidSendChanges: Sendable {
        /// The fetch or send this event belongs to.
        public let context: CKSyncEngine.SendChangesContext
    }

    /// The event of an Objective-C one, nil for a kind not known.
    init?(_ event: __CKSyncEngineEvent) {
        switch event {
        case let event as __CKSyncEngineStateUpdateEvent:
            self = .stateUpdate(StateUpdate(stateSerialization: CKSyncEngine.State.Serialization(event.stateSerialization)))
        case let event as __CKSyncEngineAccountChangeEvent:
            switch (event.previousUser, event.currentUser) {
            case let (previous?, current?): self = .accountChange(AccountChange(changeType: .switchAccounts(previousUser: previous, currentUser: current)))
            case let (nil, current?): self = .accountChange(AccountChange(changeType: .signIn(currentUser: current)))
            case let (previous?, nil): self = .accountChange(AccountChange(changeType: .signOut(previousUser: previous)))
            default: return nil
            }
        case let event as __CKSyncEngineFetchedDatabaseChangesEvent:
            self = .fetchedDatabaseChanges(FetchedDatabaseChanges(
                modifications: event.modifications.map { .init(storedZoneID: $0.zoneID) },
                deletions: event.deletions.map { deletion in
                    let reason: CKDatabase.DatabaseChange.Deletion.Reason
                    switch deletion.reason.rawValue {
                    case 1: reason = .purged
                    case 2: reason = .encryptedDataReset
                    default: reason = .deleted
                    }
                    return .init(storedZoneID: deletion.zoneID, storedReason: reason)
                }))
        case let event as __CKSyncEngineFetchedRecordZoneChangesEvent:
            self = .fetchedRecordZoneChanges(FetchedRecordZoneChanges(
                modifications: event.modifications.map { .init(storedRecord: $0) },
                deletions: event.deletions.map { .init(storedRecordID: $0.recordID, storedRecordType: $0.recordType) }))
        case let event as __CKSyncEngineSentDatabaseChangesEvent:
            self = .sentDatabaseChanges(SentDatabaseChanges(
                savedZones: event.savedZones,
                failedZoneSaves: event.failedZoneSaves.map { .init(zone: $0.recordZone, error: ckError($0.error)) },
                deletedZoneIDs: event.deletedZoneIDs,
                failedZoneDeletes: event.failedZoneDeletes.mapValues(ckError)))
        case let event as __CKSyncEngineSentRecordZoneChangesEvent:
            self = .sentRecordZoneChanges(SentRecordZoneChanges(
                savedRecords: event.savedRecords,
                failedRecordSaves: event.failedRecordSaves.map { .init(record: $0.record, error: ckError($0.error)) },
                deletedRecordIDs: event.deletedRecordIDs,
                failedRecordDeletes: event.failedRecordDeletes.mapValues(ckError)))
        case let event as __CKSyncEngineWillFetchChangesEvent:
            self = .willFetchChanges(WillFetchChanges(context: CKSyncEngine.FetchChangesContext(event.context)))
        case let event as __CKSyncEngineWillFetchRecordZoneChangesEvent:
            self = .willFetchRecordZoneChanges(WillFetchRecordZoneChanges(zoneID: event.zoneID))
        case let event as __CKSyncEngineDidFetchRecordZoneChangesEvent:
            self = .didFetchRecordZoneChanges(DidFetchRecordZoneChanges(zoneID: event.zoneID, error: event.error.map(ckError)))
        case let event as __CKSyncEngineDidFetchChangesEvent:
            self = .didFetchChanges(DidFetchChanges(context: CKSyncEngine.FetchChangesContext(event.context)))
        case let event as __CKSyncEngineWillSendChangesEvent:
            self = .willSendChanges(WillSendChanges(context: CKSyncEngine.SendChangesContext(event.context)))
        case let event as __CKSyncEngineDidSendChangesEvent:
            self = .didSendChanges(DidSendChanges(context: CKSyncEngine.SendChangesContext(event.context)))
        default:
            return nil
        }
    }
}

@available(macOS 14.0, macCatalyst 17.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension CKSyncEngine.Event: CustomStringConvertible {
    /// A short textual description, for debugging.
    public var description: String {
        switch self {
        case .stateUpdate(let event): return event.description
        case .accountChange(let event): return event.description
        case .fetchedDatabaseChanges(let event): return event.description
        case .fetchedRecordZoneChanges(let event): return event.description
        case .sentDatabaseChanges(let event): return event.description
        case .sentRecordZoneChanges(let event): return event.description
        case .willFetchChanges(let event): return event.description
        case .willFetchRecordZoneChanges(let event): return event.description
        case .didFetchRecordZoneChanges(let event): return event.description
        case .didFetchChanges(let event): return event.description
        case .willSendChanges(let event): return event.description
        case .didSendChanges(let event): return event.description
        }
    }
}

@available(macOS 14.0, macCatalyst 17.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension CKSyncEngine.Event.StateUpdate: CustomStringConvertible {
    /// A short textual description, for debugging.
    public var description: String { "StateUpdate" }
}

@available(macOS 14.0, macCatalyst 17.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension CKSyncEngine.Event.AccountChange: CustomStringConvertible {
    /// A short textual description, for debugging.
    public var description: String {
        switch changeType {
        case .signIn(let user): return "AccountChange(signIn: \(user.recordName))"
        case .signOut(let user): return "AccountChange(signOut: \(user.recordName))"
        case .switchAccounts(let previous, let current): return "AccountChange(switchAccounts: \(previous.recordName) -> \(current.recordName))"
        }
    }
}

@available(macOS 14.0, macCatalyst 17.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension CKSyncEngine.Event.AccountChange.ChangeType: Equatable {
    /// Whether two values are equal.
    public static func == (a: Self, b: Self) -> Bool {
        switch (a, b) {
        case let (.signIn(x), .signIn(y)), let (.signOut(x), .signOut(y)): return x == y
        case let (.switchAccounts(p1, c1), .switchAccounts(p2, c2)): return p1 == p2 && c1 == c2
        default: return false
        }
    }
}

@available(macOS 14.0, macCatalyst 17.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension CKSyncEngine.Event.FetchedDatabaseChanges: CustomStringConvertible {
    /// A short textual description, for debugging.
    public var description: String { "FetchedDatabaseChanges(modifications: \(modifications.count), deletions: \(deletions.count))" }
}

@available(macOS 14.0, macCatalyst 17.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension CKSyncEngine.Event.FetchedRecordZoneChanges: CustomStringConvertible {
    /// A short textual description, for debugging.
    public var description: String { "FetchedRecordZoneChanges(modifications: \(modifications.count), deletions: \(deletions.count))" }
}

@available(macOS 14.0, macCatalyst 17.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension CKSyncEngine.Event.SentDatabaseChanges: CustomStringConvertible {
    /// A short textual description, for debugging.
    public var description: String { "SentDatabaseChanges(saved: \(savedZones.count), failedSaves: \(failedZoneSaves.count), deleted: \(deletedZoneIDs.count), failedDeletes: \(failedZoneDeletes.count))" }
}

@available(macOS 14.0, macCatalyst 17.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension CKSyncEngine.Event.SentDatabaseChanges.FailedZoneSave: CustomStringConvertible {
    /// A short textual description, for debugging.
    public var description: String { "FailedZoneSave(\(zone.zoneID.zoneName): \(error.code.rawValue))" }
}

@available(macOS 14.0, macCatalyst 17.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension CKSyncEngine.Event.SentRecordZoneChanges: CustomStringConvertible {
    /// A short textual description, for debugging.
    public var description: String { "SentRecordZoneChanges(saved: \(savedRecords.count), failedSaves: \(failedRecordSaves.count), deleted: \(deletedRecordIDs.count), failedDeletes: \(failedRecordDeletes.count))" }
}

@available(macOS 14.0, macCatalyst 17.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension CKSyncEngine.Event.SentRecordZoneChanges.FailedRecordSave: CustomStringConvertible {
    /// A short textual description, for debugging.
    public var description: String { "FailedRecordSave(\(record.recordID.recordName): \(error.code.rawValue))" }
}

@available(macOS 14.0, macCatalyst 17.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension CKSyncEngine.Event.WillFetchChanges: CustomStringConvertible {
    /// A short textual description, for debugging.
    public var description: String { "WillFetchChanges(\(context))" }
}

@available(macOS 14.0, macCatalyst 17.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension CKSyncEngine.Event.WillFetchRecordZoneChanges: CustomStringConvertible {
    /// A short textual description, for debugging.
    public var description: String { "WillFetchRecordZoneChanges(\(zoneID.zoneName))" }
}

@available(macOS 14.0, macCatalyst 17.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension CKSyncEngine.Event.DidFetchRecordZoneChanges: CustomStringConvertible {
    /// A short textual description, for debugging.
    public var description: String { "DidFetchRecordZoneChanges(\(zoneID.zoneName)\(error.map { ", error: \($0.code.rawValue)" } ?? ""))" }
}

@available(macOS 14.0, macCatalyst 17.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension CKSyncEngine.Event.DidFetchChanges: CustomStringConvertible {
    /// A short textual description, for debugging.
    public var description: String { "DidFetchChanges(\(context))" }
}

@available(macOS 14.0, macCatalyst 17.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension CKSyncEngine.Event.WillSendChanges: CustomStringConvertible {
    /// A short textual description, for debugging.
    public var description: String { "WillSendChanges(\(context))" }
}

@available(macOS 14.0, macCatalyst 17.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension CKSyncEngine.Event.DidSendChanges: CustomStringConvertible {
    /// A short textual description, for debugging.
    public var description: String { "DidSendChanges(\(context))" }
}

// MARK: - Batches

@available(macOS 14.0, macCatalyst 17.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension CKSyncEngine {
    /// A batch of record changes for the engine to send.
    public struct RecordZoneChangeBatch: Sendable {
        /// The records to save.
        public var recordsToSave: [CKRecord]
        /// The identifiers of the records to delete.
        public var recordIDsToDelete: [CKRecord.ID]
        /// Whether each zone's changes succeed or fail together.
        public var atomicByZone: Bool

        /// A batch of the pending changes, the records to save from the
        /// provider (changes it has no record for are left out); nil if
        /// nothing is left to send.
        public init?(pendingChanges: [PendingRecordZoneChange], recordProvider: @Sendable (CKRecord.ID) async -> CKRecord?) async {
            var saves: [CKRecord] = []
            var deletes: [CKRecord.ID] = []
            for change in pendingChanges {
                switch change {
                case .saveRecord(let id):
                    if let record = await recordProvider(id) { saves.append(record) }
                case .deleteRecord(let id):
                    deletes.append(id)
                }
            }
            guard !saves.isEmpty || !deletes.isEmpty else { return nil }
            self.init(recordsToSave: saves, recordIDsToDelete: deletes)
        }

        /// Creates a batch of records to save and identifiers to delete.
        public init(recordsToSave: [CKRecord] = [], recordIDsToDelete: [CKRecord.ID] = [], atomicByZone: Bool = false) {
            self.recordsToSave = recordsToSave
            self.recordIDsToDelete = recordIDsToDelete
            self.atomicByZone = atomicByZone
        }
    }
}

@available(macOS 14.0, macCatalyst 17.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension CKSyncEngine.RecordZoneChangeBatch: CustomStringConvertible {
    /// A short textual description, for debugging.
    public var description: String {
        "RecordZoneChangeBatch(save: \(recordsToSave.count), delete: \(recordIDsToDelete.count), atomicByZone: \(atomicByZone))"
    }
}

// MARK: - State

@available(macOS 14.0, macCatalyst 17.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension CKSyncEngine {
    /// The engine's pending changes and the bookkeeping that lets it resume.
    @_hasMissingDesignatedInitializers
    final public class State: Sendable {
        nonisolated(unsafe) let state: __CKSyncEngineState

        init(_ state: __CKSyncEngineState) {
            self.state = state
        }

        /// The record changes waiting to be sent.
        final public var pendingRecordZoneChanges: [PendingRecordZoneChange] {
            state.pendingRecordZoneChanges.map(PendingRecordZoneChange.init)
        }

        /// The zone changes waiting to be sent.
        final public var pendingDatabaseChanges: [PendingDatabaseChange] {
            state.pendingDatabaseChanges.compactMap(PendingDatabaseChange.init)
        }

        /// Whether changes exist that are not yet in the pending list.
        final public var hasPendingUntrackedChanges: Bool {
            get { state.hasPendingUntrackedChanges }
            set { state.hasPendingUntrackedChanges = newValue }
        }

        /// The zones the server has changes for that were not fetched yet.
        final public var zoneIDsWithUnfetchedServerChanges: [CKRecordZone.ID] {
            state.zoneIDsWithUnfetchedServerChanges
        }

        /// Queues record changes to send.
        final public func add(pendingRecordZoneChanges: [PendingRecordZoneChange]) {
            state.add(pendingRecordZoneChanges: pendingRecordZoneChanges.map(\.objc))
        }

        /// Drops queued record changes.
        final public func remove(pendingRecordZoneChanges: [PendingRecordZoneChange]) {
            state.remove(pendingRecordZoneChanges: pendingRecordZoneChanges.map(\.objc))
        }

        /// Queues zone changes to send.
        final public func add(pendingDatabaseChanges: [PendingDatabaseChange]) {
            state.add(pendingDatabaseChanges: pendingDatabaseChanges.map(\.objc))
        }

        /// Drops queued zone changes.
        final public func remove(pendingDatabaseChanges: [PendingDatabaseChange]) {
            state.remove(pendingDatabaseChanges: pendingDatabaseChanges.map(\.objc))
        }

        /// The state, to keep and give a later engine: its archive.
        public struct Serialization: Codable, Sendable {
            nonisolated(unsafe) let serialization: __CKSyncEngineStateSerialization

            init(_ serialization: __CKSyncEngineStateSerialization) {
                self.serialization = serialization
            }

            /// Encodes the value as its single stored form.
            public func encode(to encoder: any Encoder) throws {
                let data = try NSKeyedArchiver.archivedData(withRootObject: serialization, requiringSecureCoding: true)
                var container = encoder.singleValueContainer()
                try container.encode(data)
            }

            /// Decodes the value from its single stored form.
            public init(from decoder: any Decoder) throws {
                let data = try decoder.singleValueContainer().decode(Data.self)
                guard let serialization = try NSKeyedUnarchiver.unarchivedObject(ofClass: __CKSyncEngineStateSerialization.self, from: data) else {
                    throw DecodingError.dataCorrupted(.init(codingPath: decoder.codingPath, debugDescription: "Not a sync engine state"))
                }
                self.serialization = serialization
            }
        }

        var description: String {
            "pendingRecordZoneChanges=\(state.pendingRecordZoneChanges.count) pendingDatabaseChanges=\(state.pendingDatabaseChanges.count)"
        }

        deinit {}
    }

    /// A record change waiting to be sent.
    public enum PendingRecordZoneChange: Sendable {
        /// Save the record with this identifier.
        case saveRecord(CKRecord.ID)
        /// Delete the record with this identifier.
        case deleteRecord(CKRecord.ID)
    }

    /// A zone change waiting to be sent.
    public enum PendingDatabaseChange: Sendable {
        /// Save this zone.
        case saveZone(CKRecordZone)
        /// Delete the zone with this identifier.
        case deleteZone(CKRecordZone.ID)
    }
}

@available(macOS 14.0, macCatalyst 17.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension CKSyncEngine.PendingRecordZoneChange {
    init(_ change: __CKSyncEnginePendingRecordZoneChange) {
        self = change.type == .deleteRecord ? .deleteRecord(change.recordID) : .saveRecord(change.recordID)
    }

    var objc: __CKSyncEnginePendingRecordZoneChange {
        switch self {
        case .saveRecord(let id): return __CKSyncEnginePendingRecordZoneChange(id, type: .saveRecord)
        case .deleteRecord(let id): return __CKSyncEnginePendingRecordZoneChange(id, type: .deleteRecord)
        }
    }

    var recordID: CKRecord.ID {
        switch self {
        case .saveRecord(let id), .deleteRecord(let id): return id
        }
    }
}

@available(macOS 14.0, macCatalyst 17.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension CKSyncEngine.PendingDatabaseChange {
    init?(_ change: __CKSyncEnginePendingDatabaseChange) {
        switch change {
        case let save as __CKSyncEnginePendingZoneSave: self = .saveZone(save.zone())
        default: self = .deleteZone(change.zoneID)
        }
    }

    var objc: __CKSyncEnginePendingDatabaseChange {
        switch self {
        case .saveZone(let zone): return __CKSyncEnginePendingZoneSave(zone)
        case .deleteZone(let id): return __CKSyncEnginePendingZoneDelete(id)
        }
    }
}

@available(macOS 14.0, macCatalyst 17.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension CKSyncEngine.PendingRecordZoneChange: Hashable, CustomStringConvertible {
    /// A short textual description, for debugging.
    public var description: String {
        switch self {
        case .saveRecord(let id): return "saveRecord(\(id.recordName))"
        case .deleteRecord(let id): return "deleteRecord(\(id.recordName))"
        }
    }

    /// Whether two values are equal.
    public static func == (a: Self, b: Self) -> Bool {
        switch (a, b) {
        case let (.saveRecord(x), .saveRecord(y)), let (.deleteRecord(x), .deleteRecord(y)): return x == y
        default: return false
        }
    }

    /// Feeds what identifies the value into a hasher.
    public func hash(into hasher: inout Hasher) {
        switch self {
        case .saveRecord(let id):
            hasher.combine(0)
            hasher.combine(id)
        case .deleteRecord(let id):
            hasher.combine(1)
            hasher.combine(id)
        }
    }
}

@available(macOS 14.0, macCatalyst 17.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension CKSyncEngine.PendingDatabaseChange: Hashable, CustomStringConvertible {
    /// Whether two values are equal.
    public static func == (lhs: Self, rhs: Self) -> Bool {
        switch (lhs, rhs) {
        case let (.saveZone(x), .saveZone(y)): return x.zoneID == y.zoneID
        case let (.deleteZone(x), .deleteZone(y)): return x == y
        default: return false
        }
    }

    /// A short textual description, for debugging.
    public var description: String {
        switch self {
        case .saveZone(let zone): return "saveZone(\(zone.zoneID.zoneName))"
        case .deleteZone(let id): return "deleteZone(\(id.zoneName))"
        }
    }

    /// Feeds what identifies the value into a hasher.
    public func hash(into hasher: inout Hasher) {
        switch self {
        case .saveZone(let zone):
            hasher.combine(0)
            hasher.combine(zone.zoneID)
        case .deleteZone(let id):
            hasher.combine(1)
            hasher.combine(id)
        }
    }
}

// MARK: - Options and contexts

@available(macOS 14.0, macCatalyst 17.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension CKSyncEngine {
    /// Options for a fetch of changes.
    public struct FetchChangesOptions: Sendable {
        /// The part of the data the operation covers.
        public var scope: Scope {
            get { storedScope }
            set { storedScope = newValue }
        }

        /// The operation group the work belongs to.
        public var operationGroup: CKOperationGroup {
            get { storedGroup }
            set { storedGroup = newValue }
        }

        /// Zones to fetch first.
        public var prioritizedZoneIDs: [CKRecordZone.ID]

        private var storedScope: Scope
        private var storedGroup: CKOperationGroup

        /// Which zones, or records, the operation covers.
        public enum Scope: Sendable {
            /// Everything.
            case all
            /// Everything except the listed zones.
            case allExcluding([CKRecordZone.ID])
            /// Only the listed zones.
            case zoneIDs([CKRecordZone.ID])

            /// Whether the scope includes the zone.
            public func contains(_ zoneID: CKRecordZone.ID) -> Bool {
                switch self {
                case .all: return true
                case .allExcluding(let excluded): return !excluded.contains(zoneID)
                case .zoneIDs(let included): return included.contains(zoneID)
                }
            }

            var objc: __CKSyncEngineFetchChangesScope {
                switch self {
                case .all: return __CKSyncEngineFetchChangesScope(zoneIDs: nil)
                case .allExcluding(let ids): return __CKSyncEngineFetchChangesScope(excludedZoneIDs: Set(ids))
                case .zoneIDs(let ids): return __CKSyncEngineFetchChangesScope(zoneIDs: Set(ids))
                }
            }

            init(_ scope: __CKSyncEngineFetchChangesScope) {
                if let ids = scope.zoneIDs {
                    self = .zoneIDs(Array(ids))
                } else if !scope.excludedZoneIDs.isEmpty {
                    self = .allExcluding(Array(scope.excludedZoneIDs))
                } else {
                    self = .all
                }
            }
        }

        /// Creates options with the given scope and operation group.
        public init(scope: Scope = .all, operationGroup: CKOperationGroup? = nil) {
            storedScope = scope
            storedGroup = operationGroup ?? CKOperationGroup()
            prioritizedZoneIDs = []
        }

        init(_ options: __CKSyncEngineFetchChangesOptions) {
            storedScope = Scope(options.scope)
            storedGroup = options.operationGroup
            prioritizedZoneIDs = options.prioritizedZoneIDs
        }

        var objc: __CKSyncEngineFetchChangesOptions {
            let options = __CKSyncEngineFetchChangesOptions(scope: storedScope.objc)
            options.operationGroup = storedGroup
            options.prioritizedZoneIDs = prioritizedZoneIDs
            return options
        }
    }

    /// Why a fetch runs and with which options.
    public struct FetchChangesContext: Sendable {
        /// What started the fetch.
        public let reason: SyncReason
        /// The options in effect.
        public let options: FetchChangesOptions

        init(_ context: __CKSyncEngineFetchChangesContext) {
            reason = context.reason == .manual ? .manual : .scheduled
            options = FetchChangesOptions(context.options)
        }
    }

    /// Options for a send of changes.
    public struct SendChangesOptions: Sendable {
        /// The part of the data the operation covers.
        public var scope: Scope {
            get { storedScope }
            set { storedScope = newValue }
        }

        /// The operation group the work belongs to.
        public var operationGroup: CKOperationGroup {
            get { storedGroup }
            set { storedGroup = newValue }
        }

        private var storedScope: Scope
        private var storedGroup: CKOperationGroup

        /// Which zones, or records, the operation covers.
        public enum Scope: Sendable {
            /// Everything.
            case all
            /// Everything except the listed zones.
            case allExcluding([CKRecordZone.ID])
            /// Only the listed zones.
            case zoneIDs([CKRecordZone.ID])
            /// Only the listed records.
            case recordIDs([CKRecord.ID])

            /// Whether the scope includes the record.
            public func contains(_ recordID: CKRecord.ID) -> Bool {
                switch self {
                case .all: return true
                case .allExcluding(let excluded): return !excluded.contains(recordID.zoneID)
                case .zoneIDs(let included): return included.contains(recordID.zoneID)
                case .recordIDs(let included): return included.contains(recordID)
                }
            }

            /// Whether the scope includes the pending change.
            public func contains(_ pendingChange: PendingRecordZoneChange) -> Bool {
                contains(pendingChange.recordID)
            }

            var objc: __CKSyncEngineSendChangesScope {
                switch self {
                case .all: return __CKSyncEngineSendChangesScope(zoneIDs: nil)
                case .allExcluding(let ids): return __CKSyncEngineSendChangesScope(excludedZoneIDs: Set(ids))
                case .zoneIDs(let ids): return __CKSyncEngineSendChangesScope(zoneIDs: Set(ids))
                case .recordIDs(let ids): return __CKSyncEngineSendChangesScope(recordIDs: Set(ids))
                }
            }

            init(_ scope: __CKSyncEngineSendChangesScope) {
                if let ids = scope.recordIDs {
                    self = .recordIDs(Array(ids))
                } else if let ids = scope.zoneIDs {
                    self = .zoneIDs(Array(ids))
                } else if !scope.excludedZoneIDs.isEmpty {
                    self = .allExcluding(Array(scope.excludedZoneIDs))
                } else {
                    self = .all
                }
            }
        }

        /// Creates options with the given scope and operation group.
        public init(scope: Scope = .all, operationGroup: CKOperationGroup? = nil) {
            storedScope = scope
            storedGroup = operationGroup ?? CKOperationGroup()
        }

        init(_ options: __CKSyncEngineSendChangesOptions) {
            storedScope = Scope(options.scope)
            storedGroup = options.operationGroup
        }

        var objc: __CKSyncEngineSendChangesOptions {
            let options = __CKSyncEngineSendChangesOptions(scope: storedScope.objc)
            options.operationGroup = storedGroup
            return options
        }
    }

    /// Why a send runs and with which options.
    public struct SendChangesContext: Sendable {
        /// What started the send.
        public let reason: SyncReason
        /// The options in effect.
        public let options: SendChangesOptions

        init(_ context: __CKSyncEngineSendChangesContext) {
            reason = context.reason == .manual ? .manual : .scheduled
            options = SendChangesOptions(context.options)
        }
    }

    /// What started a sync.
    public enum SyncReason: Sendable {
        /// The engine's own schedule started it.
        case scheduled
        /// The app asked for it.
        case manual
    }
}

@available(macOS 14.0, macCatalyst 17.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension CKSyncEngine.FetchChangesOptions: CustomStringConvertible {
    /// A short textual description, for debugging.
    public var description: String { "FetchChangesOptions(scope: \(scope), prioritizedZoneIDs: \(prioritizedZoneIDs.map(\.zoneName)))" }
}

@available(macOS 14.0, macCatalyst 17.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension CKSyncEngine.FetchChangesOptions.Scope: Equatable {
    /// Whether two values are equal.
    public static func == (a: Self, b: Self) -> Bool {
        switch (a, b) {
        case (.all, .all): return true
        case let (.allExcluding(x), .allExcluding(y)), let (.zoneIDs(x), .zoneIDs(y)): return Set(x) == Set(y)
        default: return false
        }
    }
}

@available(macOS 14.0, macCatalyst 17.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension CKSyncEngine.SendChangesOptions: CustomStringConvertible {
    /// A short textual description, for debugging.
    public var description: String { "SendChangesOptions(scope: \(scope))" }
}

@available(macOS 14.0, macCatalyst 17.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension CKSyncEngine.SendChangesOptions.Scope: Equatable {
    /// Whether two values are equal.
    public static func == (a: Self, b: Self) -> Bool {
        switch (a, b) {
        case (.all, .all): return true
        case let (.allExcluding(x), .allExcluding(y)), let (.zoneIDs(x), .zoneIDs(y)): return Set(x) == Set(y)
        case let (.recordIDs(x), .recordIDs(y)): return Set(x) == Set(y)
        default: return false
        }
    }
}

@available(macOS 14.0, macCatalyst 17.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension CKSyncEngine.SendChangesContext: CustomStringConvertible {
    /// A short textual description, for debugging.
    public var description: String { "SendChangesContext(reason: \(reason), options: \(options))" }
}

@available(macOS 14.0, macCatalyst 17.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension CKSyncEngine.FetchChangesContext: CustomStringConvertible {
    /// A short textual description, for debugging.
    public var description: String { "FetchChangesContext(reason: \(reason), options: \(options))" }
}

@available(macOS 14.0, macCatalyst 17.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension CKSyncEngine.SyncReason: CustomStringConvertible {
    /// A short textual description, for debugging.
    public var description: String {
        switch self {
        case .scheduled: return "scheduled"
        case .manual: return "manual"
        }
    }
}

@available(macOS 14.0, macCatalyst 17.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension CKSyncEngine.SendChangesOptions.Scope: CustomStringConvertible {
    /// A short textual description, for debugging.
    public var description: String {
        switch self {
        case .all: return "all"
        case .allExcluding(let ids): return "allExcluding(\(ids.map(\.zoneName)))"
        case .zoneIDs(let ids): return "zoneIDs(\(ids.map(\.zoneName)))"
        case .recordIDs(let ids): return "recordIDs(\(ids.map(\.recordName)))"
        }
    }
}

@available(macOS 14.0, macCatalyst 17.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension CKSyncEngine.FetchChangesOptions.Scope: CustomStringConvertible {
    /// A short textual description, for debugging.
    public var description: String {
        switch self {
        case .all: return "all"
        case .allExcluding(let ids): return "allExcluding(\(ids.map(\.zoneName)))"
        case .zoneIDs(let ids): return "zoneIDs(\(ids.map(\.zoneName)))"
        }
    }
}

@available(macOS 14.0, macCatalyst 17.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension CKSyncEngine.SyncReason: Equatable {}

@available(macOS 14.0, macCatalyst 17.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension CKSyncEngine.SyncReason: Hashable {}
