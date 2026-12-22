#pragma once
#include <os/availability.h>
#import <WebKit/DOMEvent.h>

@class DOMAbstractView;
@class NSString;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMUIEvent : DOMEvent
@property (readonly, strong) DOMAbstractView *view;
@property (readonly) int detail;
@property (readonly) int keyCode API_AVAILABLE(macos(10.5));
@property (readonly) int charCode API_AVAILABLE(macos(10.5));
@property (readonly) int layerX API_DEPRECATED("No longer supported.", macos(10.5, 10.5));
@property (readonly) int layerY API_DEPRECATED("No longer supported.", macos(10.5, 10.5));
@property (readonly) int pageX API_AVAILABLE(macos(10.5));
@property (readonly) int pageY API_AVAILABLE(macos(10.5));
@property (readonly) int which API_AVAILABLE(macos(10.5));
- (void)initUIEvent:(NSString *)type canBubble:(BOOL)canBubble cancelable:(BOOL)cancelable view:(DOMAbstractView *)view detail:(int)detail API_AVAILABLE(macos(10.5));
@end

@interface DOMUIEvent(DOMUIEventDeprecated)
- (void)initUIEvent:(NSString *)type :(BOOL)canBubble :(BOOL)cancelable :(DOMAbstractView *)view :(int)detail API_DEPRECATED("No longer supported.", macos(10.4, 10.5));
@end

#ifdef __cplusplus
}
#endif
