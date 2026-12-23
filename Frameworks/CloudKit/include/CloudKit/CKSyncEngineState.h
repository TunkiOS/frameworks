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

/// What an engine knows and what is still to be sent.
API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEngineState : NSObject
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// The records that are still to be sent.
@property (readonly, copy) NSArray<CKSyncEnginePendingRecordZoneChange *> * _Nonnull pendingRecordZoneChanges;
/// The zones that are still to be sent.
@property (readonly, copy) NSArray<CKSyncEnginePendingDatabaseChange *> * _Nonnull pendingDatabaseChanges;
/// Whether the program has more to send that it keeps track of itself.
@property (assign) BOOL hasPendingUntrackedChanges;
/// The zones that have something new on the server.
@property (readonly, copy) NSArray<CKRecordZoneID *> * _Nonnull zoneIDsWithUnfetchedServerChanges;
/// Adds records to send.
- (void)addPendingRecordZoneChanges:(nonnull NSArray<CKSyncEnginePendingRecordZoneChange *> *)changes __attribute__((swift_name("add(pendingRecordZoneChanges:)")));
/// Takes back records that were to be sent.
- (void)removePendingRecordZoneChanges:(nonnull NSArray<CKSyncEnginePendingRecordZoneChange *> *)changes __attribute__((swift_name("remove(pendingRecordZoneChanges:)")));
/// Adds zones to send.
- (void)addPendingDatabaseChanges:(nonnull NSArray<CKSyncEnginePendingDatabaseChange *> *)changes __attribute__((swift_name("add(pendingDatabaseChanges:)")));
/// Takes back zones that were to be sent.
- (void)removePendingDatabaseChanges:(nonnull NSArray<CKSyncEnginePendingDatabaseChange *> *)changes __attribute__((swift_name("remove(pendingDatabaseChanges:)")));
@end

/// A state for the program to keep until it runs again.
API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEngineStateSerialization : NSObject <NSSecureCoding>
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
@end

enum __attribute__((enum_extensibility(open))) CKSyncEnginePendingRecordZoneChangeType : NSInteger;
typedef enum CKSyncEnginePendingRecordZoneChangeType CKSyncEnginePendingRecordZoneChangeType API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private));

/// What to do with a record.
enum CKSyncEnginePendingRecordZoneChangeType : NSInteger {
    /// Save it.
    CKSyncEnginePendingRecordZoneChangeTypeSaveRecord,
    /// Delete it.
    CKSyncEnginePendingRecordZoneChangeTypeDeleteRecord
};

/// A record that is still to be sent.
API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEnginePendingRecordZoneChange : NSObject
/// Makes a change of a record.
- (nonnull instancetype)initWithRecordID:(nonnull CKRecordID *)recordID type:(CKSyncEnginePendingRecordZoneChangeType)type __attribute__((objc_designated_initializer)) __attribute__((swift_name("init(_:type:)")));
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// The record.
@property (readonly, copy, nonatomic) CKRecordID * _Nonnull recordID;
/// What to do with it.
@property (readonly, assign, nonatomic) CKSyncEnginePendingRecordZoneChangeType type;
@end

enum __attribute__((enum_extensibility(open))) CKSyncEnginePendingDatabaseChangeType : NSInteger;
typedef enum CKSyncEnginePendingDatabaseChangeType CKSyncEnginePendingDatabaseChangeType API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private));

/// What to do with a zone.
enum CKSyncEnginePendingDatabaseChangeType : NSInteger {
    /// Save it.
    CKSyncEnginePendingDatabaseChangeTypeSaveZone,
    /// Delete it.
    CKSyncEnginePendingDatabaseChangeTypeDeleteZone
};

/// A zone that is still to be sent.
API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private))
@interface CKSyncEnginePendingDatabaseChange : NSObject
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// The zone.
@property (readonly, copy, nonatomic) CKRecordZoneID * _Nonnull zoneID;
/// What to do with it.
@property (readonly, assign, nonatomic) CKSyncEnginePendingDatabaseChangeType type;
@end

/// A zone to save.
API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEnginePendingZoneSave : CKSyncEnginePendingDatabaseChange
/// Makes a change that saves a zone.
- (nonnull instancetype)initWithZone:(nonnull CKRecordZone *)zone __attribute__((swift_name("init(_:)")));
/// The zone.
@property (readonly, copy, nonatomic) CKRecordZone * _Nonnull zone;
@end

/// A zone to delete.
API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEnginePendingZoneDelete : CKSyncEnginePendingDatabaseChange
/// Makes a change that deletes a zone.
- (nonnull instancetype)initWithZoneID:(nonnull CKRecordZoneID *)zoneID __attribute__((swift_name("init(_:)")));
@end

#ifdef __cplusplus
}
#endif
