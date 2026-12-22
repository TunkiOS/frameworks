#pragma once
#include <os/availability.h>
#import <CallKit/CXAction.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(10.0), macCatalyst(13.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos)
@interface CXCallAction : CXAction
@property (readonly, copy, nonatomic) NSUUID * _Nonnull callUUID;
- (nonnull instancetype)initWithCallUUID:(nonnull NSUUID *)callUUID __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)aDecoder __attribute__((objc_designated_initializer));
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
