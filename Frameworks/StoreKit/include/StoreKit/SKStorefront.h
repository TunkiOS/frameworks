#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <StoreKit/StoreKitDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

/// One of the stores around the world.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", ios(13.0, 18.0), macos(10.15, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0))
@interface SKStorefront : NSObject
/// The country, as three letters.
@property (readonly, copy, atomic) NSString * _Nonnull countryCode API_DEPRECATED("No longer supported.", ios(13.0, 18.0), macos(10.15, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
/// The number of the store.
@property (readonly, copy, atomic) NSString * _Nonnull identifier API_DEPRECATED("No longer supported.", ios(13.0, 18.0), macos(10.15, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
@end

#ifdef __cplusplus
}
#endif
