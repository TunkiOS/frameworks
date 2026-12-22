#pragma once
#include <os/availability.h>
#import <CallKit/CXBase.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A call as it is now.
__attribute__((visibility("default"))) API_AVAILABLE(ios(10.0), macCatalyst(13.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos)
@interface CXCall : NSObject
/// What tells the call from others.
@property (readonly, copy, nonatomic) NSUUID * _Nonnull UUID;
/// Whether it was made from here.
@property (readonly, getter=isOutgoing, assign, nonatomic) BOOL outgoing;
/// Whether it is on hold.
@property (readonly, getter=isOnHold, assign, nonatomic) BOOL onHold;
/// Whether both sides were connected at some time.
@property (readonly, assign, nonatomic) BOOL hasConnected;
/// Whether it has ended.
@property (readonly, assign, nonatomic) BOOL hasEnded;
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Whether another object is the same call in the same state.
- (BOOL)isEqualToCall:(nonnull CXCall *)call;
@end

#ifdef __cplusplus
}
#endif
