#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <WebKit/WKFoundation.h>

@class WKFrameInfo;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((swift_attr("@MainActor"))) __attribute__((visibility("default"))) API_AVAILABLE(visionos(27.0)) API_UNAVAILABLE(macos, ios)
@interface WKImmersiveEnvironment : NSObject
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, nonatomic) WKFrameInfo *sourceFrame API_AVAILABLE(visionos(27.0));
@end

#ifdef __cplusplus
}
#endif
