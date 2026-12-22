#pragma once
#include <os/availability.h>
#import <Virtualization/VZDefines.h>

@class VZGraphicsDisplay;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(14.0))
@interface VZGraphicsDevice : NSObject
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, copy) NSArray<VZGraphicsDisplay *> * _Nonnull displays;
@end

#ifdef __cplusplus
}
#endif
