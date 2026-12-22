#pragma once
#include <os/availability.h>
#import <CallKit/CXCallAction.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(10.0), macCatalyst(13.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos)
@interface CXSetMutedCallAction : CXCallAction
- (nonnull instancetype)initWithCallUUID:(nonnull NSUUID *)callUUID muted:(BOOL)muted;
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)aDecoder __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithCallUUID:(nonnull NSUUID *)callUUID __attribute__((unavailable));
@property (getter=isMuted, nonatomic) BOOL muted;
@end

#ifdef __cplusplus
}
#endif
