#pragma once
#include <os/availability.h>
#import <CoreGraphics/CoreGraphics.h>
#import <WebKit/DOMCSS.h>
#import <WebKit/DOMHTML.h>
#import <WebKit/DOMRange.h>

@class NSArray<__covariant ObjectType>;
@class NSImage;
@class NSURL;

@interface DOMNode(DOMNodeExtensions)
- (NSRect)boundingBox API_AVAILABLE(macos(10.5));
- (NSArray *)lineBoxRects API_AVAILABLE(macos(10.5));
@end

@interface DOMElement(DOMElementAppKitExtensions)
- (NSImage *)image API_AVAILABLE(macos(10.5));
@end

@interface DOMHTMLDocument(DOMHTMLDocumentExtensions)
- (DOMDocumentFragment *)createDocumentFragmentWithMarkupString:(NSString *)markupString baseURL:(NSURL *)baseURL API_AVAILABLE(macos(10.5));
- (DOMDocumentFragment *)createDocumentFragmentWithText:(NSString *)text API_AVAILABLE(macos(10.5));
@end
