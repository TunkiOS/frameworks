#import "Values.h"

// The sync engine. It keeps the changes that a program has to send, and hands its state over to be saved. There is no server to fetch
// from or to send to.

@implementation CKSyncEngineFetchChangesScope
- (instancetype)initWithZoneIDs:(NSSet<CKRecordZoneID *> *)zoneIDs {
    if ((self = [super init])) {
        _zoneIDs = [zoneIDs copy];
        _excludedZoneIDs = [NSSet set];
    }
    return self;
}
- (instancetype)initWithExcludedZoneIDs:(NSSet<CKRecordZoneID *> *)zoneIDs {
    if ((self = [super init])) _excludedZoneIDs = [zoneIDs copy] ?: [NSSet set];
    return self;
}
- (instancetype)init { return [self initWithZoneIDs:nil]; }
- (BOOL)containsZoneID:(CKRecordZoneID *)zoneID { return CKScopeHas(_zoneIDs, _excludedZoneIDs, nil, nil, zoneID); }
- (id)copyWithZone:(NSZone *)zone { return self; }
CK_COMPARED
CK_DESCRIBED
@end

@implementation CKSyncEngineSendChangesScope
- (instancetype)initWithZoneIDs:(NSSet<CKRecordZoneID *> *)zoneIDs {
    if ((self = [super init])) {
        _zoneIDs = [zoneIDs copy];
        _excludedZoneIDs = [NSSet set];
    }
    return self;
}
- (instancetype)initWithExcludedZoneIDs:(NSSet<CKRecordZoneID *> *)excludedZoneIDs {
    if ((self = [super init])) _excludedZoneIDs = [excludedZoneIDs copy] ?: [NSSet set];
    return self;
}
- (instancetype)initWithRecordIDs:(NSSet<CKRecordID *> *)recordIDs {
    if ((self = [self initWithZoneIDs:nil])) _recordIDs = [recordIDs copy];
    return self;
}
- (instancetype)init { return [self initWithZoneIDs:nil]; }
- (BOOL)containsRecordID:(CKRecordID *)recordID { return CKScopeHas(_zoneIDs, _excludedZoneIDs, _recordIDs, recordID, recordID.zoneID); }
- (BOOL)containsPendingRecordZoneChange:(CKSyncEnginePendingRecordZoneChange *)change { return [self containsRecordID:change.recordID]; }
- (id)copyWithZone:(NSZone *)zone { return self; }
CK_COMPARED
CK_DESCRIBED
@end

static CKOperationGroup *NamedGroup(NSString *name) {
    CKOperationGroup *group = [CKOperationGroup new];
    group.name = name;
    return group;
}

@implementation CKSyncEngineFetchChangesOptions
- (instancetype)init { return [self initWithScope:nil]; }
- (instancetype)initWithScope:(CKSyncEngineFetchChangesScope *)scope {
    if ((self = [super init])) {
        _scope = [scope copy] ?: [CKSyncEngineFetchChangesScope new];
        _operationGroup = NamedGroup(@"CKSyncEngine-FetchChanges-Manual");
    }
    return self;
}
- (id)copyWithZone:(NSZone *)zone { return CKCopyValues(self); }
CK_DESCRIBED
@end

@implementation CKSyncEngineSendChangesOptions
- (instancetype)init { return [self initWithScope:nil]; }
- (instancetype)initWithScope:(CKSyncEngineSendChangesScope *)scope {
    if ((self = [super init])) {
        _scope = [scope copy] ?: [CKSyncEngineSendChangesScope new];
        _operationGroup = NamedGroup(@"CKSyncEngine-SendChanges-Manual");
    }
    return self;
}
- (id)copyWithZone:(NSZone *)zone { return CKCopyValues(self); }
CK_DESCRIBED
@end

@implementation CKSyncEngineFetchChangesContext
CK_DESCRIBED
@end

@implementation CKSyncEngineSendChangesContext
CK_DESCRIBED
@end

// MARK: Changes

@implementation CKSyncEnginePendingRecordZoneChange
CK_NO_INIT("initWithRecordID:type:")
- (instancetype)initWithRecordID:(CKRecordID *)recordID type:(CKSyncEnginePendingRecordZoneChangeType)type {
    if ((self = [super init])) {
        _recordID = [recordID copy];
        _type = type;
    }
    return self;
}
CK_COMPARED
CK_DESCRIBED
@end

@implementation CKSyncEnginePendingDatabaseChange
- (instancetype)initWithChangedZoneID:(CKRecordZoneID *)zoneID type:(CKSyncEnginePendingDatabaseChangeType)type {
    if ((self = [super init])) {
        _zoneID = [zoneID copy];
        _type = type;
    }
    return self;
}
/// The zone and what is done to it, as the zones themselves are never equal.
- (BOOL)isEqual:(id)object {
    CKSyncEnginePendingDatabaseChange *other = object;
    return [other isKindOfClass:CKSyncEnginePendingDatabaseChange.class] && other.type == _type && [other.zoneID isEqual:_zoneID];
}
- (NSUInteger)hash { return _zoneID.hash + _type; }
CK_DESCRIBED
@end

@implementation CKSyncEnginePendingZoneSave
- (instancetype)initWithZone:(CKRecordZone *)zone {
    if ((self = [super initWithChangedZoneID:zone.zoneID type:CKSyncEnginePendingDatabaseChangeTypeSaveZone])) _zone = [zone copy];
    return self;
}
@end

@implementation CKSyncEnginePendingZoneDelete
- (instancetype)initWithZoneID:(CKRecordZoneID *)zoneID {
    return [super initWithChangedZoneID:zoneID type:CKSyncEnginePendingDatabaseChangeTypeDeleteZone];
}
@end

@implementation CKSyncEngineRecordZoneChangeBatch
CK_NO_INIT("initWithRecordsToSave:recordIDsToDelete:atomicByZone:")
/// Nil if there is nothing to send. A change whose record isn't provided is left out.
- (instancetype)initWithPendingChanges:(NSArray<CKSyncEnginePendingRecordZoneChange *> *)pendingChanges
                        recordProvider:(CKRecord *(^)(CKRecordID *))recordProvider {
    NSMutableArray *records = [NSMutableArray array], *deletions = [NSMutableArray array];
    for (CKSyncEnginePendingRecordZoneChange *change in pendingChanges) {
        if (change.type == CKSyncEnginePendingRecordZoneChangeTypeDeleteRecord) {
            [deletions addObject:change.recordID];
        } else {
            CKRecord *record = recordProvider(change.recordID);
            if (record) [records addObject:record];
        }
    }
    if (!records.count && !deletions.count) return nil;
    return [self initWithRecordsToSave:records recordIDsToDelete:deletions atomicByZone:NO];
}
- (instancetype)initWithRecordsToSave:(NSArray<CKRecord *> *)recordsToSave recordIDsToDelete:(NSArray<CKRecordID *> *)recordIDsToDelete
                         atomicByZone:(BOOL)atomicByZone {
    if ((self = [super init])) {
        _recordsToSave = [recordsToSave copy] ?: @[];
        _recordIDsToDelete = [recordIDsToDelete copy] ?: @[];
        _atomicByZone = atomicByZone;
    }
    return self;
}
CK_DESCRIBED
@end

// MARK: State

@implementation CKSyncEngineStateSerialization {
    @package
    NSArray<CKRecordID *> *_savedRecords, *_deletedRecords;
    NSArray<CKRecordZoneID *> *_savedZones, *_deletedZones;
    BOOL _hasUntrackedChanges;
}
CK_COMPARED
CK_DESCRIBED
CK_CODED
@end

@interface CKSyncEngineState ()
- (instancetype)initWithSerialization:(CKSyncEngineStateSerialization *)serialization onChange:(void (^)(CKSyncEngineStateSerialization *))onChange;
@end

@implementation CKSyncEngineState {
    NSObject *_records, *_zones;
    BOOL _hasUntracked;
    void (^_onChange)(CKSyncEngineStateSerialization *);
}
CK_NO_INIT("[CKSyncEngine state]")
- (instancetype)initWithSerialization:(CKSyncEngineStateSerialization *)serialization onChange:(void (^)(CKSyncEngineStateSerialization *))onChange {
    if ((self = [super init])) {
        _records = CKNewPending();
        _zones = CKNewPending();
        if (serialization) {
            [self add:serialization->_savedRecords type:CKSyncEnginePendingRecordZoneChangeTypeSaveRecord];
            [self add:serialization->_deletedRecords type:CKSyncEnginePendingRecordZoneChangeTypeDeleteRecord];
            for (CKRecordZoneID *zone in serialization->_savedZones) {
                CKAddPending(_zones, [[CKSyncEnginePendingZoneSave alloc] initWithZone:[[CKRecordZone alloc] initWithZoneID:zone]], zone);
            }
            for (CKRecordZoneID *zone in serialization->_deletedZones) CKAddPending(_zones, [[CKSyncEnginePendingZoneDelete alloc] initWithZoneID:zone], zone);
            _hasUntracked = serialization->_hasUntrackedChanges;
        }
        _onChange = onChange;
    }
    return self;
}
- (void)add:(NSArray<CKRecordID *> *)recordIDs type:(CKSyncEnginePendingRecordZoneChangeType)type {
    for (CKRecordID *record in recordIDs) CKAddPending(_records, [[CKSyncEnginePendingRecordZoneChange alloc] initWithRecordID:record type:type], record);
}

/// Hands over the state after a change of it.
- (void)change:(dispatch_block_t)change {
    CKSyncEngineStateSerialization *serialization = [CKSyncEngineStateSerialization alloc];
    @synchronized(self) {
        change();
        NSArray *records = CKPending(_records), *zones = CKPending(_zones);
        NSArray *(^only)(NSArray *, NSInteger, NSString *) = ^(NSArray *changes, NSInteger type, NSString *key) {
            return [[changes filteredArrayUsingPredicate:[NSPredicate predicateWithFormat:@"type == %ld", (long)type]] valueForKey:key];
        };
        serialization->_savedRecords = only(records, CKSyncEnginePendingRecordZoneChangeTypeSaveRecord, @"recordID");
        serialization->_deletedRecords = only(records, CKSyncEnginePendingRecordZoneChangeTypeDeleteRecord, @"recordID");
        serialization->_savedZones = only(zones, CKSyncEnginePendingDatabaseChangeTypeSaveZone, @"zoneID");
        serialization->_deletedZones = only(zones, CKSyncEnginePendingDatabaseChangeTypeDeleteZone, @"zoneID");
        serialization->_hasUntrackedChanges = _hasUntracked;
    }
    _onChange(serialization);
}

- (NSArray<CKSyncEnginePendingRecordZoneChange *> *)pendingRecordZoneChanges { @synchronized(self) { return CKPending(_records); } }
- (NSArray<CKSyncEnginePendingDatabaseChange *> *)pendingDatabaseChanges { @synchronized(self) { return CKPending(_zones); } }
- (NSArray<CKRecordZoneID *> *)zoneIDsWithUnfetchedServerChanges { return @[]; }
- (BOOL)hasPendingUntrackedChanges { @synchronized(self) { return _hasUntracked; } }
- (void)setHasPendingUntrackedChanges:(BOOL)hasPendingUntrackedChanges { [self change:^{ self->_hasUntracked = hasPendingUntrackedChanges; }]; }
- (void)addPendingRecordZoneChanges:(NSArray<CKSyncEnginePendingRecordZoneChange *> *)changes {
    [self change:^{ for (CKSyncEnginePendingRecordZoneChange *change in changes) CKAddPending(self->_records, change, change.recordID); }];
}
- (void)removePendingRecordZoneChanges:(NSArray<CKSyncEnginePendingRecordZoneChange *> *)changes {
    [self change:^{ for (CKSyncEnginePendingRecordZoneChange *change in changes) CKRemovePending(self->_records, change, change.recordID); }];
}
- (void)addPendingDatabaseChanges:(NSArray<CKSyncEnginePendingDatabaseChange *> *)changes {
    [self change:^{ for (CKSyncEnginePendingDatabaseChange *change in changes) CKAddPending(self->_zones, change, change.zoneID); }];
}
- (void)removePendingDatabaseChanges:(NSArray<CKSyncEnginePendingDatabaseChange *> *)changes {
    [self change:^{ for (CKSyncEnginePendingDatabaseChange *change in changes) CKRemovePending(self->_zones, change, change.zoneID); }];
}
@end

// MARK: Events

@interface CKSyncEngineEvent ()
- (instancetype)initWithKind:(CKSyncEngineEventType)kind;
@end

@implementation CKSyncEngineEvent
- (instancetype)initWithKind:(CKSyncEngineEventType)kind {
    if ((self = [super init])) _type = kind;
    return self;
}
CK_DESCRIBED
// The event as each of the kinds, or nil if it is of another.
#define EVENT(kind, name) - (kind *)name { return [self isKindOfClass:kind.class] ? (kind *)self : nil; }
EVENT(CKSyncEngineStateUpdateEvent, stateUpdateEvent)
EVENT(CKSyncEngineAccountChangeEvent, accountChangeEvent)
EVENT(CKSyncEngineWillFetchChangesEvent, willFetchChangesEvent)
EVENT(CKSyncEngineFetchedDatabaseChangesEvent, fetchedDatabaseChangesEvent)
EVENT(CKSyncEngineDidFetchChangesEvent, didFetchChangesEvent)
EVENT(CKSyncEngineWillFetchRecordZoneChangesEvent, willFetchRecordZoneChangesEvent)
EVENT(CKSyncEngineFetchedRecordZoneChangesEvent, fetchedRecordZoneChangesEvent)
EVENT(CKSyncEngineDidFetchRecordZoneChangesEvent, didFetchRecordZoneChangesEvent)
EVENT(CKSyncEngineWillSendChangesEvent, willSendChangesEvent)
EVENT(CKSyncEngineSentDatabaseChangesEvent, sentDatabaseChangesEvent)
EVENT(CKSyncEngineSentRecordZoneChangesEvent, sentRecordZoneChangesEvent)
EVENT(CKSyncEngineDidSendChangesEvent, didSendChangesEvent)
@end

@implementation CKSyncEngineStateUpdateEvent
- (instancetype)initWithSerialization:(CKSyncEngineStateSerialization *)serialization {
    if ((self = [super initWithKind:CKSyncEngineEventTypeStateUpdate])) {
        _stateSerialization = serialization;
    }
    return self;
}
@end

// The events of an account and a server, which never come.
@implementation CKSyncEngineAccountChangeEvent
@end
@implementation CKSyncEngineFetchedDatabaseChangesEvent
@end
@implementation CKSyncEngineFetchedRecordZoneChangesEvent
@end
@implementation CKSyncEngineSentDatabaseChangesEvent
@end
@implementation CKSyncEngineSentRecordZoneChangesEvent
@end
@implementation CKSyncEngineWillFetchChangesEvent
@end
@implementation CKSyncEngineWillFetchRecordZoneChangesEvent
@end
@implementation CKSyncEngineDidFetchRecordZoneChangesEvent
@end
@implementation CKSyncEngineDidFetchChangesEvent
@end
@implementation CKSyncEngineWillSendChangesEvent
@end
@implementation CKSyncEngineDidSendChangesEvent
@end
@implementation CKSyncEngineFetchedRecordDeletion
@end
@implementation CKSyncEngineFetchedZoneDeletion
@end
@implementation CKSyncEngineFailedRecordSave
@end
@implementation CKSyncEngineFailedZoneSave
@end

// MARK: Engine

@implementation CKSyncEngineConfiguration
CK_NO_INIT("initWithDatabase:stateSerialization:delegate:")
- (instancetype)initWithDatabase:(CKDatabase *)database stateSerialization:(CKSyncEngineStateSerialization *)stateSerialization
                        delegate:(id<CKSyncEngineDelegate>)delegate {
    if ((self = [super init])) {
        _database = database;
        _stateSerialization = stateSerialization;
        _delegate = delegate;
        _automaticallySync = YES;
    }
    return self;
}
@end

@implementation CKSyncEngine {
    __weak id<CKSyncEngineDelegate> _delegate;
    /// Events come one after another.
    dispatch_queue_t _events;
}
CK_NO_INIT("initWithConfiguration:")
- (instancetype)initWithConfiguration:(CKSyncEngineConfiguration *)configuration {
    if ((self = [super init])) {
        _database = configuration.database;
        _delegate = configuration.delegate;
        _events = dispatch_queue_create("CKSyncEngine", DISPATCH_QUEUE_SERIAL);
        __weak CKSyncEngine *engine = self;
        _state = [[CKSyncEngineState alloc] initWithSerialization:configuration.stateSerialization onChange:^(CKSyncEngineStateSerialization *serialization) {
            [engine send:[[CKSyncEngineStateUpdateEvent alloc] initWithSerialization:serialization]];
        }];
    }
    return self;
}
- (void)send:(CKSyncEngineEvent *)event {
    dispatch_async(_events, ^{ [self->_delegate syncEngine:self handleEvent:event]; });
}
- (void)fail:(void (^)(NSError *))completionHandler {
    if (completionHandler) dispatch_async(_events, ^{ completionHandler(CKFailure(CKErrorNotAuthenticated)); });
}
- (void)fetchChangesWithCompletionHandler:(void (^)(NSError *))completionHandler { [self fail:completionHandler]; }
- (void)fetchChangesWithOptions:(CKSyncEngineFetchChangesOptions *)options completionHandler:(void (^)(NSError *))completionHandler {
    [self fail:completionHandler];
}
- (void)sendChangesWithCompletionHandler:(void (^)(NSError *))completionHandler { [self fail:completionHandler]; }
- (void)sendChangesWithOptions:(CKSyncEngineSendChangesOptions *)options completionHandler:(void (^)(NSError *))completionHandler {
    [self fail:completionHandler];
}
- (void)cancelOperationsWithCompletionHandler:(void (^)(void))completionHandler {
    if (completionHandler) dispatch_async(_events, completionHandler);
}
@end
