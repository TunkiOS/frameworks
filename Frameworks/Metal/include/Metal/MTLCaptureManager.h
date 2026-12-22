#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTL4CommandQueue.h>

@protocol MTLCaptureScope;
@protocol MTLCommandQueue;
@protocol MTLDevice;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.15), ios(13.0)) __attribute__((visibility("default"))) extern const NSErrorDomain _Nonnull MTLCaptureErrorDomain;
enum __attribute__((enum_extensibility(open))) MTLCaptureError : NSInteger;
typedef enum MTLCaptureError MTLCaptureError;

enum API_AVAILABLE(macos(10.15), ios(13.0)) MTLCaptureError : NSInteger {
    MTLCaptureErrorNotSupported = 1,
    MTLCaptureErrorAlreadyCapturing,
    MTLCaptureErrorInvalidDescriptor
};
enum __attribute__((enum_extensibility(open))) MTLCaptureDestination : NSInteger;
typedef enum MTLCaptureDestination MTLCaptureDestination;

enum API_AVAILABLE(macos(10.15), ios(13.0)) MTLCaptureDestination : NSInteger {
    MTLCaptureDestinationDeveloperTools = 1,
    MTLCaptureDestinationGPUTraceDocument
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.15), ios(13.0))
@interface MTLCaptureDescriptor : NSObject <NSCopying>
@property (nonatomic, strong, nullable) id captureObject;
@property (assign, nonatomic) MTLCaptureDestination destination;
@property (copy, nonatomic, nullable) NSURL *outputURL;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13), ios(11.0))
@interface MTLCaptureManager : NSObject
+ (nonnull MTLCaptureManager *)sharedCaptureManager;
- (nonnull instancetype)init API_UNAVAILABLE(macos, ios);
- (nonnull id<MTLCaptureScope>)newCaptureScopeWithDevice:(nonnull id<MTLDevice>)device;
- (nonnull id<MTLCaptureScope>)newCaptureScopeWithCommandQueue:(nonnull id<MTLCommandQueue>)commandQueue;
- (nonnull id<MTLCaptureScope>)newCaptureScopeWithMTL4CommandQueue:(nonnull id<MTL4CommandQueue>)commandQueue;
- (BOOL)supportsDestination:(MTLCaptureDestination)destination API_AVAILABLE(macos(10.15), ios(13.0));
- (BOOL)startCaptureWithDescriptor:(nonnull MTLCaptureDescriptor *)descriptor error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.15), ios(13.0));
- (void)startCaptureWithDevice:(nonnull id<MTLDevice>)device API_DEPRECATED("No longer supported.", macos(10.13, 10.15), ios(11.0, 13.0));
- (void)startCaptureWithCommandQueue:(nonnull id<MTLCommandQueue>)commandQueue API_DEPRECATED("No longer supported.", macos(10.13, 10.15), ios(11.0, 13.0));
- (void)startCaptureWithScope:(nonnull id<MTLCaptureScope>)captureScope API_DEPRECATED("No longer supported.", macos(10.13, 10.15), ios(11.0, 13.0));
- (void)stopCapture;
@property (readwrite, atomic, strong, nullable) id<MTLCaptureScope> defaultCaptureScope;
@property (readonly) BOOL isCapturing;
@end

#ifdef __cplusplus
}
#endif
