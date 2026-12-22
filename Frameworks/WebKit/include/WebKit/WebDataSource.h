#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <WebKit/WebDocument.h>

@class NSMutableURLRequest;
@class NSURLConnection;
@class NSURLRequest;
@class NSURLResponse;
@class WebArchive;
@class WebFrame;
@class WebResource;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.3, 10.14))
@interface WebDataSource : NSObject {
@private
    void *_private;
}
- (instancetype)initWithRequest:(NSURLRequest *)request;
@property (readonly, copy, nonatomic) NSData *data;
@property (readonly, nonatomic, strong) id<WebDocumentRepresentation> representation;
@property (readonly, nonatomic, strong) WebFrame *webFrame;
@property (readonly, nonatomic, strong) NSURLRequest *initialRequest;
@property (readonly, nonatomic, strong) NSMutableURLRequest *request;
@property (readonly, nonatomic, strong) NSURLResponse *response;
@property (readonly, copy, nonatomic) NSString *textEncodingName;
@property (readonly, getter=isLoading, nonatomic) BOOL loading;
@property (readonly, copy, nonatomic) NSString *pageTitle;
@property (readonly, nonatomic, strong) NSURL *unreachableURL;
@property (readonly, nonatomic, strong) WebArchive *webArchive;
@property (readonly, nonatomic, strong) WebResource *mainResource;
@property (readonly, copy, nonatomic) NSArray *subresources;
- (WebResource *)subresourceForURL:(NSURL *)URL;
- (void)addSubresource:(WebResource *)subresource;
@end

#ifdef __cplusplus
}
#endif
