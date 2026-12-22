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

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEngine : NSObject
- (nonnull instancetype)initWithConfiguration:(nonnull CKSyncEngineConfiguration *)configuration __attribute__((swift_name("init(_:)")));
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, strong) CKDatabase * _Nonnull database;
@property (readonly, strong) CKSyncEngineState * _Nonnull state;
- (void)fetchChangesWithCompletionHandler:(nullable void (^)(NSError * _Nullable))completionHandler;
- (void)fetchChangesWithOptions:(nonnull CKSyncEngineFetchChangesOptions *)options completionHandler:(nullable void (^)(NSError * _Nullable))completionHandler __attribute__((swift_async_name("fetchChanges(_:)"))) __attribute__((swift_name("fetchChanges(_:completionHandler:)")));
- (void)sendChangesWithCompletionHandler:(nullable void (^)(NSError * _Nullable))completionHandler;
- (void)sendChangesWithOptions:(nonnull CKSyncEngineSendChangesOptions *)options completionHandler:(nullable void (^)(NSError * _Nullable))completionHandler __attribute__((swift_async_name("sendChanges(_:)"))) __attribute__((swift_name("sendChanges(_:completionHandler:)")));
- (void)cancelOperationsWithCompletionHandler:(nullable void (^)(void))completionHandler;
@end

API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0))
@protocol CKSyncEngineDelegate <NSObject>
- (void)syncEngine:(nonnull CKSyncEngine *)syncEngine handleEvent:(nonnull CKSyncEngineEvent *)event __attribute__((swift_name("syncEngine(_:handleEvent:)")));
- (nullable CKSyncEngineRecordZoneChangeBatch *)syncEngine:(nonnull CKSyncEngine *)syncEngine nextRecordZoneChangeBatchForContext:(nonnull CKSyncEngineSendChangesContext *)context __attribute__((swift_name("syncEngine(_:nextRecordZoneChangeBatch:)")));
@optional
- (nonnull CKSyncEngineFetchChangesOptions *)syncEngine:(nonnull CKSyncEngine *)syncEngine nextFetchChangesOptionsForContext:(nonnull CKSyncEngineFetchChangesContext *)context __attribute__((swift_name("syncEngine(_:fetchChangesOptions:)")));
@end

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEngineFetchChangesOptions : NSObject <NSCopying>
@property (copy) CKSyncEngineFetchChangesScope * _Nonnull scope;
@property (strong) CKOperationGroup * _Nonnull operationGroup;
@property (copy) NSArray<CKRecordZoneID *> * _Nonnull prioritizedZoneIDs;
- (nonnull instancetype)initWithScope:(nullable CKSyncEngineFetchChangesScope *)scope;
@end

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEngineFetchChangesScope : NSObject <NSCopying>
@property (readonly, copy, nullable) NSSet<CKRecordZoneID *> *zoneIDs;
@property (readonly, copy) NSSet<CKRecordZoneID *> * _Nonnull excludedZoneIDs;
- (nonnull instancetype)initWithZoneIDs:(nullable NSSet<CKRecordZoneID *> *)zoneIDs;
- (nonnull instancetype)initWithExcludedZoneIDs:(nonnull NSSet<CKRecordZoneID *> *)zoneIDs;
- (BOOL)containsZoneID:(nonnull CKRecordZoneID *)zoneID API_AVAILABLE(macos(14.2), macCatalyst(17.2), ios(17.2), tvos(17.2), watchos(10.2));
@end

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEngineSendChangesOptions : NSObject <NSCopying>
@property (copy) CKSyncEngineSendChangesScope * _Nonnull scope;
@property (strong) CKOperationGroup * _Nonnull operationGroup;
- (nonnull instancetype)initWithScope:(nullable CKSyncEngineSendChangesScope *)scope;
@end

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEngineSendChangesScope : NSObject <NSCopying>
@property (readonly, copy, nullable) NSSet<CKRecordZoneID *> *zoneIDs;
@property (readonly, copy) NSSet<CKRecordZoneID *> * _Nonnull excludedZoneIDs;
@property (readonly, copy, nullable) NSSet<CKRecordID *> *recordIDs;
- (nonnull instancetype)initWithZoneIDs:(nullable NSSet<CKRecordZoneID *> *)zoneIDs;
- (nonnull instancetype)initWithExcludedZoneIDs:(nonnull NSSet<CKRecordZoneID *> *)excludedZoneIDs;
- (nonnull instancetype)initWithRecordIDs:(nullable NSSet<CKRecordID *> *)recordIDs;
- (BOOL)containsRecordID:(nonnull CKRecordID *)recordID;
- (BOOL)containsPendingRecordZoneChange:(nonnull CKSyncEnginePendingRecordZoneChange *)pendingRecordZoneChange;
@end

enum __attribute__((enum_extensibility(open))) CKSyncEngineSyncReason : NSInteger;
typedef enum CKSyncEngineSyncReason CKSyncEngineSyncReason API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private));

enum CKSyncEngineSyncReason : NSInteger {
    CKSyncEngineSyncReasonScheduled,
    CKSyncEngineSyncReasonManual
};

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEngineFetchChangesContext : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, assign) CKSyncEngineSyncReason reason;
@property (readonly, copy) CKSyncEngineFetchChangesOptions * _Nonnull options;
@end

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEngineSendChangesContext : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, assign) CKSyncEngineSyncReason reason;
@property (readonly, copy) CKSyncEngineSendChangesOptions * _Nonnull options;
@end

#ifdef __cplusplus
}
#endif
