#pragma once
#include <os/availability.h>
#import <CloudKit/CKDatabaseOperation.h>
#import <CloudKit/CKRecord.h>
#import <CloudKit/CKServerChangeToken.h>

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(10.10, 10.12), ios(8.0, 10.0), tvos(9.0, 10.0), watchos(3.0, 3.0))
@interface CKFetchRecordChangesOperation : CKDatabaseOperation
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithRecordZoneID:(nonnull CKRecordZoneID *)recordZoneID previousServerChangeToken:(nullable CKServerChangeToken *)previousServerChangeToken;
@property (copy, nonatomic, nullable) CKRecordZoneID *recordZoneID;
@property (copy, nonatomic, nullable) CKServerChangeToken *previousServerChangeToken;
@property (assign, nonatomic) NSUInteger resultsLimit;
@property (copy, nonatomic, nullable) NSArray<CKRecordFieldKey> *desiredKeys;
@property (copy, nonatomic, nullable) void (^recordChangedBlock)(CKRecord * _Nonnull);
@property (copy, nonatomic, nullable) void (^recordWithIDWasDeletedBlock)(CKRecordID * _Nonnull);
@property (readonly, assign, nonatomic) BOOL moreComing;
@property (copy, nonatomic, nullable) void (^fetchRecordChangesCompletionBlock)(CKServerChangeToken * _Nullable __strong, NSData * _Nullable __strong, NSError * _Nullable);
@end

#ifdef __cplusplus
}
#endif
