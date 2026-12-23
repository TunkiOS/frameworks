#pragma once
#include <os/availability.h>
#import <CloudKit/CKDatabaseOperation.h>
#import <CloudKit/CKSubscription.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Saves and deletes subscriptions.
API_AVAILABLE(macos(10.10), ios(8.0), watchos(6.0))
@interface CKModifySubscriptionsOperation : CKDatabaseOperation
/// Not for programs.
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
/// Makes an operation that saves some subscriptions and deletes others.
- (nonnull instancetype)initWithSubscriptionsToSave:(nullable NSArray<CKSubscription *> *)subscriptionsToSave subscriptionIDsToDelete:(nullable NSArray<CKSubscriptionID> *)subscriptionIDsToDelete;
/// The subscriptions to save.
@property (copy, nonatomic, nullable) NSArray<CKSubscription *> *subscriptionsToSave;
/// The subscriptions to delete.
@property (copy, nonatomic, nullable) NSArray<CKSubscriptionID> *subscriptionIDsToDelete;
/// Called for each subscription to save, with the subscription or an error.
@property (copy, nonatomic, nullable) void (^perSubscriptionSaveBlock)(CKSubscriptionID _Nonnull __strong, CKSubscription * _Nullable __strong, NSError * _Nullable) __attribute__((swift_private)) API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0));
/// Called for each subscription to delete, with an error if that failed.
@property (copy, nonatomic, nullable) void (^perSubscriptionDeleteBlock)(CKSubscriptionID _Nonnull __strong, NSError * _Nullable) __attribute__((swift_private)) API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0));
/// Called at the end.
@property (copy, nonatomic, nullable) void (^modifySubscriptionsCompletionBlock)(NSArray<CKSubscription *> * _Nullable __strong, NSArray<CKSubscriptionID> * _Nullable __strong, NSError * _Nullable);
@end

#ifdef __cplusplus
}
#endif
