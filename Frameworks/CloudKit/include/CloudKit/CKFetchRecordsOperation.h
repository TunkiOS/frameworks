#pragma once
#include <os/availability.h>
#import <CloudKit/CKDatabaseOperation.h>
#import <CloudKit/CKRecord.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Fetches records.
API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0))
@interface CKFetchRecordsOperation : CKDatabaseOperation
/// Not for programs.
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
/// Makes an operation that fetches some records.
- (nonnull instancetype)initWithRecordIDs:(nonnull NSArray<CKRecordID *> *)recordIDs;
/// Makes an operation that fetches the user's own record.
+ (nonnull instancetype)fetchCurrentUserRecordOperation;
/// The records.
@property (copy, nonatomic, nullable) NSArray<CKRecordID *> *recordIDs;
/// The fields to fetch, or nil for all.
@property (copy, nonatomic, nullable) NSArray<CKRecordFieldKey> *desiredKeys;
/// Called while a record's files are on their way, with a number from 0 to 1.
@property (copy, nonatomic, nullable) void (^perRecordProgressBlock)(CKRecordID * _Nonnull __strong, double);
/// Called for each record, with the record or an error.
@property (copy, nonatomic, nullable) void (^perRecordCompletionBlock)(CKRecord * _Nullable __strong, CKRecordID * _Nullable __strong, NSError * _Nullable) API_AVAILABLE(ios(8.0), macos(10.10), watchos(3.0));
/// Called at the end, with the records by their identifiers.
@property (copy, nonatomic, nullable) void (^fetchRecordsCompletionBlock)(NSDictionary<CKRecordID *,CKRecord *> * _Nullable __strong, NSError * _Nullable) API_AVAILABLE(ios(8.0), macos(10.10), watchos(3.0));
@end

#ifdef __cplusplus
}
#endif
