#pragma once
#include <os/availability.h>
#import <WebKit/DOMMouseEvent.h>

@class DOMAbstractView;

#ifdef __cplusplus
extern "C" {
#endif

enum API_DEPRECATED("No longer supported.", macos(10.5, 10.14)) {
    DOM_DOM_DELTA_PIXEL = 0,
    DOM_DOM_DELTA_LINE = 1,
    DOM_DOM_DELTA_PAGE = 2
};

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.5, 10.14))
@interface DOMWheelEvent : DOMMouseEvent
@property (readonly) int wheelDeltaX API_AVAILABLE(macos(10.5));
@property (readonly) int wheelDeltaY API_AVAILABLE(macos(10.5));
@property (readonly) int wheelDelta;
@property (readonly) BOOL isHorizontal;
- (void)initWheelEvent:(int)wheelDeltaX wheelDeltaY:(int)wheelDeltaY view:(DOMAbstractView *)view screenX:(int)screenX screenY:(int)screenY clientX:(int)clientX clientY:(int)clientY ctrlKey:(BOOL)ctrlKey altKey:(BOOL)altKey shiftKey:(BOOL)shiftKey metaKey:(BOOL)metaKey API_AVAILABLE(macos(10.5));
@end

#ifdef __cplusplus
}
#endif
