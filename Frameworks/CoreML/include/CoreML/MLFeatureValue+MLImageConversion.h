#pragma once
#include <os/availability.h>
#import <CoreML/MLFeatureValue.h>
#import <CoreML/MLImageConstraint.h>
#import <CoreGraphics/CGImage.h>
#import <ImageIO/CGImageProperties.h>
#import <Foundation/NSURL.h>

typedef NSString *MLFeatureValueImageOption __attribute__((swift_name("MLFeatureValue.ImageOption"))) __attribute__((swift_wrapper(struct)));

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const MLFeatureValueImageOption _Nonnull MLFeatureValueImageOptionCropRect API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0));
__attribute__((visibility("default"))) extern const MLFeatureValueImageOption _Nonnull MLFeatureValueImageOptionCropAndScale API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0));

API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0))
@interface MLFeatureValue(MLImageConversion)
+ (nullable instancetype)featureValueWithImageAtURL:(nonnull NSURL *)url pixelsWide:(NSInteger)pixelsWide pixelsHigh:(NSInteger)pixelsHigh pixelFormatType:(OSType)pixelFormatType options:(nullable NSDictionary<MLFeatureValueImageOption,id> *)options error:(NSError * _Nullable * _Nullable)error;
+ (nullable instancetype)featureValueWithImageAtURL:(nonnull NSURL *)url constraint:(nonnull MLImageConstraint *)constraint options:(nullable NSDictionary<MLFeatureValueImageOption,id> *)options error:(NSError * _Nullable * _Nullable)error;
+ (nullable instancetype)featureValueWithCGImage:(nonnull CGImageRef)cgImage pixelsWide:(NSInteger)pixelsWide pixelsHigh:(NSInteger)pixelsHigh pixelFormatType:(OSType)pixelFormatType options:(nullable NSDictionary<MLFeatureValueImageOption,id> *)options error:(NSError * _Nullable * _Nullable)error;
+ (nullable instancetype)featureValueWithCGImage:(nonnull CGImageRef)cgImage constraint:(nonnull MLImageConstraint *)constraint options:(nullable NSDictionary<MLFeatureValueImageOption,id> *)options error:(NSError * _Nullable * _Nullable)error;
+ (nullable instancetype)featureValueWithImageAtURL:(nonnull NSURL *)url orientation:(CGImagePropertyOrientation)orientation pixelsWide:(NSInteger)pixelsWide pixelsHigh:(NSInteger)pixelsHigh pixelFormatType:(OSType)pixelFormatType options:(nullable NSDictionary<MLFeatureValueImageOption,id> *)options error:(NSError * _Nullable * _Nullable)error;
+ (nullable instancetype)featureValueWithImageAtURL:(nonnull NSURL *)url orientation:(CGImagePropertyOrientation)orientation constraint:(nonnull MLImageConstraint *)constraint options:(nullable NSDictionary<MLFeatureValueImageOption,id> *)options error:(NSError * _Nullable * _Nullable)error;
+ (nullable instancetype)featureValueWithCGImage:(nonnull CGImageRef)cgImage orientation:(CGImagePropertyOrientation)orientation pixelsWide:(NSInteger)pixelsWide pixelsHigh:(NSInteger)pixelsHigh pixelFormatType:(OSType)pixelFormatType options:(nullable NSDictionary<MLFeatureValueImageOption,id> *)options error:(NSError * _Nullable * _Nullable)error;
+ (nullable instancetype)featureValueWithCGImage:(nonnull CGImageRef)cgImage orientation:(CGImagePropertyOrientation)orientation constraint:(nonnull MLImageConstraint *)constraint options:(nullable NSDictionary<MLFeatureValueImageOption,id> *)options error:(NSError * _Nullable * _Nullable)error;
@end

#ifdef __cplusplus
}
#endif
