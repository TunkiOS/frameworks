#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>
#import <CoreVideo/CVPixelBufferPool.h>
#import <ImageIO/CGImageProperties.h>

@class AVPortraitEffectsMatteInternal;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(14.0), tvos(12.0), watchos(5.0), visionos(1.0))
@interface AVPortraitEffectsMatte : NSObject {
@private
    AVPortraitEffectsMatteInternal *_internal;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nullable instancetype)portraitEffectsMatteFromDictionaryRepresentation:(nonnull NSDictionary *)imageSourceAuxDataInfoDictionary error:(NSError * _Nullable * _Nullable)outError;
- (nonnull instancetype)portraitEffectsMatteByApplyingExifOrientation:(CGImagePropertyOrientation)exifOrientation;
- (nullable instancetype)portraitEffectsMatteByReplacingPortraitEffectsMatteWithPixelBuffer:(nonnull CVPixelBufferRef)pixelBuffer error:(NSError * _Nullable * _Nullable)outError;
- (nullable NSDictionary *)dictionaryRepresentationForAuxiliaryDataType:(NSString * _Nullable * _Nullable)outAuxDataType;
@property (readonly) OSType pixelFormatType;
@property (readonly, nonnull) CVPixelBufferRef mattingImage __attribute__((objc_returns_inner_pointer));
@end

#ifdef __cplusplus
}
#endif
