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

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEngineRecordZoneChangeBatch : NSObject
- (nullable instancetype)initWithPendingChanges:(nonnull NSArray<CKSyncEnginePendingRecordZoneChange *> *)pendingChanges recordProvider:(nonnull CKRecord * _Nullable (^)(CKRecordID * _Nonnull))recordProvider;
- (nonnull instancetype)initWithRecordsToSave:(nullable NSArray<CKRecord *> *)recordsToSave recordIDsToDelete:(nullable NSArray<CKRecordID *> *)recordIDsToDelete atomicByZone:(BOOL)atomicByZone;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, copy) NSArray<CKRecord *> * _Nonnull recordsToSave;
@property (readonly, copy) NSArray<CKRecordID *> * _Nonnull recordIDsToDelete;
@property (assign) BOOL atomicByZone;
@end

#ifdef __cplusplus
}
#endif
