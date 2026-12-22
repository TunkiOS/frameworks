#pragma once
#include <os/availability.h>
#import <Cocoa/Cocoa.h>
#import <JavaRuntimeSupport/JRSDefines.h>

typedef CFTypeRef JRSUIRendererRef API_UNAVAILABLE(ios);

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_UNAVAILABLE(ios) JRSUIRendererRef JRSUIRendererCreate(void) __attribute__((cf_returns_retained));
__attribute__((visibility("default"))) API_UNAVAILABLE(ios) void JRSUIRendererRelease(JRSUIRendererRef renderer);
typedef CFTypeRef JRSUIControlRef API_UNAVAILABLE(ios);
__attribute__((visibility("default"))) API_UNAVAILABLE(ios) JRSUIControlRef JRSUIControlCreate(Boolean isFlipped) __attribute__((cf_returns_retained));
__attribute__((visibility("default"))) API_UNAVAILABLE(ios) void JRSUIControlRelease(JRSUIControlRef control);
__attribute__((visibility("default"))) API_UNAVAILABLE(ios) void JRSUIControlDraw(JRSUIRendererRef renderer, JRSUIControlRef control, CGContextRef context, CGRect bounds);

#ifdef __cplusplus
}
#endif
