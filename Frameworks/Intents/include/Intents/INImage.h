#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class NSData;

#ifdef __cplusplus
extern "C" {
#endif

/// An image in a request or an answer.
API_AVAILABLE(ios(10.0), macos(11.0), watchos(3.2), tvos(14.0))
@interface INImage : NSObject <NSCopying, NSSecureCoding>
/// The app's image with a name.
+ (nonnull instancetype)imageNamed:(nonnull NSString *)name;
/// The system's symbol with a name.
+ (nonnull instancetype)systemImageNamed:(nonnull NSString *)systemImageName API_AVAILABLE(ios(14.0), watchos(7.0), tvos(14.0)) API_UNAVAILABLE(macos);
/// Makes one of the data of an image file.
+ (nonnull instancetype)imageWithImageData:(nonnull NSData *)imageData;
/// Makes one that is read when it is needed.
+ (nullable instancetype)imageWithURL:(nonnull NSURL *)URL;
/// Makes one of a size that is read when it is needed.
+ (nullable instancetype)imageWithURL:(nonnull NSURL *)URL width:(double)width height:(double)height API_AVAILABLE(ios(11.0), watchos(4.0));
@end

#ifdef __cplusplus
}
#endif
