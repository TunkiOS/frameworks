#pragma once
#include <os/availability.h>
#import <CallKit/CXCallAction.h>

@class CXHandle;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(10.0), macCatalyst(13.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos)
@interface CXStartCallAction : CXCallAction
- (nonnull instancetype)initWithCallUUID:(nonnull NSUUID *)callUUID handle:(nonnull CXHandle *)handle __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)aDecoder __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithCallUUID:(nonnull NSUUID *)callUUID __attribute__((unavailable));
@property (copy, nonatomic) CXHandle * _Nonnull handle;
@property (copy, nonatomic, nullable) NSString *contactIdentifier;
@property (getter=isVideo, nonatomic) BOOL video;
- (void)fulfillWithDateStarted:(nonnull NSDate *)dateStarted;
@end

#ifdef __cplusplus
}
#endif
