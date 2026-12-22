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

API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0))
@interface CKFetchRecordZoneChangesOperation : CKDatabaseOperation
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithRecordZoneIDs:(nonnull NSArray<CKRecordZoneID *> *)recordZoneIDs configurationsByRecordZoneID:(nullable NSDictionary<CKRecordZoneID *,CKFetchRecordZoneChangesConfiguration *> *)configurationsByRecordZoneID API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0), watchos(5.0));
@property (copy, nonatomic, nullable) NSArray<CKRecordZoneID *> *recordZoneIDs;
@property (copy, nonatomic, nullable) NSDictionary<CKRecordZoneID *,CKFetchRecordZoneChangesConfiguration *> *configurationsByRecordZoneID API_AVAILABLE(ios(12.0), macos(10.14), tvos(12.0), watchos(5.0));
@property (assign, nonatomic) BOOL fetchAllChanges;
@property (copy, nonatomic, nullable) void (^recordChangedBlock)(CKRecord * _Nonnull) API_DEPRECATED("No longer supported.", ios(10.0, 15.0), macos(10.12, 12.0), tvos(10.0, 15.0), watchos(3.0, 8.0));
@property (copy, nonatomic, nullable) void (^recordWasChangedBlock)(CKRecordID * _Nonnull __strong, CKRecord * _Nullable __strong, NSError * _Nullable) __attribute__((swift_private)) API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0));
@property (copy, nonatomic, nullable) void (^recordWithIDWasDeletedBlock)(CKRecordID * _Nonnull __strong, CKRecordType _Nonnull);
@property (copy, nonatomic, nullable) void (^recordZoneChangeTokensUpdatedBlock)(CKRecordZoneID * _Nonnull __strong, CKServerChangeToken * _Nullable __strong, NSData * _Nullable);
@property (copy, nonatomic, nullable) void (^recordZoneFetchCompletionBlock)(CKRecordZoneID * _Nonnull __strong, CKServerChangeToken * _Nullable __strong, NSData * _Nullable __strong, BOOL, NSError * _Nullable) API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), watchos(3.0));
@property (copy, nonatomic, nullable) void (^fetchRecordZoneChangesCompletionBlock)(NSError * _Nullable) API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), watchos(3.0));
@end

@interface CKFetchRecordZoneChangesOperation(Deprecated)
- (nonnull instancetype)initWithRecordZoneIDs:(nonnull NSArray<CKRecordZoneID *> *)recordZoneIDs optionsByRecordZoneID:(nullable NSDictionary<CKRecordZoneID *,CKFetchRecordZoneChangesOptions *> *)optionsByRecordZoneID API_DEPRECATED("No longer supported.", macos(10.12, 10.14), ios(10.0, 12.0), tvos(10.0, 12.0), watchos(3.0, 5.0));
@property (copy, nonatomic, nullable) NSDictionary<CKRecordZoneID *,CKFetchRecordZoneChangesOptions *> *optionsByRecordZoneID API_DEPRECATED("No longer supported.", ios(10.0, 12.0), macos(10.12, 10.14), tvos(10.0, 12.0), watchos(3.0, 5.0));
@end

API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0), watchos(5.0))
@interface CKFetchRecordZoneChangesConfiguration : NSObject <NSSecureCoding, NSCopying>
@property (copy, nullable) CKServerChangeToken *previousServerChangeToken;
@property (assign) NSUInteger resultsLimit;
@property (copy, nullable) NSArray<CKRecordFieldKey> *desiredKeys;
@end

API_DEPRECATED("No longer supported.", macos(10.12, 10.14), ios(10.0, 12.0), tvos(10.0, 12.0), watchos(3.0, 5.0))
@interface CKFetchRecordZoneChangesOptions : NSObject <NSSecureCoding, NSCopying>
@property (copy, nonatomic, nullable) CKServerChangeToken *previousServerChangeToken;
@property (assign, nonatomic) NSUInteger resultsLimit;
@property (copy, nonatomic, nullable) NSArray<CKRecordFieldKey> *desiredKeys;
@end

#ifdef __cplusplus
}
#endif
