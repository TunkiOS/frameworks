#pragma once
#include <os/availability.h>
#import <WebKit/DOMEvent.h>

@class DOMNode;
@class NSString;

#ifdef __cplusplus
extern "C" {
#endif

enum API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) {
    DOM_MODIFICATION = 1,
    DOM_ADDITION = 2,
    DOM_REMOVAL = 3
};

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMMutationEvent : DOMEvent
@property (readonly, strong) DOMNode *relatedNode;
@property (readonly, copy) NSString *prevValue;
@property (readonly, copy) NSString *newValue;
@property (readonly, copy) NSString *attrName;
@property (readonly) unsigned short attrChange;
- (void)initMutationEvent:(NSString *)type canBubble:(BOOL)canBubble cancelable:(BOOL)cancelable relatedNode:(DOMNode *)relatedNode prevValue:(NSString *)prevValue newValue:(NSString *)newValue attrName:(NSString *)attrName attrChange:(unsigned short)attrChange API_AVAILABLE(macos(10.5));
@end

@interface DOMMutationEvent(DOMMutationEventDeprecated)
- (void)initMutationEvent:(NSString *)type :(BOOL)canBubble :(BOOL)cancelable :(DOMNode *)relatedNode :(NSString *)prevValue :(NSString *)newValue :(NSString *)attrName :(unsigned short)attrChange API_DEPRECATED("No longer supported.", macos(10.4, 10.5));
@end

#ifdef __cplusplus
}
#endif
