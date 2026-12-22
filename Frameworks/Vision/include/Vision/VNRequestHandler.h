#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreVideo/CVPixelBuffer.h>
#import <ImageIO/ImageIO.h>
#import <CoreMedia/CoreMedia.h>
#import <Vision/VNDefines.h>
#import <Vision/VNRequest.h>

@class CIImage;
@class AVDepthData;
typedef NSString *VNImageOption __attribute__((swift_wrapper(enum)));

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const VNImageOption _Nonnull VNImageOptionProperties API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
__attribute__((visibility("default"))) extern const VNImageOption _Nonnull VNImageOptionCameraIntrinsics API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
__attribute__((visibility("default"))) extern const VNImageOption _Nonnull VNImageOptionCIContext API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0))
@interface VNImageRequestHandler : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithCVPixelBuffer:(nonnull CVPixelBufferRef)pixelBuffer options:(nonnull NSDictionary<VNImageOption,id> *)options;
- (nonnull instancetype)initWithCVPixelBuffer:(nonnull CVPixelBufferRef)pixelBuffer orientation:(CGImagePropertyOrientation)orientation options:(nonnull NSDictionary<VNImageOption,id> *)options;
- (nonnull instancetype)initWithCVPixelBuffer:(nonnull CVPixelBufferRef)pixelBuffer depthData:(nonnull AVDepthData *)depthData orientation:(CGImagePropertyOrientation)orientation options:(nonnull NSDictionary<VNImageOption,id> *)options API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
- (nonnull instancetype)initWithCGImage:(nonnull CGImageRef)image options:(nonnull NSDictionary<VNImageOption,id> *)options;
- (nonnull instancetype)initWithCGImage:(nonnull CGImageRef)image orientation:(CGImagePropertyOrientation)orientation options:(nonnull NSDictionary<VNImageOption,id> *)options;
- (nonnull instancetype)initWithCIImage:(nonnull CIImage *)image options:(nonnull NSDictionary<VNImageOption,id> *)options;
- (nonnull instancetype)initWithCIImage:(nonnull CIImage *)image orientation:(CGImagePropertyOrientation)orientation options:(nonnull NSDictionary<VNImageOption,id> *)options;
- (nonnull instancetype)initWithURL:(nonnull NSURL *)imageURL options:(nonnull NSDictionary<VNImageOption,id> *)options;
- (nonnull instancetype)initWithURL:(nonnull NSURL *)imageURL orientation:(CGImagePropertyOrientation)orientation options:(nonnull NSDictionary<VNImageOption,id> *)options;
- (nonnull instancetype)initWithData:(nonnull NSData *)imageData options:(nonnull NSDictionary<VNImageOption,id> *)options;
- (nonnull instancetype)initWithData:(nonnull NSData *)imageData orientation:(CGImagePropertyOrientation)orientation options:(nonnull NSDictionary<VNImageOption,id> *)options;
- (nonnull instancetype)initWithCMSampleBuffer:(nonnull CMSampleBufferRef)sampleBuffer options:(nonnull NSDictionary<VNImageOption,id> *)options API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
- (nonnull instancetype)initWithCMSampleBuffer:(nonnull CMSampleBufferRef)sampleBuffer orientation:(CGImagePropertyOrientation)orientation options:(nonnull NSDictionary<VNImageOption,id> *)options API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
- (nonnull instancetype)initWithCMSampleBuffer:(nonnull CMSampleBufferRef)sampleBuffer depthData:(nonnull AVDepthData *)depthData orientation:(CGImagePropertyOrientation)orientation options:(nonnull NSDictionary<VNImageOption,id> *)options API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
- (BOOL)performRequests:(nonnull NSArray<VNRequest *> *)requests error:(NSError * _Nullable * _Nullable)error;
@end

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0))
@interface VNSequenceRequestHandler : NSObject
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
- (BOOL)performRequests:(nonnull NSArray<VNRequest *> *)requests onCVPixelBuffer:(nonnull CVPixelBufferRef)pixelBuffer error:(NSError * _Nullable * _Nullable)error;
- (BOOL)performRequests:(nonnull NSArray<VNRequest *> *)requests onCVPixelBuffer:(nonnull CVPixelBufferRef)pixelBuffer orientation:(CGImagePropertyOrientation)orientation error:(NSError * _Nullable * _Nullable)error;
- (BOOL)performRequests:(nonnull NSArray<VNRequest *> *)requests onCGImage:(nonnull CGImageRef)image error:(NSError * _Nullable * _Nullable)error;
- (BOOL)performRequests:(nonnull NSArray<VNRequest *> *)requests onCGImage:(nonnull CGImageRef)image orientation:(CGImagePropertyOrientation)orientation error:(NSError * _Nullable * _Nullable)error;
- (BOOL)performRequests:(nonnull NSArray<VNRequest *> *)requests onCIImage:(nonnull CIImage *)image error:(NSError * _Nullable * _Nullable)error;
- (BOOL)performRequests:(nonnull NSArray<VNRequest *> *)requests onCIImage:(nonnull CIImage *)image orientation:(CGImagePropertyOrientation)orientation error:(NSError * _Nullable * _Nullable)error;
- (BOOL)performRequests:(nonnull NSArray<VNRequest *> *)requests onImageURL:(nonnull NSURL *)imageURL error:(NSError * _Nullable * _Nullable)error;
- (BOOL)performRequests:(nonnull NSArray<VNRequest *> *)requests onImageURL:(nonnull NSURL *)imageURL orientation:(CGImagePropertyOrientation)orientation error:(NSError * _Nullable * _Nullable)error;
- (BOOL)performRequests:(nonnull NSArray<VNRequest *> *)requests onImageData:(nonnull NSData *)imageData error:(NSError * _Nullable * _Nullable)error;
- (BOOL)performRequests:(nonnull NSArray<VNRequest *> *)requests onImageData:(nonnull NSData *)imageData orientation:(CGImagePropertyOrientation)orientation error:(NSError * _Nullable * _Nullable)error;
- (BOOL)performRequests:(nonnull NSArray<VNRequest *> *)requests onCMSampleBuffer:(nonnull CMSampleBufferRef)sampleBuffer error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
- (BOOL)performRequests:(nonnull NSArray<VNRequest *> *)requests onCMSampleBuffer:(nonnull CMSampleBufferRef)sampleBuffer orientation:(CGImagePropertyOrientation)orientation error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
@end

#ifdef __cplusplus
}
#endif
