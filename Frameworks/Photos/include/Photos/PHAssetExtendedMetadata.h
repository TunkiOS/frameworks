#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Photos/PHAsset.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(27), ios(27), tvos(27), visionos(27)) __attribute__((visibility("default")))
@interface PHAssetExtendedMetadata : NSObject
@property (readonly, copy, nullable) NSString *caption;
@property (readonly, copy, nullable) NSString *originalFilename;
@property (readonly, copy) NSArray<NSString *> * _Nonnull keywords;
@property (readonly, copy, nullable) NSTimeZone *timeZone API_AVAILABLE(ios(27.3), macos(27.3), tvos(27.3), visionos(27.3));
@end

#ifdef __cplusplus
}
#endif
