#pragma once
#include <os/availability.h>
#import <CallKit/CXBase.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(10.0), macCatalyst(13.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos)
@interface CXCall : NSObject
@property (readonly, copy, nonatomic) NSUUID * _Nonnull UUID;
@property (readonly, getter=isOutgoing, assign, nonatomic) BOOL outgoing;
@property (readonly, getter=isOnHold, assign, nonatomic) BOOL onHold;
@property (readonly, assign, nonatomic) BOOL hasConnected;
@property (readonly, assign, nonatomic) BOOL hasEnded;
- (nonnull instancetype)init __attribute__((unavailable));
- (BOOL)isEqualToCall:(nonnull CXCall *)call;
@end

#ifdef __cplusplus
}
#endif
