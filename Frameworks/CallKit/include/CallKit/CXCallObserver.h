#pragma once
#include <os/availability.h>
#import <CallKit/CXBase.h>

@class CXCall;
@class CXCallObserver;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(10.0), macCatalyst(13.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos)
@protocol CXCallObserverDelegate <NSObject>
- (void)callObserver:(nonnull CXCallObserver *)callObserver callChanged:(nonnull CXCall *)call;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(10.0), macCatalyst(13.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos)
@interface CXCallObserver : NSObject
@property (readonly, copy, nonatomic) NSArray<CXCall *> * _Nonnull calls;
- (void)setDelegate:(nullable id<CXCallObserverDelegate>)delegate queue:(nullable dispatch_queue_t)queue;
@end

#ifdef __cplusplus
}
#endif
