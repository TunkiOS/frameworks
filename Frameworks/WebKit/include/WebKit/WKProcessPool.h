#pragma once
#include <os/availability.h>
#import <WebKit/WKFoundation.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((swift_attr("@MainActor"))) __attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.10, 12.0), ios(8.0, 15.0), visionos(1.0, 1.0))
@interface WKProcessPool : NSObject <NSSecureCoding>
@end

#ifdef __cplusplus
}
#endif
