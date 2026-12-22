#pragma once
#include <os/availability.h>
#import <CloudKit/CKDefines.h>
#import <CloudKit/CKSyncEngineRecordZoneChangeBatch.h>

@class CKDatabase;
@class CKOperationGroup;
@class CKRecord;
@class CKRecordID;
@class CKRecordZone;
@class CKRecordZoneID;
@class CKSyncEngineConfiguration;
@class CKSyncEngineEvent;
@class CKSyncEngineState;
@class CKSyncEngineStateSerialization;
@class CKSyncEngineFetchChangesContext;
@class CKSyncEngineFetchChangesOptions;
@class CKSyncEngineFetchChangesScope;
@class CKSyncEngineSendChangesContext;
@class CKSyncEngineSendChangesOptions;
@class CKSyncEngineSendChangesScope;
@class CKSyncEnginePendingRecordZoneChange;
@protocol CKSyncEngineDelegate;

#ifdef __cplusplus
extern "C" {
#endif

/// Keeps records on this device and in the cloud the same.
API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEngine : NSObject
/// Makes an engine.
- (nonnull instancetype)initWithConfiguration:(nonnull CKSyncEngineConfiguration *)configuration __attribute__((swift_name("init(_:)")));
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// The database.
@property (readonly, strong) CKDatabase * _Nonnull database;
/// What it knows and what is still to be sent.
@property (readonly, strong) CKSyncEngineState * _Nonnull state;
/// Fetches what is new now.
- (void)fetchChangesWithCompletionHandler:(nullable void (^)(NSError * _Nullable))completionHandler;
/// Fetches what is new in some zones now.
- (void)fetchChangesWithOptions:(nonnull CKSyncEngineFetchChangesOptions *)options completionHandler:(nullable void (^)(NSError * _Nullable))completionHandler __attribute__((swift_async_name("fetchChanges(_:)"))) __attribute__((swift_name("fetchChanges(_:completionHandler:)")));
/// Sends what has changed here now.
- (void)sendChangesWithCompletionHandler:(nullable void (^)(NSError * _Nullable))completionHandler;
/// Sends some of what has changed here now.
- (void)sendChangesWithOptions:(nonnull CKSyncEngineSendChangesOptions *)options completionHandler:(nullable void (^)(NSError * _Nullable))completionHandler __attribute__((swift_async_name("sendChanges(_:)"))) __attribute__((swift_name("sendChanges(_:completionHandler:)")));
/// Stops what it is doing.
- (void)cancelOperationsWithCompletionHandler:(nullable void (^)(void))completionHandler;
@end

/// Takes what an engine has fetched, and gives it what to send.
API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0))
@protocol CKSyncEngineDelegate <NSObject>
/// Something has happened.
- (void)syncEngine:(nonnull CKSyncEngine *)syncEngine handleEvent:(nonnull CKSyncEngineEvent *)event __attribute__((swift_name("syncEngine(_:handleEvent:)")));
/// The next records to send, or nil if there are none.
- (nullable CKSyncEngineRecordZoneChangeBatch *)syncEngine:(nonnull CKSyncEngine *)syncEngine nextRecordZoneChangeBatchForContext:(nonnull CKSyncEngineSendChangesContext *)context __attribute__((swift_name("syncEngine(_:nextRecordZoneChangeBatch:)")));
@optional
/// What to fetch next.
- (nonnull CKSyncEngineFetchChangesOptions *)syncEngine:(nonnull CKSyncEngine *)syncEngine nextFetchChangesOptionsForContext:(nonnull CKSyncEngineFetchChangesContext *)context __attribute__((swift_name("syncEngine(_:fetchChangesOptions:)")));
@end

/// What to fetch.
API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEngineFetchChangesOptions : NSObject <NSCopying>
/// Which zones.
@property (copy) CKSyncEngineFetchChangesScope * _Nonnull scope;
/// The operations that it belongs to.
@property (strong) CKOperationGroup * _Nonnull operationGroup;
/// The zones to fetch first.
@property (copy) NSArray<CKRecordZoneID *> * _Nonnull prioritizedZoneIDs;
/// Makes options for some zones, or for all with nil.
- (nonnull instancetype)initWithScope:(nullable CKSyncEngineFetchChangesScope *)scope;
@end

/// Which zones to fetch.
API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEngineFetchChangesScope : NSObject <NSCopying>
/// Only these, or nil for all.
@property (readonly, copy, nullable) NSSet<CKRecordZoneID *> *zoneIDs;
/// All but these.
@property (readonly, copy) NSSet<CKRecordZoneID *> * _Nonnull excludedZoneIDs;
/// Makes a scope of some zones.
- (nonnull instancetype)initWithZoneIDs:(nullable NSSet<CKRecordZoneID *> *)zoneIDs;
/// Makes a scope of all zones but some.
- (nonnull instancetype)initWithExcludedZoneIDs:(nonnull NSSet<CKRecordZoneID *> *)zoneIDs;
/// Whether a zone is meant.
- (BOOL)containsZoneID:(nonnull CKRecordZoneID *)zoneID API_AVAILABLE(macos(14.2), macCatalyst(17.2), ios(17.2), tvos(17.2), watchos(10.2));
@end

/// What to send.
API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEngineSendChangesOptions : NSObject <NSCopying>
/// Which records.
@property (copy) CKSyncEngineSendChangesScope * _Nonnull scope;
/// The operations that it belongs to.
@property (strong) CKOperationGroup * _Nonnull operationGroup;
/// Makes options for some records, or for all with nil.
- (nonnull instancetype)initWithScope:(nullable CKSyncEngineSendChangesScope *)scope;
@end

/// Which records to send.
API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEngineSendChangesScope : NSObject <NSCopying>
/// Only those of these zones, or nil for all.
@property (readonly, copy, nullable) NSSet<CKRecordZoneID *> *zoneIDs;
/// All but those of these zones.
@property (readonly, copy) NSSet<CKRecordZoneID *> * _Nonnull excludedZoneIDs;
/// Only these, or nil for all.
@property (readonly, copy, nullable) NSSet<CKRecordID *> *recordIDs;
/// Makes a scope of some zones.
- (nonnull instancetype)initWithZoneIDs:(nullable NSSet<CKRecordZoneID *> *)zoneIDs;
/// Makes a scope of all zones but some.
- (nonnull instancetype)initWithExcludedZoneIDs:(nonnull NSSet<CKRecordZoneID *> *)excludedZoneIDs;
/// Makes a scope of some records.
- (nonnull instancetype)initWithRecordIDs:(nullable NSSet<CKRecordID *> *)recordIDs;
/// Whether a record is meant.
- (BOOL)containsRecordID:(nonnull CKRecordID *)recordID;
/// Whether a change is meant.
- (BOOL)containsPendingRecordZoneChange:(nonnull CKSyncEnginePendingRecordZoneChange *)pendingRecordZoneChange;
@end

enum __attribute__((enum_extensibility(open))) CKSyncEngineSyncReason : NSInteger;
typedef enum CKSyncEngineSyncReason CKSyncEngineSyncReason API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private));

/// Why the engine works.
enum CKSyncEngineSyncReason : NSInteger {
    /// It found that it was time.
    CKSyncEngineSyncReasonScheduled,
    /// The program asked for it.
    CKSyncEngineSyncReasonManual
};

/// Why something is fetched, and how.
API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEngineFetchChangesContext : NSObject
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// Why.
@property (readonly, assign) CKSyncEngineSyncReason reason;
/// What is fetched.
@property (readonly, copy) CKSyncEngineFetchChangesOptions * _Nonnull options;
@end

/// Why something is sent, and how.
API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEngineSendChangesContext : NSObject
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// Why.
@property (readonly, assign) CKSyncEngineSyncReason reason;
/// What is sent.
@property (readonly, copy) CKSyncEngineSendChangesOptions * _Nonnull options;
@end

#ifdef __cplusplus
}
#endif
