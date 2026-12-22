#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CloudKit/CKSubscription.h>

@class CKDatabase;
@class CKSyncEngineStateSerialization;
@protocol CKSyncEngineDelegate;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEngineConfiguration : NSObject
- (nonnull instancetype)initWithDatabase:(nonnull CKDatabase *)database stateSerialization:(nullable CKSyncEngineStateSerialization *)stateSerialization delegate:(nonnull id<CKSyncEngineDelegate>)delegate;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (strong) CKDatabase * _Nonnull database;
@property (copy, nullable) CKSyncEngineStateSerialization *stateSerialization;
@property (weak) id<CKSyncEngineDelegate> _Nullable delegate;
@property (assign) BOOL automaticallySync;
@property (copy, nullable) CKSubscriptionID subscriptionID;
@end

#ifdef __cplusplus
}
#endif
