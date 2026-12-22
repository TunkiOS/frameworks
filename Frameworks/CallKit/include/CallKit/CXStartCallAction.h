#pragma once
#include <os/availability.h>
#import <CallKit/CXCallAction.h>

@class CXHandle;

#ifdef __cplusplus
extern "C" {
#endif

/// To make a call.
__attribute__((visibility("default"))) API_AVAILABLE(ios(10.0), macCatalyst(13.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos)
@interface CXStartCallAction : CXCallAction
/// Makes an action that calls someone.
- (nonnull instancetype)initWithCallUUID:(nonnull NSUUID *)callUUID handle:(nonnull CXHandle *)handle __attribute__((objc_designated_initializer));
/// Reads one from an archive.
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)aDecoder __attribute__((objc_designated_initializer));
/// Not for programs: use the method that says what to do.
- (nonnull instancetype)initWithCallUUID:(nonnull NSUUID *)callUUID __attribute__((unavailable));
/// Who to call.
@property (copy, nonatomic) CXHandle * _Nonnull handle;
/// The contact that is called, if there is one.
@property (copy, nonatomic, nullable) NSString *contactIdentifier;
/// Whether the call has video.
@property (getter=isVideo, nonatomic) BOOL video;
/// Says when the call was started.
- (void)fulfillWithDateStarted:(nonnull NSDate *)dateStarted;
@end

#ifdef __cplusplus
}
#endif
