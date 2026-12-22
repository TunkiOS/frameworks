#pragma once
#include <os/availability.h>
#import <WebKit/DOMObject.h>

@class DOMNode;
@class DOMXPathResult;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.5, 10.14))
@interface DOMXPathExpression : DOMObject
- (DOMXPathResult *)evaluate:(DOMNode *)contextNode type:(unsigned short)type inResult:(DOMXPathResult *)inResult API_AVAILABLE(macos(10.5));
@end

@interface DOMXPathExpression(DOMXPathExpressionDeprecated)
- (DOMXPathResult *)evaluate:(DOMNode *)contextNode :(unsigned short)type :(DOMXPathResult *)inResult API_DEPRECATED("No longer supported.", macos(10.5, 10.5));
@end

#ifdef __cplusplus
}
#endif
