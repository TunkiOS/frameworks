#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CloudKit/CKDefines.h>

@class CKAsset;
@class CKRecordID;
@class CKRecordZone;
@class CKRecordZoneID;
@class CKSyncEnginePendingRecordZoneChange;
@class CKSyncEnginePendingDatabaseChange;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEngineState : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, copy) NSArray<CKSyncEnginePendingRecordZoneChange *> * _Nonnull pendingRecordZoneChanges;
@property (readonly, copy) NSArray<CKSyncEnginePendingDatabaseChange *> * _Nonnull pendingDatabaseChanges;
@property (assign) BOOL hasPendingUntrackedChanges;
@property (readonly, copy) NSArray<CKRecordZoneID *> * _Nonnull zoneIDsWithUnfetchedServerChanges;
- (void)addPendingRecordZoneChanges:(nonnull NSArray<CKSyncEnginePendingRecordZoneChange *> *)changes __attribute__((swift_name("add(pendingRecordZoneChanges:)")));
- (void)removePendingRecordZoneChanges:(nonnull NSArray<CKSyncEnginePendingRecordZoneChange *> *)changes __attribute__((swift_name("remove(pendingRecordZoneChanges:)")));
- (void)addPendingDatabaseChanges:(nonnull NSArray<CKSyncEnginePendingDatabaseChange *> *)changes __attribute__((swift_name("add(pendingDatabaseChanges:)")));
- (void)removePendingDatabaseChanges:(nonnull NSArray<CKSyncEnginePendingDatabaseChange *> *)changes __attribute__((swift_name("remove(pendingDatabaseChanges:)")));
@end

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEngineStateSerialization : NSObject <NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

enum __attribute__((enum_extensibility(open))) CKSyncEnginePendingRecordZoneChangeType : NSInteger;
typedef enum CKSyncEnginePendingRecordZoneChangeType CKSyncEnginePendingRecordZoneChangeType API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private));

enum CKSyncEnginePendingRecordZoneChangeType : NSInteger {
    CKSyncEnginePendingRecordZoneChangeTypeSaveRecord,
    CKSyncEnginePendingRecordZoneChangeTypeDeleteRecord
};

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEnginePendingRecordZoneChange : NSObject
- (nonnull instancetype)initWithRecordID:(nonnull CKRecordID *)recordID type:(CKSyncEnginePendingRecordZoneChangeType)type __attribute__((objc_designated_initializer)) __attribute__((swift_name("init(_:type:)")));
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, copy, nonatomic) CKRecordID * _Nonnull recordID;
@property (readonly, assign, nonatomic) CKSyncEnginePendingRecordZoneChangeType type;
@end

enum __attribute__((enum_extensibility(open))) CKSyncEnginePendingDatabaseChangeType : NSInteger;
typedef enum CKSyncEnginePendingDatabaseChangeType CKSyncEnginePendingDatabaseChangeType API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private));

enum CKSyncEnginePendingDatabaseChangeType : NSInteger {
    CKSyncEnginePendingDatabaseChangeTypeSaveZone,
    CKSyncEnginePendingDatabaseChangeTypeDeleteZone
};

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private))
@interface CKSyncEnginePendingDatabaseChange : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, copy, nonatomic) CKRecordZoneID * _Nonnull zoneID;
@property (readonly, assign, nonatomic) CKSyncEnginePendingDatabaseChangeType type;
@end

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEnginePendingZoneSave : CKSyncEnginePendingDatabaseChange
- (nonnull instancetype)initWithZone:(nonnull CKRecordZone *)zone __attribute__((swift_name("init(_:)")));
@property (readonly, copy, nonatomic) CKRecordZone * _Nonnull zone;
@end

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEnginePendingZoneDelete : CKSyncEnginePendingDatabaseChange
- (nonnull instancetype)initWithZoneID:(nonnull CKRecordZoneID *)zoneID __attribute__((swift_name("init(_:)")));
@end

#ifdef __cplusplus
}
#endif
