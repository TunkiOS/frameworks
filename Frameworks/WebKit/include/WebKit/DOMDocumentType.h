#pragma once
#include <os/availability.h>
#import <WebKit/DOMNode.h>

@class DOMNamedNodeMap;
@class NSString;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMDocumentType : DOMNode
@property (readonly, copy) NSString *name;
@property (readonly, strong) DOMNamedNodeMap *entities;
@property (readonly, strong) DOMNamedNodeMap *notations;
@property (readonly, copy) NSString *publicId;
@property (readonly, copy) NSString *systemId;
@property (readonly, copy) NSString *internalSubset;
@end

#ifdef __cplusplus
}
#endif
