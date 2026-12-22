#pragma once
#include <os/availability.h>
#import <ShazamKit/SHMediaItem.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((visibility("default"))) extern const SHMediaItemProperty _Nonnull SHMediaItemMatchOffset;
API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((visibility("default"))) extern const SHMediaItemProperty _Nonnull SHMediaItemFrequencySkew;
API_AVAILABLE(macos(15.4), ios(18.4), tvos(18.4), watchos(11.4), visionos(2.4)) __attribute__((visibility("default"))) extern const SHMediaItemProperty _Nonnull SHMediaItemConfidence;

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0))
@interface SHMatchedMediaItem : SHMediaItem <NSSecureCoding>
@property (readonly, assign, atomic) float frequencySkew;
@property (readonly, assign, atomic) NSTimeInterval matchOffset;
@property (readonly, assign, atomic) NSTimeInterval predictedCurrentMatchOffset;
@property (readonly, assign, atomic) float confidence API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4), visionos(2.4));
@end

#ifdef __cplusplus
}
#endif
