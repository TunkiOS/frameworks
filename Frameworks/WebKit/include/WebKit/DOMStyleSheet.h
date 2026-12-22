#pragma once
#include <os/availability.h>
#import <WebKit/DOMObject.h>

@class DOMMediaList;
@class DOMNode;
@class DOMStyleSheet;
@class NSString;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMStyleSheet : DOMObject
@property (readonly, copy) NSString *type;
@property BOOL disabled;
@property (readonly, strong) DOMNode *ownerNode;
@property (readonly, strong) DOMStyleSheet *parentStyleSheet;
@property (readonly, copy) NSString *href;
@property (readonly, copy) NSString *title;
@property (readonly, strong) DOMMediaList *media;
@end

#ifdef __cplusplus
}
#endif
