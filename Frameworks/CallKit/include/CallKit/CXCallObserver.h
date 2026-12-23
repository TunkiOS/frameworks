#pragma once
#include <os/availability.h>
#import <CallKit/CXBase.h>

@class CXCall;
@class CXCallObserver;

#ifdef __cplusplus
extern "C" {
#endif

/// Follows calls.
__attribute__((visibility("default"))) API_AVAILABLE(ios(10.0), macCatalyst(13.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos)
@protocol CXCallObserverDelegate <NSObject>
/// Something about a call has changed.
- (void)callObserver:(nonnull CXCallObserver *)callObserver callChanged:(nonnull CXCall *)call;
@end

/// Knows the calls that there are.
__attribute__((visibility("default"))) API_AVAILABLE(ios(10.0), macCatalyst(13.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos)
@interface CXCallObserver : NSObject
/// The calls as they are now.
@property (readonly, copy, nonatomic) NSArray<CXCall *> * _Nonnull calls;
/// Sets what is told of changes, and the queue for that. Without one it is the main queue.
- (void)setDelegate:(nullable id<CXCallObserverDelegate>)delegate queue:(nullable dispatch_queue_t)queue;
@end

#ifdef __cplusplus
}
#endif
