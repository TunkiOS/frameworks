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

enum API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0)) CKDatabaseScope : NSInteger {
    CKDatabaseScopePublic = 1,
    CKDatabaseScopePrivate,
    CKDatabaseScopeShared
};

API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0))
@interface CKDatabase : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (void)addOperation:(nonnull CKDatabaseOperation *)operation;
@property (readonly, assign, nonatomic) CKDatabaseScope databaseScope API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), watchos(3.0));
@end

@interface CKDatabase(ConvenienceMethods)
- (void)fetchRecordWithID:(nonnull CKRecordID *)recordID completionHandler:(nonnull void (^)(CKRecord * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_async(swift_private, 2)));
- (void)saveRecord:(nonnull CKRecord *)record completionHandler:(nonnull void (^)(CKRecord * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_async(swift_private, 2)));
- (void)deleteRecordWithID:(nonnull CKRecordID *)recordID completionHandler:(nonnull void (^)(CKRecordID * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_async(swift_private, 2)));
- (void)performQuery:(nonnull CKQuery *)query inZoneWithID:(nullable CKRecordZoneID *)zoneID completionHandler:(nonnull void (^)(NSArray<CKRecord *> * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_async(swift_private, 3)));
- (void)fetchAllRecordZonesWithCompletionHandler:(nonnull void (^)(NSArray<CKRecordZone *> * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_async(swift_private, 1)));
- (void)fetchRecordZoneWithID:(nonnull CKRecordZoneID *)zoneID completionHandler:(nonnull void (^)(CKRecordZone * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_async(swift_private, 2)));
- (void)saveRecordZone:(nonnull CKRecordZone *)zone completionHandler:(nonnull void (^)(CKRecordZone * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_async(swift_private, 2)));
- (void)deleteRecordZoneWithID:(nonnull CKRecordZoneID *)zoneID completionHandler:(nonnull void (^)(CKRecordZoneID * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_async(swift_private, 2)));
- (void)fetchSubscriptionWithID:(nonnull CKSubscriptionID)subscriptionID completionHandler:(nonnull void (^)(CKSubscription * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0)) __attribute__((swift_async(swift_private, 2)));
- (void)fetchAllSubscriptionsWithCompletionHandler:(nonnull void (^)(NSArray<CKSubscription *> * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0)) __attribute__((swift_async(swift_private, 1)));
- (void)saveSubscription:(nonnull CKSubscription *)subscription completionHandler:(nonnull void (^)(CKSubscription * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0)) __attribute__((swift_async(swift_private, 2)));
- (void)deleteSubscriptionWithID:(nonnull CKSubscriptionID)subscriptionID completionHandler:(nonnull void (^)(CKSubscriptionID _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0)) __attribute__((swift_async(swift_private, 2)));
@end

#ifdef __cplusplus
}
#endif
