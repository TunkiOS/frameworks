#pragma once
#include <os/availability.h>
#import <CallKit/CXCallAction.h>

#ifdef __cplusplus
extern "C" {
#endif

/// To put a call on hold, or to take it off.
__attribute__((visibility("default"))) API_AVAILABLE(ios(10.0), macCatalyst(13.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos)
@interface CXSetHeldCallAction : CXCallAction
/// Makes an action that puts a call on hold or takes it off.
- (nonnull instancetype)initWithCallUUID:(nonnull NSUUID *)callUUID onHold:(BOOL)onHold __attribute__((objc_designated_initializer));
/// Reads one from an archive.
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)aDecoder __attribute__((objc_designated_initializer));
/// Not for programs: use the method that says what to do.
- (nonnull instancetype)initWithCallUUID:(nonnull NSUUID *)callUUID __attribute__((unavailable));
/// Whether to put it on hold.
@property (getter=isOnHold, nonatomic) BOOL onHold;
@end

#ifdef __cplusplus
}
#endif
