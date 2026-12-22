#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <WebKit/WebKitAvailability.h>

@class WebArchivePrivate;
@class WebResource;

#ifdef __cplusplus
extern "C" {
#endif

extern NSString *WebArchivePboardType API_DEPRECATED("No longer supported.", macos(10.3, 10.14));

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.3, 10.14))
@interface WebArchive : NSObject <NSCoding, NSCopying> {
@private
    WebArchivePrivate *_private;
}
- (instancetype)initWithMainResource:(WebResource *)mainResource subresources:(NSArray *)subresources subframeArchives:(NSArray *)subframeArchives;
- (instancetype)initWithData:(NSData *)data;
@property (readonly, nonatomic, strong) WebResource *mainResource;
@property (readonly, copy, nonatomic) NSArray *subresources;
@property (readonly, copy, nonatomic) NSArray *subframeArchives;
@property (readonly, copy, nonatomic) NSData *data;
@end

#ifdef __cplusplus
}
#endif
