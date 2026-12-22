#pragma once
#include <os/availability.h>
#import <Virtualization/VZEFISignature.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0)) __attribute__((swift_private))
@interface VZEFISignatureSHA256Hash : VZEFISignature
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithData:(nonnull NSData *)data __attribute__((objc_designated_initializer));
@property (readonly, copy) NSData * _Nonnull data;
@end

#ifdef __cplusplus
}
#endif
