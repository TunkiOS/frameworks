#pragma once
#include <os/availability.h>
#import <WebKit/DOMObject.h>

@class DOMNode;
@protocol DOMNodeFilter;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMTreeWalker : DOMObject
@property (readonly, strong) DOMNode *root;
@property (readonly) unsigned int whatToShow;
@property (readonly, strong) id<DOMNodeFilter> filter;
@property (readonly) BOOL expandEntityReferences;
@property (strong) DOMNode *currentNode;
- (DOMNode *)parentNode;
- (DOMNode *)firstChild;
- (DOMNode *)lastChild;
- (DOMNode *)previousSibling;
- (DOMNode *)nextSibling;
- (DOMNode *)previousNode;
- (DOMNode *)nextNode;
@end

#ifdef __cplusplus
}
#endif
