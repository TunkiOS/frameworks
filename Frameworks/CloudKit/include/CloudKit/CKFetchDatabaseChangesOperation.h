#pragma once
#include <os/availability.h>
#import <CloudKit/CKDatabaseOperation.h>

@class CKRecordZoneID;
@class CKServerChangeToken;

#ifdef __cplusplus
extern "C" {
#endif

/// Finds which zones of a database have changed.
API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0))
@interface CKFetchDatabaseChangesOperation : CKDatabaseOperation
/// Not for programs.
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
/// Makes an operation that finds changes since a token.
- (nonnull instancetype)initWithPreviousServerChangeToken:(nullable CKServerChangeToken *)previousServerChangeToken;
/// Up to where changes are known already, or nil to fetch everything.
@property (copy, nonatomic, nullable) CKServerChangeToken *previousServerChangeToken;
/// How many results to fetch at once, at most. The server decides if it isn't set.
@property (assign, nonatomic) NSUInteger resultsLimit;
/// Whether to go on until there is nothing more.
@property (assign, nonatomic) BOOL fetchAllChanges;
/// Called for each zone that has changed.
@property (copy, nonatomic, nullable) void (^recordZoneWithIDChangedBlock)(CKRecordZoneID * _Nonnull);
/// Called for each zone that was deleted.
@property (copy, nonatomic, nullable) void (^recordZoneWithIDWasDeletedBlock)(CKRecordZoneID * _Nonnull);
/// Called for each zone that the user has deleted in the settings.
@property (copy, nonatomic, nullable) void (^recordZoneWithIDWasPurgedBlock)(CKRecordZoneID * _Nonnull) API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// Called for each zone that is gone because the user has reset their encrypted data.
@property (copy, nonatomic, nullable) void (^recordZoneWithIDWasDeletedDueToUserEncryptedDataResetBlock)(CKRecordZoneID * _Nonnull) API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0));
/// Called with a token that says how far it has come.
@property (copy, nonatomic, nullable) void (^changeTokenUpdatedBlock)(CKServerChangeToken * _Nonnull);
/// Called at the end, with the last token.
@property (copy, nonatomic, nullable) void (^fetchDatabaseChangesCompletionBlock)(CKServerChangeToken * _Nullable __strong, BOOL, NSError * _Nullable) API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), watchos(3.0));
@end

#ifdef __cplusplus
}
#endif
