#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CloudKit/CKDatabaseOperation.h>
#import <CloudKit/CKDefines.h>
#import <CloudKit/CKRecord.h>

@class CKQuery;
@class CKRecord;
@class CKRecordZoneID;

#ifdef __cplusplus
extern "C" {
#endif

/// Where to go on with a query that has more results.
API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0))
@interface CKQueryCursor : NSObject <NSCopying, NSSecureCoding>
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
@end

/// Stands for as many results as the server gives.
__attribute__((visibility("default"))) extern const NSUInteger CKQueryOperationMaximumResults API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0));

/// Finds records.
API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0))
@interface CKQueryOperation : CKDatabaseOperation
/// Not for programs.
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
/// Makes an operation for a query.
- (nonnull instancetype)initWithQuery:(nonnull CKQuery *)query;
/// Makes an operation that goes on with an earlier one.
- (nonnull instancetype)initWithCursor:(nonnull CKQueryCursor *)cursor;
/// The query.
@property (copy, nonatomic, nullable) CKQuery *query;
/// Where to go on.
@property (copy, nonatomic, nullable) CKQueryCursor *cursor;
/// The zone to look in, or nil for all.
@property (copy, nonatomic, nullable) CKRecordZoneID *zoneID;
/// How many results to fetch at once, at most. The server decides if it isn't set.
@property (assign, nonatomic) NSUInteger resultsLimit;
/// The fields to fetch, or nil for all.
@property (copy, nonatomic, nullable) NSArray<CKRecordFieldKey> *desiredKeys;
/// Called for each record. `recordMatchedBlock` has taken its place.
@property (copy, nonatomic, nullable) void (^recordFetchedBlock)(CKRecord * _Nonnull) API_DEPRECATED("No longer supported.", ios(8.0, 15.0), macos(10.10, 12.0), tvos(9.0, 15.0), watchos(3.0, 8.0));
/// Called for each record, with the record or an error.
@property (copy, nonatomic, nullable) void (^recordMatchedBlock)(CKRecordID * _Nonnull __strong, CKRecord * _Nullable __strong, NSError * _Nullable) __attribute__((swift_private)) API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0));
/// Called at the end, with a cursor if there is more.
@property (copy, nonatomic, nullable) void (^queryCompletionBlock)(CKQueryCursor * _Nullable __strong, NSError * _Nullable) API_AVAILABLE(ios(8.0), macos(10.10), watchos(3.0));
@end

#ifdef __cplusplus
}
#endif
