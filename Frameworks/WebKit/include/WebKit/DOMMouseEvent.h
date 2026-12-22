#pragma once
#include <os/availability.h>
#import <WebKit/DOMUIEvent.h>

@class DOMAbstractView;
@class DOMNode;
@class NSString;
@protocol DOMEventTarget;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMMouseEvent : DOMUIEvent
@property (readonly) int screenX;
@property (readonly) int screenY;
@property (readonly) int clientX;
@property (readonly) int clientY;
@property (readonly) BOOL ctrlKey;
@property (readonly) BOOL shiftKey;
@property (readonly) BOOL altKey;
@property (readonly) BOOL metaKey;
@property (readonly) short button;
@property (readonly, strong) id<DOMEventTarget> relatedTarget;
@property (readonly) int offsetX API_AVAILABLE(macos(10.5));
@property (readonly) int offsetY API_AVAILABLE(macos(10.5));
@property (readonly) int x API_AVAILABLE(macos(10.5));
@property (readonly) int y API_AVAILABLE(macos(10.5));
@property (readonly, strong) DOMNode *fromElement API_AVAILABLE(macos(10.5));
@property (readonly, strong) DOMNode *toElement API_AVAILABLE(macos(10.5));
- (void)initMouseEvent:(NSString *)type canBubble:(BOOL)canBubble cancelable:(BOOL)cancelable view:(DOMAbstractView *)view detail:(int)detail screenX:(int)screenX screenY:(int)screenY clientX:(int)clientX clientY:(int)clientY ctrlKey:(BOOL)ctrlKey altKey:(BOOL)altKey shiftKey:(BOOL)shiftKey metaKey:(BOOL)metaKey button:(unsigned short)button relatedTarget:(id<DOMEventTarget>)relatedTarget API_AVAILABLE(macos(10.5));
@end

@interface DOMMouseEvent(DOMMouseEventDeprecated)
- (void)initMouseEvent:(NSString *)type :(BOOL)canBubble :(BOOL)cancelable :(DOMAbstractView *)view :(int)detail :(int)screenX :(int)screenY :(int)clientX :(int)clientY :(BOOL)ctrlKey :(BOOL)altKey :(BOOL)shiftKey :(BOOL)metaKey :(unsigned short)button :(id<DOMEventTarget>)relatedTarget API_DEPRECATED("No longer supported.", macos(10.4, 10.5));
@end

#ifdef __cplusplus
}
#endif
