#pragma once
#include <os/availability.h>
#import <CloudKit/CKDatabaseOperation.h>

@class CKRecordZone;
@class CKRecordZoneID;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0))
@interface CKModifyRecordZonesOperation : CKDatabaseOperation
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithRecordZonesToSave:(nullable NSArray<CKRecordZone *> *)recordZonesToSave recordZoneIDsToDelete:(nullable NSArray<CKRecordZoneID *> *)recordZoneIDsToDelete;
@property (copy, nonatomic, nullable) NSArray<CKRecordZone *> *recordZonesToSave;
@property (copy, nonatomic, nullable) NSArray<CKRecordZoneID *> *recordZoneIDsToDelete;
@property (copy, nonatomic, nullable) void (^perRecordZoneSaveBlock)(CKRecordZoneID * _Nonnull __strong, CKRecordZone * _Nullable __strong, NSError * _Nullable) __attribute__((swift_private)) API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0));
@property (copy, nonatomic, nullable) void (^perRecordZoneDeleteBlock)(CKRecordZoneID * _Nonnull __strong, NSError * _Nullable) __attribute__((swift_private)) API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0));
@property (copy, nonatomic, nullable) void (^modifyRecordZonesCompletionBlock)(NSArray<CKRecordZone *> * _Nullable __strong, NSArray<CKRecordZoneID *> * _Nullable __strong, NSError * _Nullable) API_AVAILABLE(ios(8.0), macos(10.10), watchos(3.0));
@end

#ifdef __cplusplus
}
#endif
