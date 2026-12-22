#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class NSData;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(10.0), macos(11.0), watchos(3.2), tvos(14.0))
@interface INImage : NSObject <NSCopying, NSSecureCoding>
+ (nonnull instancetype)imageNamed:(nonnull NSString *)name;
+ (nonnull instancetype)systemImageNamed:(nonnull NSString *)systemImageName API_AVAILABLE(ios(14.0), watchos(7.0), tvos(14.0)) API_UNAVAILABLE(macos);
+ (nonnull instancetype)imageWithImageData:(nonnull NSData *)imageData;
+ (nullable instancetype)imageWithURL:(nonnull NSURL *)URL;
+ (nullable instancetype)imageWithURL:(nonnull NSURL *)URL width:(double)width height:(double)height API_AVAILABLE(ios(11.0), watchos(4.0));
@end

#ifdef __cplusplus
}
#endif
