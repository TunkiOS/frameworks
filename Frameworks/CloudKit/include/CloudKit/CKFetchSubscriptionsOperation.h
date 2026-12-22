#pragma once
#include <os/availability.h>
#import <CloudKit/CKDatabaseOperation.h>
#import <CloudKit/CKDefines.h>
#import <CloudKit/CKSubscription.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.10), ios(8.0), watchos(6.0))
@interface CKFetchSubscriptionsOperation : CKDatabaseOperation
+ (nonnull instancetype)fetchAllSubscriptionsOperation;
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithSubscriptionIDs:(nonnull NSArray<CKSubscriptionID> *)subscriptionIDs;
@property (copy, nonatomic, nullable) NSArray<CKSubscriptionID> *subscriptionIDs;
@property (copy, nonatomic, nullable) void (^perSubscriptionCompletionBlock)(CKSubscriptionID _Nonnull __strong, CKSubscription * _Nullable __strong, NSError * _Nullable) __attribute__((swift_private)) API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0));
@property (copy, nonatomic, nullable) void (^fetchSubscriptionCompletionBlock)(NSDictionary<CKSubscriptionID,CKSubscription *> * _Nullable __strong, NSError * _Nullable) API_AVAILABLE(ios(8.0), macos(10.10), watchos(6.0));
@end

#ifdef __cplusplus
}
#endif
