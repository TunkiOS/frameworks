#pragma once
#include <os/availability.h>
#ifdef __OBJC__
#include <CoreImage/CoreImageDefines.h>
#include <Foundation/Foundation.h>

@class CIImage;
@class CIContext;
@class CIFeature;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

/// Looks for things in images. Nothing is recognized here, so it finds none.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.7))
@interface CIDetector : NSObject
/// A new detector for one type of thing; nil for an unknown type.
+ (nullable CIDetector *)detectorOfType:(nonnull NSString *)type context:(nullable CIContext *)context options:(nullable NSDictionary<NSString *,id> *)options API_AVAILABLE(macos(10.7));
/// What it finds, which is nothing.
- (nonnull NSArray<CIFeature *> *)featuresInImage:(nonnull CIImage *)image API_AVAILABLE(macos(10.7));
/// What it finds, which is nothing.
- (nonnull NSArray<CIFeature *> *)featuresInImage:(nonnull CIImage *)image options:(nullable NSDictionary<NSString *,id> *)options API_AVAILABLE(macos(10.8));
@end

/// Looks for faces.
__attribute__((visibility("default"))) extern NSString *const CIDetectorTypeFace API_AVAILABLE(macos(10.7));
/// Looks for rectangles.
__attribute__((visibility("default"))) extern NSString *const CIDetectorTypeRectangle API_AVAILABLE(macos(10.10));
/// Looks for QR codes.
__attribute__((visibility("default"))) extern NSString *const CIDetectorTypeQRCode API_AVAILABLE(macos(10.10));
/// Looks for text.
__attribute__((visibility("default"))) extern NSString *const CIDetectorTypeText API_AVAILABLE(macos(10.11));
/// How careful it is.
__attribute__((visibility("default"))) extern NSString *const CIDetectorAccuracy API_AVAILABLE(macos(10.7));
/// Quick rather than careful.
__attribute__((visibility("default"))) extern NSString *const CIDetectorAccuracyLow API_AVAILABLE(macos(10.7));
/// Careful rather than quick.
__attribute__((visibility("default"))) extern NSString *const CIDetectorAccuracyHigh API_AVAILABLE(macos(10.7));
/// Whether it follows faces from one image to the next.
__attribute__((visibility("default"))) extern NSString *const CIDetectorTracking API_AVAILABLE(macos(10.8));
/// The smallest thing to look for, as a part of the image.
__attribute__((visibility("default"))) extern NSString *const CIDetectorMinFeatureSize API_AVAILABLE(macos(10.8));
/// The most things to look for.
__attribute__((visibility("default"))) extern NSString *const CIDetectorMaxFeatureCount API_AVAILABLE(macos(10.12));
/// The number of angles that faces are looked for at.
__attribute__((visibility("default"))) extern NSString *const CIDetectorNumberOfAngles API_AVAILABLE(macos(10.11));
/// Which way up the image is, from 1 to 8.
__attribute__((visibility("default"))) extern NSString *const CIDetectorImageOrientation API_AVAILABLE(macos(10.8));
/// Whether it looks if eyes are closed.
__attribute__((visibility("default"))) extern NSString *const CIDetectorEyeBlink API_AVAILABLE(macos(10.9));
/// Whether it looks for smiles.
__attribute__((visibility("default"))) extern NSString *const CIDetectorSmile API_AVAILABLE(macos(10.9));
/// The focal length of the camera.
__attribute__((visibility("default"))) extern NSString *const CIDetectorFocalLength API_AVAILABLE(macos(10.10));
/// The shape of the rectangles to look for.
__attribute__((visibility("default"))) extern NSString *const CIDetectorAspectRatio API_AVAILABLE(macos(10.10));
/// Whether text comes with its characters.
__attribute__((visibility("default"))) extern NSString *const CIDetectorReturnSubFeatures API_AVAILABLE(macos(10.11));
#endif

#ifdef __cplusplus
}
#endif
