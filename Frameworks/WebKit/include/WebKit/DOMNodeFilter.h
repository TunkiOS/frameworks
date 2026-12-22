#pragma once
#include <os/availability.h>
#import <WebKit/WebKitAvailability.h>
#import <objc/NSObject.h>

@class DOMNode;

#ifdef __cplusplus
extern "C" {
#endif

enum API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) {
    DOM_FILTER_ACCEPT = 1,
    DOM_FILTER_REJECT = 2,
    DOM_FILTER_SKIP = 3,
    DOM_SHOW_ALL = 4294967295U,
    DOM_SHOW_ELEMENT = 1,
    DOM_SHOW_ATTRIBUTE = 2,
    DOM_SHOW_TEXT = 4,
    DOM_SHOW_CDATA_SECTION = 8,
    DOM_SHOW_ENTITY_REFERENCE = 16,
    DOM_SHOW_ENTITY = 32,
    DOM_SHOW_PROCESSING_INSTRUCTION = 64,
    DOM_SHOW_COMMENT = 128,
    DOM_SHOW_DOCUMENT = 256,
    DOM_SHOW_DOCUMENT_TYPE = 512,
    DOM_SHOW_DOCUMENT_FRAGMENT = 1024,
    DOM_SHOW_NOTATION = 2048
};

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@protocol DOMNodeFilter <NSObject>
- (short)acceptNode:(DOMNode *)n;
@end

#ifdef __cplusplus
}
#endif
