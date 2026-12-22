#pragma once
#include <os/availability.h>
#import <WebKit/DOMObject.h>

@class DOMNode;
@protocol DOMNodeFilter;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMNodeIterator : DOMObject
@property (readonly, strong) DOMNode *root;
@property (readonly) unsigned int whatToShow;
@property (readonly, strong) id<DOMNodeFilter> filter;
@property (readonly) BOOL expandEntityReferences;
@property (readonly, strong) DOMNode *referenceNode API_AVAILABLE(macos(10.5));
@property (readonly) BOOL pointerBeforeReferenceNode API_AVAILABLE(macos(10.5));
- (DOMNode *)nextNode;
- (DOMNode *)previousNode;
- (void)detach;
@end

#ifdef __cplusplus
}
#endif
