#pragma once
#include <os/availability.h>
#import <WebKit/DOMNode.h>

@class DOMAbstractView;
@class DOMAttr;
@class DOMCDATASection;
@class DOMCSSRuleList;
@class DOMCSSStyleDeclaration;
@class DOMComment;
@class DOMDocumentFragment;
@class DOMDocumentType;
@class DOMElement;
@class DOMEntityReference;
@class DOMEvent;
@class DOMHTMLCollection;
@class DOMHTMLElement;
@class DOMImplementation;
@class DOMNode;
@class DOMNodeIterator;
@class DOMNodeList;
@class DOMProcessingInstruction;
@class DOMRange;
@class DOMStyleSheetList;
@class DOMText;
@class DOMTreeWalker;
@class DOMXPathExpression;
@class DOMXPathResult;
@class NSString;
@protocol DOMNodeFilter;
@protocol DOMXPathNSResolver;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMDocument : DOMNode
@property (readonly, strong) DOMDocumentType *doctype;
@property (readonly, strong) DOMImplementation *implementation;
@property (readonly, strong) DOMElement *documentElement;
@property (readonly, copy) NSString *inputEncoding API_AVAILABLE(macos(10.5));
@property (readonly, copy) NSString *xmlEncoding API_AVAILABLE(macos(10.5));
@property (copy) NSString *xmlVersion API_AVAILABLE(macos(10.5));
@property BOOL xmlStandalone API_AVAILABLE(macos(10.5));
@property (copy) NSString *documentURI API_AVAILABLE(macos(10.5));
@property (readonly, strong) DOMAbstractView *defaultView;
@property (readonly, strong) DOMStyleSheetList *styleSheets;
@property (copy) NSString *title;
@property (readonly, copy) NSString *referrer;
@property (readonly, copy) NSString *domain;
@property (readonly, copy) NSString *URL;
@property (copy) NSString *cookie;
@property (strong) DOMHTMLElement *body;
@property (readonly, strong) DOMHTMLCollection *images;
@property (readonly, strong) DOMHTMLCollection *applets;
@property (readonly, strong) DOMHTMLCollection *links;
@property (readonly, strong) DOMHTMLCollection *forms;
@property (readonly, strong) DOMHTMLCollection *anchors;
@property (readonly, copy) NSString *lastModified API_AVAILABLE(macos(10.6));
@property (copy) NSString *charset API_AVAILABLE(macos(10.5));
@property (readonly, copy) NSString *defaultCharset API_AVAILABLE(macos(10.5));
@property (readonly, copy) NSString *readyState API_AVAILABLE(macos(10.5));
@property (readonly, copy) NSString *characterSet API_AVAILABLE(macos(10.5));
@property (readonly, copy) NSString *preferredStylesheetSet API_AVAILABLE(macos(10.5));
@property (copy) NSString *selectedStylesheetSet API_AVAILABLE(macos(10.5));
@property (readonly, strong) DOMElement *activeElement API_AVAILABLE(macos(10.6));
- (DOMElement *)createElement:(NSString *)tagName;
- (DOMDocumentFragment *)createDocumentFragment;
- (DOMText *)createTextNode:(NSString *)data;
- (DOMComment *)createComment:(NSString *)data;
- (DOMCDATASection *)createCDATASection:(NSString *)data;
- (DOMProcessingInstruction *)createProcessingInstruction:(NSString *)target data:(NSString *)data API_AVAILABLE(macos(10.5));
- (DOMAttr *)createAttribute:(NSString *)name;
- (DOMEntityReference *)createEntityReference:(NSString *)name;
- (DOMNodeList *)getElementsByTagName:(NSString *)tagname;
- (DOMNode *)importNode:(DOMNode *)importedNode deep:(BOOL)deep API_AVAILABLE(macos(10.5));
- (DOMElement *)createElementNS:(NSString *)namespaceURI qualifiedName:(NSString *)qualifiedName API_AVAILABLE(macos(10.5));
- (DOMAttr *)createAttributeNS:(NSString *)namespaceURI qualifiedName:(NSString *)qualifiedName API_AVAILABLE(macos(10.5));
- (DOMNodeList *)getElementsByTagNameNS:(NSString *)namespaceURI localName:(NSString *)localName API_AVAILABLE(macos(10.5));
- (DOMNode *)adoptNode:(DOMNode *)source API_AVAILABLE(macos(10.5));
- (DOMEvent *)createEvent:(NSString *)eventType;
- (DOMRange *)createRange;
- (DOMNodeIterator *)createNodeIterator:(DOMNode *)root whatToShow:(unsigned int)whatToShow filter:(id<DOMNodeFilter>)filter expandEntityReferences:(BOOL)expandEntityReferences API_AVAILABLE(macos(10.5));
- (DOMTreeWalker *)createTreeWalker:(DOMNode *)root whatToShow:(unsigned int)whatToShow filter:(id<DOMNodeFilter>)filter expandEntityReferences:(BOOL)expandEntityReferences API_AVAILABLE(macos(10.5));
- (DOMCSSStyleDeclaration *)getOverrideStyle:(DOMElement *)element pseudoElement:(NSString *)pseudoElement API_AVAILABLE(macos(10.5));
- (DOMXPathExpression *)createExpression:(NSString *)expression resolver:(id<DOMXPathNSResolver>)resolver API_AVAILABLE(macos(10.5));
- (id<DOMXPathNSResolver>)createNSResolver:(DOMNode *)nodeResolver API_AVAILABLE(macos(10.5));
- (DOMXPathResult *)evaluate:(NSString *)expression contextNode:(DOMNode *)contextNode resolver:(id<DOMXPathNSResolver>)resolver type:(unsigned short)type inResult:(DOMXPathResult *)inResult API_AVAILABLE(macos(10.5));
- (BOOL)execCommand:(NSString *)command userInterface:(BOOL)userInterface value:(NSString *)value API_AVAILABLE(macos(10.5));
- (BOOL)execCommand:(NSString *)command userInterface:(BOOL)userInterface API_AVAILABLE(macos(10.5));
- (BOOL)execCommand:(NSString *)command API_AVAILABLE(macos(10.5));
- (BOOL)queryCommandEnabled:(NSString *)command API_AVAILABLE(macos(10.5));
- (BOOL)queryCommandIndeterm:(NSString *)command API_AVAILABLE(macos(10.5));
- (BOOL)queryCommandState:(NSString *)command API_AVAILABLE(macos(10.5));
- (BOOL)queryCommandSupported:(NSString *)command API_AVAILABLE(macos(10.5));
- (NSString *)queryCommandValue:(NSString *)command API_AVAILABLE(macos(10.5));
- (DOMNodeList *)getElementsByName:(NSString *)elementName;
- (DOMElement *)elementFromPoint:(int)x y:(int)y API_AVAILABLE(macos(10.5));
- (DOMCSSStyleDeclaration *)createCSSStyleDeclaration API_AVAILABLE(macos(10.5));
- (DOMCSSStyleDeclaration *)getComputedStyle:(DOMElement *)element pseudoElement:(NSString *)pseudoElement API_AVAILABLE(macos(10.5));
- (DOMCSSRuleList *)getMatchedCSSRules:(DOMElement *)element pseudoElement:(NSString *)pseudoElement API_AVAILABLE(macos(10.5));
- (DOMCSSRuleList *)getMatchedCSSRules:(DOMElement *)element pseudoElement:(NSString *)pseudoElement authorOnly:(BOOL)authorOnly API_AVAILABLE(macos(10.5));
- (DOMNodeList *)getElementsByClassName:(NSString *)classNames API_AVAILABLE(macos(10.6));
- (BOOL)hasFocus API_AVAILABLE(macos(10.6));
- (void)webkitCancelFullScreen API_AVAILABLE(macos(10.6));
- (DOMElement *)getElementById:(NSString *)elementId;
- (DOMElement *)querySelector:(NSString *)selectors API_AVAILABLE(macos(10.6));
- (DOMNodeList *)querySelectorAll:(NSString *)selectors API_AVAILABLE(macos(10.6));
@end

@interface DOMDocument(DOMDocumentDeprecated)
- (DOMProcessingInstruction *)createProcessingInstruction:(NSString *)target :(NSString *)data API_DEPRECATED("No longer supported.", macos(10.4, 10.5));
- (DOMNode *)importNode:(DOMNode *)importedNode :(BOOL)deep API_DEPRECATED("No longer supported.", macos(10.4, 10.5));
- (DOMElement *)createElementNS:(NSString *)namespaceURI :(NSString *)qualifiedName API_DEPRECATED("No longer supported.", macos(10.4, 10.5));
- (DOMAttr *)createAttributeNS:(NSString *)namespaceURI :(NSString *)qualifiedName API_DEPRECATED("No longer supported.", macos(10.4, 10.5));
- (DOMNodeList *)getElementsByTagNameNS:(NSString *)namespaceURI :(NSString *)localName API_DEPRECATED("No longer supported.", macos(10.4, 10.5));
- (DOMNodeIterator *)createNodeIterator:(DOMNode *)root :(unsigned int)whatToShow :(id<DOMNodeFilter>)filter :(BOOL)expandEntityReferences API_DEPRECATED("No longer supported.", macos(10.4, 10.5));
- (DOMTreeWalker *)createTreeWalker:(DOMNode *)root :(unsigned int)whatToShow :(id<DOMNodeFilter>)filter :(BOOL)expandEntityReferences API_DEPRECATED("No longer supported.", macos(10.4, 10.5));
- (DOMCSSStyleDeclaration *)getOverrideStyle:(DOMElement *)element :(NSString *)pseudoElement API_DEPRECATED("No longer supported.", macos(10.4, 10.5));
- (DOMXPathExpression *)createExpression:(NSString *)expression :(id<DOMXPathNSResolver>)resolver API_DEPRECATED("No longer supported.", macos(10.5, 10.5));
- (DOMXPathResult *)evaluate:(NSString *)expression :(DOMNode *)contextNode :(id<DOMXPathNSResolver>)resolver :(unsigned short)type :(DOMXPathResult *)inResult API_DEPRECATED("No longer supported.", macos(10.5, 10.5));
- (DOMCSSStyleDeclaration *)getComputedStyle:(DOMElement *)element :(NSString *)pseudoElement API_DEPRECATED("No longer supported.", macos(10.4, 10.5));
@end

#ifdef __cplusplus
}
#endif
