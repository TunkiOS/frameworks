#pragma once
#include <os/availability.h>
#import <WebKit/DOMNode.h>

@class DOMAttr;
@class DOMCSSStyleDeclaration;
@class DOMElement;
@class DOMNodeList;
@class NSString;

#ifdef __cplusplus
extern "C" {
#endif

enum API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) {
    DOM_ALLOW_KEYBOARD_INPUT = 1
};

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMElement : DOMNode
@property (readonly, copy) NSString *tagName;
@property (readonly, strong) DOMCSSStyleDeclaration *style;
@property (readonly) int offsetLeft;
@property (readonly) int offsetTop;
@property (readonly) int offsetWidth;
@property (readonly) int offsetHeight;
@property (readonly) int clientLeft API_AVAILABLE(macos(10.5));
@property (readonly) int clientTop API_AVAILABLE(macos(10.5));
@property (readonly) int clientWidth;
@property (readonly) int clientHeight;
@property int scrollLeft;
@property int scrollTop;
@property (readonly) int scrollWidth;
@property (readonly) int scrollHeight;
@property (readonly, strong) DOMElement *offsetParent;
@property (copy) NSString *innerHTML;
@property (copy) NSString *outerHTML;
@property (copy) NSString *className;
@property (readonly, copy) NSString *innerText API_AVAILABLE(macos(10.5));
@property (readonly, strong) DOMElement *previousElementSibling API_AVAILABLE(macos(10.6));
@property (readonly, strong) DOMElement *nextElementSibling API_AVAILABLE(macos(10.6));
@property (readonly, strong) DOMElement *firstElementChild API_AVAILABLE(macos(10.6));
@property (readonly, strong) DOMElement *lastElementChild API_AVAILABLE(macos(10.6));
@property (readonly) unsigned int childElementCount API_AVAILABLE(macos(10.6));
- (NSString *)getAttribute:(NSString *)name;
- (void)setAttribute:(NSString *)name value:(NSString *)value API_AVAILABLE(macos(10.5));
- (void)removeAttribute:(NSString *)name;
- (DOMAttr *)getAttributeNode:(NSString *)name;
- (DOMAttr *)setAttributeNode:(DOMAttr *)newAttr;
- (DOMAttr *)removeAttributeNode:(DOMAttr *)oldAttr;
- (DOMNodeList *)getElementsByTagName:(NSString *)name;
- (NSString *)getAttributeNS:(NSString *)namespaceURI localName:(NSString *)localName API_AVAILABLE(macos(10.5));
- (void)setAttributeNS:(NSString *)namespaceURI qualifiedName:(NSString *)qualifiedName value:(NSString *)value API_AVAILABLE(macos(10.5));
- (void)removeAttributeNS:(NSString *)namespaceURI localName:(NSString *)localName API_AVAILABLE(macos(10.5));
- (DOMNodeList *)getElementsByTagNameNS:(NSString *)namespaceURI localName:(NSString *)localName API_AVAILABLE(macos(10.5));
- (DOMAttr *)getAttributeNodeNS:(NSString *)namespaceURI localName:(NSString *)localName API_AVAILABLE(macos(10.5));
- (DOMAttr *)setAttributeNodeNS:(DOMAttr *)newAttr;
- (BOOL)hasAttribute:(NSString *)name;
- (BOOL)hasAttributeNS:(NSString *)namespaceURI localName:(NSString *)localName API_AVAILABLE(macos(10.5));
- (void)focus API_AVAILABLE(macos(10.6));
- (void)blur API_AVAILABLE(macos(10.6));
- (void)scrollIntoView:(BOOL)alignWithTop API_AVAILABLE(macos(10.5));
- (void)scrollIntoViewIfNeeded:(BOOL)centerIfNeeded API_AVAILABLE(macos(10.5));
- (DOMNodeList *)getElementsByClassName:(NSString *)name API_AVAILABLE(macos(10.6));
- (void)webkitRequestFullScreen:(unsigned short)flags API_AVAILABLE(macos(10.6));
- (DOMElement *)querySelector:(NSString *)selectors API_AVAILABLE(macos(10.6));
- (DOMNodeList *)querySelectorAll:(NSString *)selectors API_AVAILABLE(macos(10.6));
@end

@interface DOMElement(DOMElementDeprecated)
- (void)setAttribute:(NSString *)name :(NSString *)value API_DEPRECATED("No longer supported.", macos(10.4, 10.5));
- (NSString *)getAttributeNS:(NSString *)namespaceURI :(NSString *)localName API_DEPRECATED("No longer supported.", macos(10.4, 10.5));
- (void)setAttributeNS:(NSString *)namespaceURI :(NSString *)qualifiedName :(NSString *)value API_DEPRECATED("No longer supported.", macos(10.4, 10.5));
- (void)removeAttributeNS:(NSString *)namespaceURI :(NSString *)localName API_DEPRECATED("No longer supported.", macos(10.4, 10.5));
- (DOMNodeList *)getElementsByTagNameNS:(NSString *)namespaceURI :(NSString *)localName API_DEPRECATED("No longer supported.", macos(10.4, 10.5));
- (DOMAttr *)getAttributeNodeNS:(NSString *)namespaceURI :(NSString *)localName API_DEPRECATED("No longer supported.", macos(10.4, 10.5));
- (BOOL)hasAttributeNS:(NSString *)namespaceURI :(NSString *)localName API_DEPRECATED("No longer supported.", macos(10.4, 10.5));
- (void)scrollByLines:(int)lines API_DEPRECATED("No longer supported.", macos(10.5, 10.14));
- (void)scrollByPages:(int)pages API_DEPRECATED("No longer supported.", macos(10.5, 10.14));
@end

#ifdef __cplusplus
}
#endif
