#pragma once
#include <os/availability.h>
#import <CloudKit/CKDatabaseOperation.h>
#import <CloudKit/CKRecord.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0))
@interface CKFetchRecordsOperation : CKDatabaseOperation
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithRecordIDs:(nonnull NSArray<CKRecordID *> *)recordIDs;
+ (nonnull instancetype)fetchCurrentUserRecordOperation;
@property (copy, nonatomic, nullable) NSArray<CKRecordID *> *recordIDs;
@property (copy, nonatomic, nullable) NSArray<CKRecordFieldKey> *desiredKeys;
@property (copy, nonatomic, nullable) void (^perRecordProgressBlock)(CKRecordID * _Nonnull __strong, double);
@property (copy, nonatomic, nullable) void (^perRecordCompletionBlock)(CKRecord * _Nullable __strong, CKRecordID * _Nullable __strong, NSError * _Nullable) API_AVAILABLE(ios(8.0), macos(10.10), watchos(3.0));
@property (copy, nonatomic, nullable) void (^fetchRecordsCompletionBlock)(NSDictionary<CKRecordID *,CKRecord *> * _Nullable __strong, NSError * _Nullable) API_AVAILABLE(ios(8.0), macos(10.10), watchos(3.0));
@end

#ifdef __cplusplus
}
#endif
