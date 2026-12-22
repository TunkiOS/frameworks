#pragma once
#include <os/availability.h>
#import <LinkPresentation/LPFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.15), ios(13.0), visionos(1.0), tvos(13.0), watchos(9.0))
@interface LPLinkMetadata : NSObject <NSCopying, NSSecureCoding>
@property (retain, nonatomic, nullable) NSURL *originalURL;
@property (retain, nonatomic, nullable) NSURL *URL;
@property (copy, nonatomic, nullable) NSString *title;
@property (retain, nonatomic, nullable) NSItemProvider *iconProvider;
@property (retain, nonatomic, nullable) NSItemProvider *imageProvider;
@property (retain, nonatomic, nullable) NSItemProvider *videoProvider;
@property (retain, nonatomic, nullable) NSURL *remoteVideoURL;
@end

#ifdef __cplusplus
}
#endif
