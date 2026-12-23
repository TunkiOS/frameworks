#pragma once
#include <os/availability.h>
#import <CallKit/CXAction.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Something to do with one call.
__attribute__((visibility("default"))) API_AVAILABLE(ios(10.0), macCatalyst(13.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos)
@interface CXCallAction : CXAction
/// The call.
@property (readonly, copy, nonatomic) NSUUID * _Nonnull callUUID;
/// Makes an action for a call.
- (nonnull instancetype)initWithCallUUID:(nonnull NSUUID *)callUUID __attribute__((objc_designated_initializer));
/// Reads one from an archive.
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)aDecoder __attribute__((objc_designated_initializer));
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
