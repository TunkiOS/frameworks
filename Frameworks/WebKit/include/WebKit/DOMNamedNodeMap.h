#pragma once
#include <os/availability.h>
#import <WebKit/DOMObject.h>

@class DOMNode;
@class NSString;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMNamedNodeMap : DOMObject
@property (readonly) unsigned int length;
- (DOMNode *)getNamedItem:(NSString *)name;
- (DOMNode *)setNamedItem:(DOMNode *)node;
- (DOMNode *)removeNamedItem:(NSString *)name;
- (DOMNode *)item:(unsigned int)index;
- (DOMNode *)getNamedItemNS:(NSString *)namespaceURI localName:(NSString *)localName API_AVAILABLE(macos(10.5));
- (DOMNode *)setNamedItemNS:(DOMNode *)node;
- (DOMNode *)removeNamedItemNS:(NSString *)namespaceURI localName:(NSString *)localName API_AVAILABLE(macos(10.5));
@end

@interface DOMNamedNodeMap(DOMNamedNodeMapDeprecated)
- (DOMNode *)getNamedItemNS:(NSString *)namespaceURI :(NSString *)localName API_DEPRECATED("No longer supported.", macos(10.4, 10.5));
- (DOMNode *)removeNamedItemNS:(NSString *)namespaceURI :(NSString *)localName API_DEPRECATED("No longer supported.", macos(10.4, 10.5));
@end

#ifdef __cplusplus
}
#endif
