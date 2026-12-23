#pragma once
#include <os/availability.h>
#import <CloudKit/CKDatabaseOperation.h>
#import <CloudKit/CKDefines.h>
#import <CloudKit/CKSubscription.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Fetches subscriptions.
API_AVAILABLE(macos(10.10), ios(8.0), watchos(6.0))
@interface CKFetchSubscriptionsOperation : CKDatabaseOperation
/// Makes an operation that fetches all subscriptions.
+ (nonnull instancetype)fetchAllSubscriptionsOperation;
/// Not for programs.
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
/// Makes an operation that fetches some subscriptions.
- (nonnull instancetype)initWithSubscriptionIDs:(nonnull NSArray<CKSubscriptionID> *)subscriptionIDs;
/// The subscriptions, or nil for all.
@property (copy, nonatomic, nullable) NSArray<CKSubscriptionID> *subscriptionIDs;
/// Called for each subscription, with the subscription or an error.
@property (copy, nonatomic, nullable) void (^perSubscriptionCompletionBlock)(CKSubscriptionID _Nonnull __strong, CKSubscription * _Nullable __strong, NSError * _Nullable) __attribute__((swift_private)) API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0));
/// Called at the end, with the subscriptions by their identifiers.
@property (copy, nonatomic, nullable) void (^fetchSubscriptionCompletionBlock)(NSDictionary<CKSubscriptionID,CKSubscription *> * _Nullable __strong, NSError * _Nullable) API_AVAILABLE(ios(8.0), macos(10.10), watchos(6.0));
@end

#ifdef __cplusplus
}
#endif
