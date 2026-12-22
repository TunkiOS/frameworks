#pragma once
#include <os/availability.h>
#import <ImageCaptureCore/ICScannerFunctionalUnits.h>
#import <ImageCaptureCore/ImageCapturePlatform.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Some rows of an image that is being scanned.
API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios)
@interface ICScannerBandData : NSObject
/// How many pixels the whole image is wide.
@property (readonly) NSUInteger fullImageWidth API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// How many pixels the whole image is high.
@property (readonly) NSUInteger fullImageHeight API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// How many bits a pixel takes.
@property (readonly) NSUInteger bitsPerPixel API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// How many bits each part of a color takes.
@property (readonly) NSUInteger bitsPerComponent API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// How many parts a color has.
@property (readonly) NSUInteger numComponents API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// Whether the first byte of a number is the highest.
@property (readonly, getter=isBigEndian) BOOL bigEndian API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// What the colors are made of.
@property (readonly) ICScannerPixelDataType pixelDataType API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// The file with the color profile.
@property (readonly, strong, nullable) NSString *colorSyncProfilePath API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// How many bytes a row takes.
@property (readonly) NSUInteger bytesPerRow API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// The first row.
@property (readonly) NSUInteger dataStartRow API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// How many rows there are.
@property (readonly) NSUInteger dataNumRows API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// How many bytes there are.
@property (readonly) NSUInteger dataSize API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// The bytes.
@property (readonly, strong, nullable) NSData *dataBuffer API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
@end

#ifdef __cplusplus
}
#endif
