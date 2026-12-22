#pragma once
#include <os/availability.h>
#import <Cocoa/Cocoa.h>
#import <JavaRuntimeSupport/JRSDefines.h>
#import <JavaRuntimeSupport/JRSUIControl.h>
#import <JavaRuntimeSupport/JRSUIProperties.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_UNAVAILABLE(ios) Boolean JRSUIControlShouldScrollToClick(void);
__attribute__((visibility("default"))) API_UNAVAILABLE(ios) CGRect JRSUIControlGetScrollBarPartBounds(JRSUIControlRef control, CGRect frame, JRSUIScrollBarPart part);
__attribute__((visibility("default"))) API_UNAVAILABLE(ios) CGFloat JRSUIControlGetScrollBarOffsetFor(JRSUIControlRef control, CGRect frame, CGFloat offset, CGFloat visibleAmount, CGFloat extent);

#ifdef __cplusplus
}
#endif
