#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CloudKit/CKSubscription.h>

@class CKDatabaseOperation;
@class CKRecord;
@class CKRecordID;
@class CKRecordZone;
@class CKRecordZoneID;
@class CKQuery;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) CKDatabaseScope : NSInteger;
typedef enum CKDatabaseScope CKDatabaseScope;

/// Which database of a container is meant.
enum API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0)) CKDatabaseScope : NSInteger {
    /// The one that everyone can see.
    CKDatabaseScopePublic = 1,
    /// The one that only the user can see.
    CKDatabaseScopePrivate,
    /// The one with what others share.
    CKDatabaseScopeShared
};

/// Records and the zones they are in.
API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0))
@interface CKDatabase : NSObject
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// Starts an operation on the database.
- (void)addOperation:(nonnull CKDatabaseOperation *)operation;
/// Which of the container's databases it is.
@property (readonly, assign, nonatomic) CKDatabaseScope databaseScope API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), watchos(3.0));
@end

/// Single things to fetch, save and delete.
@interface CKDatabase(ConvenienceMethods)
/// Fetches a record.
- (void)fetchRecordWithID:(nonnull CKRecordID *)recordID completionHandler:(nonnull void (^)(CKRecord * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_async(swift_private, 2)));
/// Saves a record, unless the server has a newer one.
- (void)saveRecord:(nonnull CKRecord *)record completionHandler:(nonnull void (^)(CKRecord * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_async(swift_private, 2)));
/// Deletes a record.
- (void)deleteRecordWithID:(nonnull CKRecordID *)recordID completionHandler:(nonnull void (^)(CKRecordID * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_async(swift_private, 2)));
/// Finds records in a zone, or in the default one with nil.
- (void)performQuery:(nonnull CKQuery *)query inZoneWithID:(nullable CKRecordZoneID *)zoneID completionHandler:(nonnull void (^)(NSArray<CKRecord *> * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_async(swift_private, 3)));
/// Fetches all zones.
- (void)fetchAllRecordZonesWithCompletionHandler:(nonnull void (^)(NSArray<CKRecordZone *> * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_async(swift_private, 1)));
/// Fetches a zone.
- (void)fetchRecordZoneWithID:(nonnull CKRecordZoneID *)zoneID completionHandler:(nonnull void (^)(CKRecordZone * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_async(swift_private, 2)));
/// Saves a zone.
- (void)saveRecordZone:(nonnull CKRecordZone *)zone completionHandler:(nonnull void (^)(CKRecordZone * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_async(swift_private, 2)));
/// Deletes a zone with all of its records.
- (void)deleteRecordZoneWithID:(nonnull CKRecordZoneID *)zoneID completionHandler:(nonnull void (^)(CKRecordZoneID * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_async(swift_private, 2)));
/// Fetches a subscription.
- (void)fetchSubscriptionWithID:(nonnull CKSubscriptionID)subscriptionID completionHandler:(nonnull void (^)(CKSubscription * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0)) __attribute__((swift_async(swift_private, 2)));
/// Fetches all subscriptions.
- (void)fetchAllSubscriptionsWithCompletionHandler:(nonnull void (^)(NSArray<CKSubscription *> * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0)) __attribute__((swift_async(swift_private, 1)));
/// Saves a subscription.
- (void)saveSubscription:(nonnull CKSubscription *)subscription completionHandler:(nonnull void (^)(CKSubscription * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0)) __attribute__((swift_async(swift_private, 2)));
/// Deletes a subscription.
- (void)deleteSubscriptionWithID:(nonnull CKSubscriptionID)subscriptionID completionHandler:(nonnull void (^)(CKSubscriptionID _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0)) __attribute__((swift_async(swift_private, 2)));
@end

#ifdef __cplusplus
}
#endif
