#pragma once
#include <os/availability.h>
#import <CloudKit/CKDatabaseOperation.h>

@class CKRecordZone;
@class CKRecordZoneID;

#ifdef __cplusplus
extern "C" {
#endif

/// Fetches zones.
API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0))
@interface CKFetchRecordZonesOperation : CKDatabaseOperation
/// Makes an operation that fetches all zones.
+ (nonnull instancetype)fetchAllRecordZonesOperation;
/// Not for programs.
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
/// Makes an operation that fetches some zones.
- (nonnull instancetype)initWithRecordZoneIDs:(nonnull NSArray<CKRecordZoneID *> *)zoneIDs;
/// The zones, or nil for all.
@property (copy, nonatomic, nullable) NSArray<CKRecordZoneID *> *recordZoneIDs;
/// Called for each zone, with the zone or an error.
@property (copy, nonatomic, nullable) void (^perRecordZoneCompletionBlock)(CKRecordZoneID * _Nonnull __strong, CKRecordZone * _Nullable __strong, NSError * _Nullable) __attribute__((swift_private)) API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0));
/// Called at the end, with the zones by their identifiers.
@property (copy, nonatomic, nullable) void (^fetchRecordZonesCompletionBlock)(NSDictionary<CKRecordZoneID *,CKRecordZone *> * _Nullable __strong, NSError * _Nullable) API_AVAILABLE(ios(8.0), macos(10.10), watchos(3.0));
@end

#ifdef __cplusplus
}
#endif
