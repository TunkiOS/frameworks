#pragma once
#include <os/availability.h>
#import <WebKit/DOMObject.h>

@class DOMCSSStyleSheet;
@class DOMDocument;
@class DOMDocumentType;
@class DOMHTMLDocument;
@class NSString;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMImplementation : DOMObject
- (BOOL)hasFeature:(NSString *)feature version:(NSString *)version API_AVAILABLE(macos(10.5));
- (DOMDocumentType *)createDocumentType:(NSString *)qualifiedName publicId:(NSString *)publicId systemId:(NSString *)systemId API_AVAILABLE(macos(10.5));
- (DOMDocument *)createDocument:(NSString *)namespaceURI qualifiedName:(NSString *)qualifiedName doctype:(DOMDocumentType *)doctype API_AVAILABLE(macos(10.5));
- (DOMCSSStyleSheet *)createCSSStyleSheet:(NSString *)title media:(NSString *)media API_AVAILABLE(macos(10.5));
- (DOMHTMLDocument *)createHTMLDocument:(NSString *)title API_AVAILABLE(macos(10.5));
@end

@interface DOMImplementation(DOMImplementationDeprecated)
- (BOOL)hasFeature:(NSString *)feature :(NSString *)version API_DEPRECATED("No longer supported.", macos(10.4, 10.5));
- (DOMDocumentType *)createDocumentType:(NSString *)qualifiedName :(NSString *)publicId :(NSString *)systemId API_DEPRECATED("No longer supported.", macos(10.4, 10.5));
- (DOMDocument *)createDocument:(NSString *)namespaceURI :(NSString *)qualifiedName :(DOMDocumentType *)doctype API_DEPRECATED("No longer supported.", macos(10.4, 10.5));
- (DOMCSSStyleSheet *)createCSSStyleSheet:(NSString *)title :(NSString *)media API_DEPRECATED("No longer supported.", macos(10.4, 10.5));
@end

#ifdef __cplusplus
}
#endif
