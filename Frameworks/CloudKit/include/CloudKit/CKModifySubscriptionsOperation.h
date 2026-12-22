#pragma once
#include <os/availability.h>
#import <CloudKit/CKDatabaseOperation.h>
#import <CloudKit/CKSubscription.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.10), ios(8.0), watchos(6.0))
@interface CKModifySubscriptionsOperation : CKDatabaseOperation
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithSubscriptionsToSave:(nullable NSArray<CKSubscription *> *)subscriptionsToSave subscriptionIDsToDelete:(nullable NSArray<CKSubscriptionID> *)subscriptionIDsToDelete;
@property (copy, nonatomic, nullable) NSArray<CKSubscription *> *subscriptionsToSave;
@property (copy, nonatomic, nullable) NSArray<CKSubscriptionID> *subscriptionIDsToDelete;
@property (copy, nonatomic, nullable) void (^perSubscriptionSaveBlock)(CKSubscriptionID _Nonnull __strong, CKSubscription * _Nullable __strong, NSError * _Nullable) __attribute__((swift_private)) API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0));
@property (copy, nonatomic, nullable) void (^perSubscriptionDeleteBlock)(CKSubscriptionID _Nonnull __strong, NSError * _Nullable) __attribute__((swift_private)) API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0));
@property (copy, nonatomic, nullable) void (^modifySubscriptionsCompletionBlock)(NSArray<CKSubscription *> * _Nullable __strong, NSArray<CKSubscriptionID> * _Nullable __strong, NSError * _Nullable);
@end

#ifdef __cplusplus
}
#endif
