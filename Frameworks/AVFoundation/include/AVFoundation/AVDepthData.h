#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <AVFoundation/AVCameraCalibrationData.h>
#import <Foundation/Foundation.h>
#import <CoreVideo/CVPixelBufferPool.h>
#import <ImageIO/CGImageProperties.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) AVDepthDataQuality : NSInteger;
typedef enum AVDepthDataQuality AVDepthDataQuality;

enum API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(14.0), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos) AVDepthDataQuality : NSInteger {
    AVDepthDataQualityLow = 0,
    AVDepthDataQualityHigh = 1
};
enum __attribute__((enum_extensibility(open))) AVDepthDataAccuracy : NSInteger;
typedef enum AVDepthDataAccuracy AVDepthDataAccuracy;

enum API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(14.0), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos) AVDepthDataAccuracy : NSInteger {
    AVDepthDataAccuracyRelative = 0,
    AVDepthDataAccuracyAbsolute = 1
};
@class AVDepthDataInternal;

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(14.0), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVDepthData : NSObject {
@private
    AVDepthDataInternal *_internal;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nullable instancetype)depthDataFromDictionaryRepresentation:(nonnull NSDictionary *)imageSourceAuxDataInfoDictionary error:(NSError * _Nullable * _Nullable)outError;
- (nonnull instancetype)depthDataByConvertingToDepthDataType:(OSType)depthDataType;
- (nonnull instancetype)depthDataByApplyingExifOrientation:(CGImagePropertyOrientation)exifOrientation;
- (nullable instancetype)depthDataByReplacingDepthDataMapWithPixelBuffer:(nonnull CVPixelBufferRef)pixelBuffer error:(NSError * _Nullable * _Nullable)outError;
@property (readonly, nonnull) NSArray<NSNumber *> *availableDepthDataTypes __attribute__((swift_private));
- (nullable NSDictionary *)dictionaryRepresentationForAuxiliaryDataType:(NSString * _Nullable * _Nullable)outAuxDataType;
@property (readonly) OSType depthDataType;
@property (readonly, nonnull) CVPixelBufferRef depthDataMap __attribute__((objc_returns_inner_pointer));
@property (readonly) AVDepthDataQuality depthDataQuality;
@property (readonly, getter=isDepthDataFiltered) BOOL depthDataFiltered;
@property (readonly) AVDepthDataAccuracy depthDataAccuracy;
@property (readonly, nullable) AVCameraCalibrationData *cameraCalibrationData;
@end

#ifdef __cplusplus
}
#endif
