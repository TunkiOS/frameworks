#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <CoreML/CoreML.h>
#import <Vision/VNObservation.h>

@class VNRequest;
typedef void (^VNRequestCompletionHandler)(VNRequest * _Nonnull __strong, NSError * _Nullable);

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0))
@interface VNRequest : NSObject <NSCopying>
- (nonnull instancetype)init;
- (nonnull instancetype)initWithCompletionHandler:(nullable VNRequestCompletionHandler)completionHandler __attribute__((objc_designated_initializer));
@property (assign, readwrite, nonatomic) BOOL preferBackgroundProcessing;
@property (readwrite, nonatomic) BOOL usesCPUOnly API_DEPRECATED("No longer supported.", ios(11.0, 17.0), macos(10.13, 14.0), tvos(11.0, 17.0));
@property (readonly, copy, nonatomic, nullable) NSArray<__kindof VNObservation *> *results;
@property (readonly, copy, nonatomic, nullable) VNRequestCompletionHandler completionHandler;
@property (assign, readwrite, nonatomic) NSUInteger revision API_AVAILABLE(ios(12.0), macos(10.14), tvos(12.0));
@property (readonly, copy, nonatomic, class) NSIndexSet * _Nonnull supportedRevisions API_AVAILABLE(ios(12.0), macos(10.14), tvos(12.0));
@property (readonly, assign, nonatomic, class) NSUInteger defaultRevision API_AVAILABLE(ios(12.0), macos(10.14), tvos(12.0));
@property (readonly, assign, nonatomic, class) NSUInteger currentRevision API_AVAILABLE(ios(12.0), macos(10.14), tvos(12.0));
- (void)cancel API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0));
@end

API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0)) static const NSUInteger VNRequestRevisionUnspecified = 0;

API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0))
@interface VNRequest()
- (nullable NSDictionary<VNComputeStage,NSArray<id<MLComputeDeviceProtocol>> *> *)supportedComputeStageDevicesAndReturnError:(NSError * _Nullable * _Nullable)error __attribute__((swift_private));
- (nullable id<MLComputeDeviceProtocol>)computeDeviceForComputeStage:(nonnull VNComputeStage)computeStage __attribute__((swift_private));
- (void)setComputeDevice:(nullable id<MLComputeDeviceProtocol>)computeDevice forComputeStage:(nonnull VNComputeStage)computeStage __attribute__((swift_private));
@end

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0))
@interface VNImageBasedRequest : VNRequest
@property (assign, readwrite, nonatomic) CGRect regionOfInterest;
@end

typedef void (^VNRequestProgressHandler)(VNRequest * _Nonnull __strong, double, NSError * _Nullable);

API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0))
@protocol VNRequestProgressProviding <NSObject>
@property (readwrite, copy, nonatomic) VNRequestProgressHandler _Nonnull progressHandler;
@property (readonly) BOOL indeterminate;
@end

#ifdef __cplusplus
}
#endif
