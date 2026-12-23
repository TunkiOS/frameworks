#pragma once
#include <os/availability.h>
#import <CallKit/CXCallAction.h>

#ifdef __cplusplus
extern "C" {
#endif

/// To mute a call or not.
__attribute__((visibility("default"))) API_AVAILABLE(ios(10.0), macCatalyst(13.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos)
@interface CXSetMutedCallAction : CXCallAction
/// Makes an action that mutes a call or not.
- (nonnull instancetype)initWithCallUUID:(nonnull NSUUID *)callUUID muted:(BOOL)muted;
/// Reads one from an archive.
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)aDecoder __attribute__((objc_designated_initializer));
/// Not for programs: use the method that says what to do.
- (nonnull instancetype)initWithCallUUID:(nonnull NSUUID *)callUUID __attribute__((unavailable));
/// Whether to mute it.
@property (getter=isMuted, nonatomic) BOOL muted;
@end

#ifdef __cplusplus
}
#endif
