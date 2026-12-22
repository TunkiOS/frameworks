#pragma once
#include <os/availability.h>
#import <WebKit/DOMObject.h>
#import <WebKit/DOMEventTarget.h>

@class DOMDocument;
@class DOMElement;
@class DOMNamedNodeMap;
@class DOMNode;
@class DOMNodeList;
@class NSString;

#ifdef __cplusplus
extern "C" {
#endif

enum API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) {
    DOM_ELEMENT_NODE = 1,
    DOM_ATTRIBUTE_NODE = 2,
    DOM_TEXT_NODE = 3,
    DOM_CDATA_SECTION_NODE = 4,
    DOM_ENTITY_REFERENCE_NODE = 5,
    DOM_ENTITY_NODE = 6,
    DOM_PROCESSING_INSTRUCTION_NODE = 7,
    DOM_COMMENT_NODE = 8,
    DOM_DOCUMENT_NODE = 9,
    DOM_DOCUMENT_TYPE_NODE = 10,
    DOM_DOCUMENT_FRAGMENT_NODE = 11,
    DOM_NOTATION_NODE = 12,
    DOM_DOCUMENT_POSITION_DISCONNECTED = 1,
    DOM_DOCUMENT_POSITION_PRECEDING = 2,
    DOM_DOCUMENT_POSITION_FOLLOWING = 4,
    DOM_DOCUMENT_POSITION_CONTAINS = 8,
    DOM_DOCUMENT_POSITION_CONTAINED_BY = 16,
    DOM_DOCUMENT_POSITION_IMPLEMENTATION_SPECIFIC = 32
};

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMNode : DOMObject <DOMEventTarget>
@property (readonly, copy) NSString *nodeName;
@property (copy) NSString *nodeValue;
@property (readonly) unsigned short nodeType;
@property (readonly, strong) DOMNode *parentNode;
@property (readonly, strong) DOMNodeList *childNodes;
@property (readonly, strong) DOMNode *firstChild;
@property (readonly, strong) DOMNode *lastChild;
@property (readonly, strong) DOMNode *previousSibling;
@property (readonly, strong) DOMNode *nextSibling;
@property (readonly, strong) DOMDocument *ownerDocument;
@property (readonly, copy) NSString *namespaceURI;
@property (copy) NSString *prefix;
@property (readonly, copy) NSString *localName;
@property (readonly, strong) DOMNamedNodeMap *attributes;
@property (readonly, copy) NSString *baseURI API_AVAILABLE(macos(10.5));
@property (copy) NSString *textContent API_AVAILABLE(macos(10.5));
@property (readonly, strong) DOMElement *parentElement API_AVAILABLE(macos(10.5));
@property (readonly) BOOL isContentEditable API_AVAILABLE(macos(10.5));
- (DOMNode *)insertBefore:(DOMNode *)newChild refChild:(DOMNode *)refChild API_AVAILABLE(macos(10.5));
- (DOMNode *)replaceChild:(DOMNode *)newChild oldChild:(DOMNode *)oldChild API_AVAILABLE(macos(10.5));
- (DOMNode *)removeChild:(DOMNode *)oldChild;
- (DOMNode *)appendChild:(DOMNode *)newChild;
- (BOOL)hasChildNodes;
- (DOMNode *)cloneNode:(BOOL)deep;
- (void)normalize;
- (BOOL)isSupported:(NSString *)feature version:(NSString *)version API_AVAILABLE(macos(10.5));
- (BOOL)hasAttributes;
- (BOOL)isSameNode:(DOMNode *)other API_AVAILABLE(macos(10.5));
- (BOOL)isEqualNode:(DOMNode *)other API_AVAILABLE(macos(10.5));
- (NSString *)lookupPrefix:(NSString *)namespaceURI API_AVAILABLE(macos(10.5));
- (NSString *)lookupNamespaceURI:(NSString *)prefix API_AVAILABLE(macos(10.5));
- (BOOL)isDefaultNamespace:(NSString *)namespaceURI API_AVAILABLE(macos(10.5));
- (unsigned short)compareDocumentPosition:(DOMNode *)other API_AVAILABLE(macos(10.6));
- (BOOL)contains:(DOMNode *)other API_AVAILABLE(macos(10.5));
@end

@interface DOMNode(DOMNodeDeprecated)
- (DOMNode *)insertBefore:(DOMNode *)newChild :(DOMNode *)refChild API_DEPRECATED("No longer supported.", macos(10.4, 10.5));
- (DOMNode *)replaceChild:(DOMNode *)newChild :(DOMNode *)oldChild API_DEPRECATED("No longer supported.", macos(10.4, 10.5));
- (BOOL)isSupported:(NSString *)feature :(NSString *)version API_DEPRECATED("No longer supported.", macos(10.4, 10.5));
@end

#ifdef __cplusplus
}
#endif
