#pragma once
#include <os/availability.h>
#import <ImageCaptureCore/ICScannerFunctionalUnits.h>
#import <ImageCaptureCore/ImageCapturePlatform.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios)
@interface ICScannerBandData : NSObject
@property (readonly) NSUInteger fullImageWidth API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
@property (readonly) NSUInteger fullImageHeight API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
@property (readonly) NSUInteger bitsPerPixel API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
@property (readonly) NSUInteger bitsPerComponent API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
@property (readonly) NSUInteger numComponents API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
@property (readonly, getter=isBigEndian) BOOL bigEndian API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
@property (readonly) ICScannerPixelDataType pixelDataType API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
@property (readonly, strong, nullable) NSString *colorSyncProfilePath API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
@property (readonly) NSUInteger bytesPerRow API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
@property (readonly) NSUInteger dataStartRow API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
@property (readonly) NSUInteger dataNumRows API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
@property (readonly) NSUInteger dataSize API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
@property (readonly, strong, nullable) NSData *dataBuffer API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
@end

#ifdef __cplusplus
}
#endif
