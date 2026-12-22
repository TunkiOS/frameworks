#pragma once
#include <os/availability.h>
#import <CallKit/CXCallAction.h>

#ifdef __cplusplus
extern "C" {
#endif

/// To join a call with another, or to leave it.
__attribute__((visibility("default"))) API_AVAILABLE(ios(10.0), macCatalyst(13.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos)
@interface CXSetGroupCallAction : CXCallAction
/// Makes an action that joins two calls, or that lets one leave if the other is nil.
- (nonnull instancetype)initWithCallUUID:(nonnull NSUUID *)callUUID callUUIDToGroupWith:(nullable NSUUID *)callUUIDToGroupWith __attribute__((objc_designated_initializer));
/// Reads one from an archive.
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)aDecoder __attribute__((objc_designated_initializer));
/// Not for programs: use the method that says what to do.
- (nonnull instancetype)initWithCallUUID:(nonnull NSUUID *)callUUID __attribute__((unavailable));
/// The other call, or nil to leave the group.
@property (copy, nonatomic, nullable) NSUUID *callUUIDToGroupWith;
@end

#ifdef __cplusplus
}
#endif
