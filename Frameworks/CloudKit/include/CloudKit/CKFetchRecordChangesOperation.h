#pragma once
#include <os/availability.h>
#import <CloudKit/CKDatabaseOperation.h>
#import <CloudKit/CKRecord.h>
#import <CloudKit/CKServerChangeToken.h>

#ifdef __cplusplus
extern "C" {
#endif

/// An older class that finds what has changed in one zone.
API_DEPRECATED("No longer supported.", macos(10.10, 10.12), ios(8.0, 10.0), tvos(9.0, 10.0), watchos(3.0, 3.0))
@interface CKFetchRecordChangesOperation : CKDatabaseOperation
/// Not for programs.
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
/// Makes an operation for a zone.
- (nonnull instancetype)initWithRecordZoneID:(nonnull CKRecordZoneID *)recordZoneID previousServerChangeToken:(nullable CKServerChangeToken *)previousServerChangeToken;
/// The zone.
@property (copy, nonatomic, nullable) CKRecordZoneID *recordZoneID;
/// Up to where changes are known already, or nil to fetch everything.
@property (copy, nonatomic, nullable) CKServerChangeToken *previousServerChangeToken;
/// How many results to fetch at once, at most. The server decides if it isn't set.
@property (assign, nonatomic) NSUInteger resultsLimit;
/// The fields to fetch, or nil for all.
@property (copy, nonatomic, nullable) NSArray<CKRecordFieldKey> *desiredKeys;
/// Called for each record that has changed.
@property (copy, nonatomic, nullable) void (^recordChangedBlock)(CKRecord * _Nonnull);
/// Called for each record that was deleted.
@property (copy, nonatomic, nullable) void (^recordWithIDWasDeletedBlock)(CKRecordID * _Nonnull);
/// Whether there is more to fetch.
@property (readonly, assign, nonatomic) BOOL moreComing;
/// Called at the end, with the last token.
@property (copy, nonatomic, nullable) void (^fetchRecordChangesCompletionBlock)(CKServerChangeToken * _Nullable __strong, NSData * _Nullable __strong, NSError * _Nullable);
@end

#ifdef __cplusplus
}
#endif
