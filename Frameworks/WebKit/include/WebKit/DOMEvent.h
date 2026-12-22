#pragma once
#include <os/availability.h>
#import <WebKit/DOMObject.h>

@class NSString;
@protocol DOMEventTarget;

#ifdef __cplusplus
extern "C" {
#endif

enum API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) {
    DOM_NONE = 0,
    DOM_CAPTURING_PHASE = 1,
    DOM_AT_TARGET = 2,
    DOM_BUBBLING_PHASE = 3
};

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMEvent : DOMObject
@property (readonly, copy) NSString *type;
@property (readonly, strong) id<DOMEventTarget> target;
@property (readonly, strong) id<DOMEventTarget> currentTarget;
@property (readonly) unsigned short eventPhase;
@property (readonly) BOOL bubbles;
@property (readonly) BOOL cancelable;
@property (readonly) DOMTimeStamp timeStamp;
@property (readonly, strong) id<DOMEventTarget> srcElement API_AVAILABLE(macos(10.6));
@property BOOL returnValue API_AVAILABLE(macos(10.6));
@property BOOL cancelBubble API_AVAILABLE(macos(10.6));
- (void)stopPropagation;
- (void)preventDefault;
- (void)initEvent:(NSString *)eventTypeArg canBubbleArg:(BOOL)canBubbleArg cancelableArg:(BOOL)cancelableArg API_AVAILABLE(macos(10.5));
@end

@interface DOMEvent(DOMEventDeprecated)
- (void)initEvent:(NSString *)eventTypeArg :(BOOL)canBubbleArg :(BOOL)cancelableArg API_DEPRECATED("No longer supported.", macos(10.4, 10.5));
@end

#ifdef __cplusplus
}
#endif
