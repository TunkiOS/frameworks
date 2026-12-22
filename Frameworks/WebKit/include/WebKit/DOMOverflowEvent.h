#pragma once
#include <os/availability.h>
#import <WebKit/DOMEvent.h>

#ifdef __cplusplus
extern "C" {
#endif

enum API_DEPRECATED("No longer supported.", macos(10.5, 10.14)) {
    DOM_HORIZONTAL = 0,
    DOM_VERTICAL = 1,
    DOM_BOTH = 2
};

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.5, 10.14))
@interface DOMOverflowEvent : DOMEvent
@property (readonly) unsigned short orient;
@property (readonly) BOOL horizontalOverflow;
@property (readonly) BOOL verticalOverflow;
- (void)initOverflowEvent:(unsigned short)orient horizontalOverflow:(BOOL)horizontalOverflow verticalOverflow:(BOOL)verticalOverflow;
@end

#ifdef __cplusplus
}
#endif
