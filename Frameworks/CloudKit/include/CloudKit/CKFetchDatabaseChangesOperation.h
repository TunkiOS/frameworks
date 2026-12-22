#pragma once
#include <os/availability.h>
#import <CloudKit/CKDatabaseOperation.h>

@class CKRecordZoneID;
@class CKServerChangeToken;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0))
@interface CKFetchDatabaseChangesOperation : CKDatabaseOperation
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithPreviousServerChangeToken:(nullable CKServerChangeToken *)previousServerChangeToken;
@property (copy, nonatomic, nullable) CKServerChangeToken *previousServerChangeToken;
@property (assign, nonatomic) NSUInteger resultsLimit;
@property (assign, nonatomic) BOOL fetchAllChanges;
@property (copy, nonatomic, nullable) void (^recordZoneWithIDChangedBlock)(CKRecordZoneID * _Nonnull);
@property (copy, nonatomic, nullable) void (^recordZoneWithIDWasDeletedBlock)(CKRecordZoneID * _Nonnull);
@property (copy, nonatomic, nullable) void (^recordZoneWithIDWasPurgedBlock)(CKRecordZoneID * _Nonnull) API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (copy, nonatomic, nullable) void (^recordZoneWithIDWasDeletedDueToUserEncryptedDataResetBlock)(CKRecordZoneID * _Nonnull) API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0));
@property (copy, nonatomic, nullable) void (^changeTokenUpdatedBlock)(CKServerChangeToken * _Nonnull);
@property (copy, nonatomic, nullable) void (^fetchDatabaseChangesCompletionBlock)(CKServerChangeToken * _Nullable __strong, BOOL, NSError * _Nullable) API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), watchos(3.0));
@end

#ifdef __cplusplus
}
#endif
