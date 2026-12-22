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

/// How an engine works.
API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEngineConfiguration : NSObject
/// Makes a configuration. The state is the last one that the program kept, or nil.
- (nonnull instancetype)initWithDatabase:(nonnull CKDatabase *)database stateSerialization:(nullable CKSyncEngineStateSerialization *)stateSerialization delegate:(nonnull id<CKSyncEngineDelegate>)delegate;
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// The database.
@property (strong) CKDatabase * _Nonnull database;
/// The last state that the program kept.
@property (copy, nullable) CKSyncEngineStateSerialization *stateSerialization;
/// Takes what was fetched, and gives what to send.
@property (weak) id<CKSyncEngineDelegate> _Nullable delegate;
/// Whether the engine finds out by itself when to work.
@property (assign) BOOL automaticallySync;
/// The subscription that tells it of changes, or nil for one of its own.
@property (copy, nullable) CKSubscriptionID subscriptionID;
@end

#ifdef __cplusplus
}
#endif
