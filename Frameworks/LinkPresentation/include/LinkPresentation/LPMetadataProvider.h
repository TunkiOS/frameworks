#pragma once
#include <os/availability.h>
#import <LinkPresentation/LPFoundation.h>
#import <LinkPresentation/LPLinkMetadata.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.15), ios(13.0), visionos(1.0), watchos(9.0), tvos(18.0))
@interface LPMetadataProvider : NSObject
- (void)startFetchingMetadataForURL:(nonnull NSURL *)URL completionHandler:(nonnull void (^)(LPLinkMetadata * _Nullable __strong, NSError * _Nullable))completionHandler;
- (void)startFetchingMetadataForRequest:(nonnull NSURLRequest *)request completionHandler:(nonnull void (^)(LPLinkMetadata * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), visionos(1.0), tvos(18.0), watchos(9.0));
- (void)cancel;
@property (nonatomic) BOOL shouldFetchSubresources;
@property (nonatomic) NSTimeInterval timeout;
@end

#ifdef __cplusplus
}
#endif
