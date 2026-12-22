#pragma once
#include <os/availability.h>
#import <WebKit/DOMCore.h>
#import <WebKit/DOMHTML.h>
#import <WebKit/DOMRange.h>

@class WebArchive;
@class WebFrame;

@interface DOMNode(WebDOMNodeOperations)
@property (readonly, nonatomic, strong) WebArchive *webArchive;
@end

@interface DOMDocument(WebDOMDocumentOperations)
@property (readonly, nonatomic, strong) WebFrame *webFrame;
- (NSURL *)URLWithAttributeString:(NSString *)string;
@end

@interface DOMRange(WebDOMRangeOperations)
@property (readonly, nonatomic, strong) WebArchive *webArchive;
@property (readonly, copy, nonatomic) NSString *markupString;
@end

@interface DOMHTMLFrameElement(WebDOMHTMLFrameElementOperations)
@property (readonly, nonatomic, strong) WebFrame *contentFrame;
@end

@interface DOMHTMLIFrameElement(WebDOMHTMLIFrameElementOperations)
@property (readonly, nonatomic, strong) WebFrame *contentFrame;
@end

@interface DOMHTMLObjectElement(WebDOMHTMLObjectElementOperations)
@property (readonly, nonatomic, strong) WebFrame *contentFrame;
@end
