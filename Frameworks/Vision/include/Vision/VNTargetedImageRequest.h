#pragma once
#include <os/availability.h>
#import <CoreVideo/CVPixelBuffer.h>
#import <Vision/VNRequest.h>
#import <Vision/VNRequestHandler.h>

@class CIImage;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0))
@interface VNTargetedImageRequest : VNImageBasedRequest
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithCompletionHandler:(nullable VNRequestCompletionHandler)completionHandler __attribute__((unavailable));
- (nonnull instancetype)initWithTargetedCVPixelBuffer:(nonnull CVPixelBufferRef)pixelBuffer options:(nonnull NSDictionary<VNImageOption,id> *)options NS_SWIFT_UNAVAILABLE("Not available in Swift.");
- (nonnull instancetype)initWithTargetedCVPixelBuffer:(nonnull CVPixelBufferRef)pixelBuffer options:(nonnull NSDictionary<VNImageOption,id> *)options completionHandler:(nullable VNRequestCompletionHandler)completionHandler;
- (nonnull instancetype)initWithTargetedCVPixelBuffer:(nonnull CVPixelBufferRef)pixelBuffer orientation:(CGImagePropertyOrientation)orientation options:(nonnull NSDictionary<VNImageOption,id> *)options NS_SWIFT_UNAVAILABLE("Not available in Swift.");
- (nonnull instancetype)initWithTargetedCVPixelBuffer:(nonnull CVPixelBufferRef)pixelBuffer orientation:(CGImagePropertyOrientation)orientation options:(nonnull NSDictionary<VNImageOption,id> *)options completionHandler:(nullable VNRequestCompletionHandler)completionHandler;
- (nonnull instancetype)initWithTargetedCGImage:(nonnull CGImageRef)cgImage options:(nonnull NSDictionary<VNImageOption,id> *)options NS_SWIFT_UNAVAILABLE("Not available in Swift.");
- (nonnull instancetype)initWithTargetedCGImage:(nonnull CGImageRef)cgImage options:(nonnull NSDictionary<VNImageOption,id> *)options completionHandler:(nullable VNRequestCompletionHandler)completionHandler;
- (nonnull instancetype)initWithTargetedCGImage:(nonnull CGImageRef)cgImage orientation:(CGImagePropertyOrientation)orientation options:(nonnull NSDictionary<VNImageOption,id> *)options NS_SWIFT_UNAVAILABLE("Not available in Swift.");
- (nonnull instancetype)initWithTargetedCGImage:(nonnull CGImageRef)cgImage orientation:(CGImagePropertyOrientation)orientation options:(nonnull NSDictionary<VNImageOption,id> *)options completionHandler:(nullable VNRequestCompletionHandler)completionHandler;
- (nonnull instancetype)initWithTargetedCIImage:(nonnull CIImage *)ciImage options:(nonnull NSDictionary<VNImageOption,id> *)options NS_SWIFT_UNAVAILABLE("Not available in Swift.");
- (nonnull instancetype)initWithTargetedCIImage:(nonnull CIImage *)ciImage options:(nonnull NSDictionary<VNImageOption,id> *)options completionHandler:(nullable VNRequestCompletionHandler)completionHandler;
- (nonnull instancetype)initWithTargetedCIImage:(nonnull CIImage *)ciImage orientation:(CGImagePropertyOrientation)orientation options:(nonnull NSDictionary<VNImageOption,id> *)options NS_SWIFT_UNAVAILABLE("Not available in Swift.");
- (nonnull instancetype)initWithTargetedCIImage:(nonnull CIImage *)ciImage orientation:(CGImagePropertyOrientation)orientation options:(nonnull NSDictionary<VNImageOption,id> *)options completionHandler:(nullable VNRequestCompletionHandler)completionHandler;
- (nonnull instancetype)initWithTargetedImageURL:(nonnull NSURL *)imageURL options:(nonnull NSDictionary<VNImageOption,id> *)options NS_SWIFT_UNAVAILABLE("Not available in Swift.");
- (nonnull instancetype)initWithTargetedImageURL:(nonnull NSURL *)imageURL options:(nonnull NSDictionary<VNImageOption,id> *)options completionHandler:(nullable VNRequestCompletionHandler)completionHandler;
- (nonnull instancetype)initWithTargetedImageURL:(nonnull NSURL *)imageURL orientation:(CGImagePropertyOrientation)orientation options:(nonnull NSDictionary<VNImageOption,id> *)options NS_SWIFT_UNAVAILABLE("Not available in Swift.");
- (nonnull instancetype)initWithTargetedImageURL:(nonnull NSURL *)imageURL orientation:(CGImagePropertyOrientation)orientation options:(nonnull NSDictionary<VNImageOption,id> *)options completionHandler:(nullable VNRequestCompletionHandler)completionHandler;
- (nonnull instancetype)initWithTargetedImageData:(nonnull NSData *)imageData options:(nonnull NSDictionary<VNImageOption,id> *)options NS_SWIFT_UNAVAILABLE("Not available in Swift.");
- (nonnull instancetype)initWithTargetedImageData:(nonnull NSData *)imageData options:(nonnull NSDictionary<VNImageOption,id> *)options completionHandler:(nullable VNRequestCompletionHandler)completionHandler;
- (nonnull instancetype)initWithTargetedImageData:(nonnull NSData *)imageData orientation:(CGImagePropertyOrientation)orientation options:(nonnull NSDictionary<VNImageOption,id> *)options NS_SWIFT_UNAVAILABLE("Not available in Swift.");
- (nonnull instancetype)initWithTargetedImageData:(nonnull NSData *)imageData orientation:(CGImagePropertyOrientation)orientation options:(nonnull NSDictionary<VNImageOption,id> *)options completionHandler:(nullable VNRequestCompletionHandler)completionHandler;
- (nonnull instancetype)initWithTargetedCMSampleBuffer:(nonnull CMSampleBufferRef)sampleBuffer options:(nonnull NSDictionary<VNImageOption,id> *)options API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) NS_SWIFT_UNAVAILABLE("Not available in Swift.");
- (nonnull instancetype)initWithTargetedCMSampleBuffer:(nonnull CMSampleBufferRef)sampleBuffer options:(nonnull NSDictionary<VNImageOption,id> *)options completionHandler:(nullable VNRequestCompletionHandler)completionHandler API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
- (nonnull instancetype)initWithTargetedCMSampleBuffer:(nonnull CMSampleBufferRef)sampleBuffer orientation:(CGImagePropertyOrientation)orientation options:(nonnull NSDictionary<VNImageOption,id> *)options API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) NS_SWIFT_UNAVAILABLE("Not available in Swift.");
- (nonnull instancetype)initWithTargetedCMSampleBuffer:(nonnull CMSampleBufferRef)sampleBuffer orientation:(CGImagePropertyOrientation)orientation options:(nonnull NSDictionary<VNImageOption,id> *)options completionHandler:(nullable VNRequestCompletionHandler)completionHandler API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
@end

#ifdef __cplusplus
}
#endif
