#pragma once
#include <os/availability.h>
#import <WebKit/DOMObject.h>
#import <WebKit/DOMCore.h>
#import <WebKit/DOMDocument.h>
#import <WebKit/DOMRangeException.h>

@class DOMDocumentFragment;
@class DOMNode;
@class DOMRange;
@class NSString;

#ifdef __cplusplus
extern "C" {
#endif

enum API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) {
    DOM_START_TO_START = 0,
    DOM_START_TO_END = 1,
    DOM_END_TO_END = 2,
    DOM_END_TO_START = 3,
    DOM_NODE_BEFORE = 0,
    DOM_NODE_AFTER = 1,
    DOM_NODE_BEFORE_AND_AFTER = 2,
    DOM_NODE_INSIDE = 3
};

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMRange : DOMObject
@property (readonly, strong) DOMNode *startContainer;
@property (readonly) int startOffset;
@property (readonly, strong) DOMNode *endContainer;
@property (readonly) int endOffset;
@property (readonly) BOOL collapsed;
@property (readonly, strong) DOMNode *commonAncestorContainer;
@property (readonly, copy) NSString *text API_AVAILABLE(macos(10.5));
- (void)setStart:(DOMNode *)refNode offset:(int)offset API_AVAILABLE(macos(10.5));
- (void)setEnd:(DOMNode *)refNode offset:(int)offset API_AVAILABLE(macos(10.5));
- (void)setStartBefore:(DOMNode *)refNode;
- (void)setStartAfter:(DOMNode *)refNode;
- (void)setEndBefore:(DOMNode *)refNode;
- (void)setEndAfter:(DOMNode *)refNode;
- (void)collapse:(BOOL)toStart;
- (void)selectNode:(DOMNode *)refNode;
- (void)selectNodeContents:(DOMNode *)refNode;
- (short)compareBoundaryPoints:(unsigned short)how sourceRange:(DOMRange *)sourceRange API_AVAILABLE(macos(10.5));
- (void)deleteContents;
- (DOMDocumentFragment *)extractContents;
- (DOMDocumentFragment *)cloneContents;
- (void)insertNode:(DOMNode *)newNode;
- (void)surroundContents:(DOMNode *)newParent;
- (DOMRange *)cloneRange;
- (NSString *)toString;
- (void)detach;
- (DOMDocumentFragment *)createContextualFragment:(NSString *)html API_AVAILABLE(macos(10.5));
- (short)compareNode:(DOMNode *)refNode API_AVAILABLE(macos(10.5));
- (BOOL)intersectsNode:(DOMNode *)refNode API_AVAILABLE(macos(10.5));
- (short)comparePoint:(DOMNode *)refNode offset:(int)offset API_AVAILABLE(macos(10.5));
- (BOOL)isPointInRange:(DOMNode *)refNode offset:(int)offset API_AVAILABLE(macos(10.5));
@end

@interface DOMRange(DOMRangeDeprecated)
- (void)setStart:(DOMNode *)refNode :(int)offset API_DEPRECATED("No longer supported.", macos(10.4, 10.5));
- (void)setEnd:(DOMNode *)refNode :(int)offset API_DEPRECATED("No longer supported.", macos(10.4, 10.5));
- (short)compareBoundaryPoints:(unsigned short)how :(DOMRange *)sourceRange API_DEPRECATED("No longer supported.", macos(10.4, 10.5));
@end

#ifdef __cplusplus
}
#endif
