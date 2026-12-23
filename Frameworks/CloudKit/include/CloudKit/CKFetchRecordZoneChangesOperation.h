#pragma once
#include <os/availability.h>
#import <CloudKit/CKDatabaseOperation.h>
#import <CloudKit/CKRecord.h>
#import <CloudKit/CKServerChangeToken.h>

@class CKFetchRecordZoneChangesConfiguration;
@class CKFetchRecordZoneChangesOptions;

#ifdef __cplusplus
extern "C" {
#endif

/// Finds what has changed in some zones.
API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0))
@interface CKFetchRecordZoneChangesOperation : CKDatabaseOperation
/// Not for programs.
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
/// Makes an operation for some zones.
- (nonnull instancetype)initWithRecordZoneIDs:(nonnull NSArray<CKRecordZoneID *> *)recordZoneIDs configurationsByRecordZoneID:(nullable NSDictionary<CKRecordZoneID *,CKFetchRecordZoneChangesConfiguration *> *)configurationsByRecordZoneID API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0), watchos(5.0));
/// The zones.
@property (copy, nonatomic, nullable) NSArray<CKRecordZoneID *> *recordZoneIDs;
/// What to fetch of each zone.
@property (copy, nonatomic, nullable) NSDictionary<CKRecordZoneID *,CKFetchRecordZoneChangesConfiguration *> *configurationsByRecordZoneID API_AVAILABLE(ios(12.0), macos(10.14), tvos(12.0), watchos(5.0));
/// Whether to go on until there is nothing more.
@property (assign, nonatomic) BOOL fetchAllChanges;
/// Called for each record that has changed. `recordWasChangedBlock` has taken its place.
@property (copy, nonatomic, nullable) void (^recordChangedBlock)(CKRecord * _Nonnull) API_DEPRECATED("No longer supported.", ios(10.0, 15.0), macos(10.12, 12.0), tvos(10.0, 15.0), watchos(3.0, 8.0));
/// Called for each record that has changed, with the record or an error.
@property (copy, nonatomic, nullable) void (^recordWasChangedBlock)(CKRecordID * _Nonnull __strong, CKRecord * _Nullable __strong, NSError * _Nullable) __attribute__((swift_private)) API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0));
/// Called for each record that was deleted.
@property (copy, nonatomic, nullable) void (^recordWithIDWasDeletedBlock)(CKRecordID * _Nonnull __strong, CKRecordType _Nonnull);
/// Called with a token that says how far it has come in a zone.
@property (copy, nonatomic, nullable) void (^recordZoneChangeTokensUpdatedBlock)(CKRecordZoneID * _Nonnull __strong, CKServerChangeToken * _Nullable __strong, NSData * _Nullable);
/// Called at the end of each zone.
@property (copy, nonatomic, nullable) void (^recordZoneFetchCompletionBlock)(CKRecordZoneID * _Nonnull __strong, CKServerChangeToken * _Nullable __strong, NSData * _Nullable __strong, BOOL, NSError * _Nullable) API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), watchos(3.0));
/// Called at the end.
@property (copy, nonatomic, nullable) void (^fetchRecordZoneChangesCompletionBlock)(NSError * _Nullable) API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), watchos(3.0));
@end

/// Older names.
@interface CKFetchRecordZoneChangesOperation(Deprecated)
/// Makes an operation for some zones.
- (nonnull instancetype)initWithRecordZoneIDs:(nonnull NSArray<CKRecordZoneID *> *)recordZoneIDs optionsByRecordZoneID:(nullable NSDictionary<CKRecordZoneID *,CKFetchRecordZoneChangesOptions *> *)optionsByRecordZoneID API_DEPRECATED("No longer supported.", macos(10.12, 10.14), ios(10.0, 12.0), tvos(10.0, 12.0), watchos(3.0, 5.0));
/// What to fetch of each zone.
@property (copy, nonatomic, nullable) NSDictionary<CKRecordZoneID *,CKFetchRecordZoneChangesOptions *> *optionsByRecordZoneID API_DEPRECATED("No longer supported.", ios(10.0, 12.0), macos(10.12, 10.14), tvos(10.0, 12.0), watchos(3.0, 5.0));
@end

/// What to fetch of a zone.
API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0), watchos(5.0))
@interface CKFetchRecordZoneChangesConfiguration : NSObject <NSSecureCoding, NSCopying>
/// Up to where changes are known already, or nil to fetch everything.
@property (copy, nullable) CKServerChangeToken *previousServerChangeToken;
/// How many results to fetch at once, at most.
@property (assign) NSUInteger resultsLimit;
/// The fields to fetch, or nil for all.
@property (copy, nullable) NSArray<CKRecordFieldKey> *desiredKeys;
@end

/// The older class for what to fetch of a zone.
API_DEPRECATED("No longer supported.", macos(10.12, 10.14), ios(10.0, 12.0), tvos(10.0, 12.0), watchos(3.0, 5.0))
@interface CKFetchRecordZoneChangesOptions : NSObject <NSSecureCoding, NSCopying>
/// Up to where changes are known already, or nil to fetch everything.
@property (copy, nonatomic, nullable) CKServerChangeToken *previousServerChangeToken;
/// How many results to fetch at once, at most.
@property (assign, nonatomic) NSUInteger resultsLimit;
/// The fields to fetch, or nil for all.
@property (copy, nonatomic, nullable) NSArray<CKRecordFieldKey> *desiredKeys;
@end

#ifdef __cplusplus
}
#endif
