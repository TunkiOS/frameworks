#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>
#import <CoreVideo/CVPixelBufferPool.h>
#import <ImageIO/CGImageProperties.h>

/// What a mask of a photo covers.
typedef NSString *AVSemanticSegmentationMatteType __attribute__((swift_wrapper(enum)));

#ifdef __cplusplus
extern "C" {
#endif

/// Covers this: skin.
extern const AVSemanticSegmentationMatteType _Nonnull AVSemanticSegmentationMatteTypeSkin API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(14.0), tvos(13.0), watchos(6.0), visionos(1.0));
/// Covers this: hair.
extern const AVSemanticSegmentationMatteType _Nonnull AVSemanticSegmentationMatteTypeHair API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(14.0), tvos(13.0), watchos(6.0), visionos(1.0));
/// Covers this: teeth.
extern const AVSemanticSegmentationMatteType _Nonnull AVSemanticSegmentationMatteTypeTeeth API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(14.0), tvos(13.0), watchos(6.0), visionos(1.0));
/// Covers this: glasses.
extern const AVSemanticSegmentationMatteType _Nonnull AVSemanticSegmentationMatteTypeGlasses API_AVAILABLE(macos(11.0), ios(14.1), macCatalyst(14.1), tvos(14.5), watchos(8.0), visionos(1.0));

API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(14.0), tvos(13.0), watchos(6.0), visionos(1.0))
@interface AVSemanticSegmentationMatte : NSObject
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nullable instancetype)semanticSegmentationMatteFromImageSourceAuxiliaryDataType:(nonnull CFStringRef)imageSourceAuxiliaryDataType dictionaryRepresentation:(nonnull NSDictionary *)imageSourceAuxiliaryDataInfoDictionary error:(NSError * _Nullable * _Nullable)outError;
@property (readonly) AVSemanticSegmentationMatteType _Nonnull matteType;
- (nonnull instancetype)semanticSegmentationMatteByApplyingExifOrientation:(CGImagePropertyOrientation)exifOrientation;
- (nullable instancetype)semanticSegmentationMatteByReplacingSemanticSegmentationMatteWithPixelBuffer:(nonnull CVPixelBufferRef)pixelBuffer error:(NSError * _Nullable * _Nullable)outError;
- (nullable NSDictionary *)dictionaryRepresentationForAuxiliaryDataType:(NSString * _Nullable * _Nullable)outAuxDataType;
@property (readonly) OSType pixelFormatType;
@property (readonly, nonnull) CVPixelBufferRef mattingImage __attribute__((objc_returns_inner_pointer));
@end

#ifdef __cplusplus
}
#endif
