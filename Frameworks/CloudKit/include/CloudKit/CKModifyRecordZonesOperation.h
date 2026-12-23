#pragma once
#include <os/availability.h>
#import <CloudKit/CKDatabaseOperation.h>

@class CKRecordZone;
@class CKRecordZoneID;

#ifdef __cplusplus
extern "C" {
#endif

/// Saves and deletes zones.
API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0))
@interface CKModifyRecordZonesOperation : CKDatabaseOperation
/// Not for programs.
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
/// Makes an operation that saves some zones and deletes others.
- (nonnull instancetype)initWithRecordZonesToSave:(nullable NSArray<CKRecordZone *> *)recordZonesToSave recordZoneIDsToDelete:(nullable NSArray<CKRecordZoneID *> *)recordZoneIDsToDelete;
/// The zones to save.
@property (copy, nonatomic, nullable) NSArray<CKRecordZone *> *recordZonesToSave;
/// The zones to delete.
@property (copy, nonatomic, nullable) NSArray<CKRecordZoneID *> *recordZoneIDsToDelete;
/// Called for each zone to save, with the zone or an error.
@property (copy, nonatomic, nullable) void (^perRecordZoneSaveBlock)(CKRecordZoneID * _Nonnull __strong, CKRecordZone * _Nullable __strong, NSError * _Nullable) __attribute__((swift_private)) API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0));
/// Called for each zone to delete, with an error if that failed.
@property (copy, nonatomic, nullable) void (^perRecordZoneDeleteBlock)(CKRecordZoneID * _Nonnull __strong, NSError * _Nullable) __attribute__((swift_private)) API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0));
/// Called at the end.
@property (copy, nonatomic, nullable) void (^modifyRecordZonesCompletionBlock)(NSArray<CKRecordZone *> * _Nullable __strong, NSArray<CKRecordZoneID *> * _Nullable __strong, NSError * _Nullable) API_AVAILABLE(ios(8.0), macos(10.10), watchos(3.0));
@end

#ifdef __cplusplus
}
#endif
