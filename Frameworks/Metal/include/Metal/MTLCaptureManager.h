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

/// The domain of errors: capture error.
API_AVAILABLE(macos(10.15), ios(13.0)) __attribute__((visibility("default"))) extern const NSErrorDomain _Nonnull MTLCaptureErrorDomain;
enum __attribute__((enum_extensibility(open))) MTLCaptureError : NSInteger;
typedef enum MTLCaptureError MTLCaptureError;

/// What can go wrong while recording.
enum API_AVAILABLE(macos(10.15), ios(13.0)) MTLCaptureError : NSInteger {
    /// This device can't do it.
    MTLCaptureErrorNotSupported = 1,
    /// Already capturing.
    MTLCaptureErrorAlreadyCapturing,
    /// The description makes no sense.
    MTLCaptureErrorInvalidDescriptor
};
enum __attribute__((enum_extensibility(open))) MTLCaptureDestination : NSInteger;
typedef enum MTLCaptureDestination MTLCaptureDestination;

/// Where to record to.
enum API_AVAILABLE(macos(10.15), ios(13.0)) MTLCaptureDestination : NSInteger {
    /// Developer tools.
    MTLCaptureDestinationDeveloperTools = 1,
    /// GPU trace document.
    MTLCaptureDestinationGPUTraceDocument
};

/// Describes what to record for looking at later.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.15), ios(13.0))
@interface MTLCaptureDescriptor : NSObject <NSCopying>
/// The capture object.
@property (nonatomic, strong, nullable) id captureObject;
/// The destination.
@property (assign, nonatomic) MTLCaptureDestination destination;
/// The output URL.
@property (copy, nonatomic, nullable) NSURL *outputURL;
@end

/// Records commands for looking at later.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13), ios(11.0))
@interface MTLCaptureManager : NSObject
/// The one there is.
+ (nonnull MTLCaptureManager *)sharedCaptureManager;
/// Makes one with nothing in it.
- (nonnull instancetype)init API_UNAVAILABLE(macos, ios);
/// Makes a capture scope.
- (nonnull id<MTLCaptureScope>)newCaptureScopeWithDevice:(nonnull id<MTLDevice>)device;
/// Makes a capture scope.
- (nonnull id<MTLCaptureScope>)newCaptureScopeWithCommandQueue:(nonnull id<MTLCommandQueue>)commandQueue;
/// Makes a capture scope.
- (nonnull id<MTLCaptureScope>)newCaptureScopeWithMTL4CommandQueue:(nonnull id<MTL4CommandQueue>)commandQueue;
/// Whether it can record to there.
- (BOOL)supportsDestination:(MTLCaptureDestination)destination API_AVAILABLE(macos(10.15), ios(13.0));
/// Starts to record.
- (BOOL)startCaptureWithDescriptor:(nonnull MTLCaptureDescriptor *)descriptor error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.15), ios(13.0));
/// Starts to record.
- (void)startCaptureWithDevice:(nonnull id<MTLDevice>)device API_DEPRECATED("No longer supported.", macos(10.13, 10.15), ios(11.0, 13.0));
/// Starts to record.
- (void)startCaptureWithCommandQueue:(nonnull id<MTLCommandQueue>)commandQueue API_DEPRECATED("No longer supported.", macos(10.13, 10.15), ios(11.0, 13.0));
/// Starts to record.
- (void)startCaptureWithScope:(nonnull id<MTLCaptureScope>)captureScope API_DEPRECATED("No longer supported.", macos(10.13, 10.15), ios(11.0, 13.0));
/// Ends recording.
- (void)stopCapture;
/// The default capture scope.
@property (readwrite, atomic, strong, nullable) id<MTLCaptureScope> defaultCaptureScope;
/// Whether it is recording.
@property (readonly) BOOL isCapturing;
@end

#ifdef __cplusplus
}
#endif
