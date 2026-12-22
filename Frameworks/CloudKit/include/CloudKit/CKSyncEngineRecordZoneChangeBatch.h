#pragma once
#include <os/availability.h>

@class CKRecord;
@class CKRecordID;
@class CKRecordZoneID;

#import <CloudKit/CKDefines.h>
#import <CloudKit/CKSyncEngineState.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Records to send together.
API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEngineRecordZoneChangeBatch : NSObject
/// Takes as many changes as can be sent together, or returns nil if there are none. The block gives the records.
- (nullable instancetype)initWithPendingChanges:(nonnull NSArray<CKSyncEnginePendingRecordZoneChange *> *)pendingChanges recordProvider:(nonnull CKRecord * _Nullable (^)(CKRecordID * _Nonnull))recordProvider;
/// Makes a batch of records.
- (nonnull instancetype)initWithRecordsToSave:(nullable NSArray<CKRecord *> *)recordsToSave recordIDsToDelete:(nullable NSArray<CKRecordID *> *)recordIDsToDelete atomicByZone:(BOOL)atomicByZone;
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// The records to save.
@property (readonly, copy) NSArray<CKRecord *> * _Nonnull recordsToSave;
/// The records to delete.
@property (readonly, copy) NSArray<CKRecordID *> * _Nonnull recordIDsToDelete;
/// Whether all of a zone are saved or none.
@property (assign) BOOL atomicByZone;
@end

#ifdef __cplusplus
}
#endif
