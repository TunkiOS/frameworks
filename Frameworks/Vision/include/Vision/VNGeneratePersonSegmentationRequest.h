#pragma once
#include <os/availability.h>
#import <Vision/VNObservation.h>
#import <Vision/VNStatefulRequest.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) VNGeneratePersonSegmentationRequestQualityLevel : NSUInteger;
typedef enum VNGeneratePersonSegmentationRequestQualityLevel VNGeneratePersonSegmentationRequestQualityLevel;

enum __attribute__((swift_name("VNGeneratePersonSegmentationRequest.QualityLevel"))) VNGeneratePersonSegmentationRequestQualityLevel : NSUInteger {
    VNGeneratePersonSegmentationRequestQualityLevelAccurate = 0,
    VNGeneratePersonSegmentationRequestQualityLevelBalanced,
    VNGeneratePersonSegmentationRequestQualityLevelFast
};

API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0))
@interface VNGeneratePersonSegmentationRequest : VNStatefulRequest
+ (nonnull instancetype)new NS_SWIFT_UNAVAILABLE("Not available in Swift.");
- (nonnull instancetype)init;
- (nonnull instancetype)initWithCompletionHandler:(nullable VNRequestCompletionHandler)completionHandler;
- (nonnull instancetype)initWithFrameAnalysisSpacing:(CMTime)frameAnalysisSpacing completionHandler:(nullable VNRequestCompletionHandler)completionHandler __attribute__((unavailable));
@property (assign, readwrite, nonatomic) VNGeneratePersonSegmentationRequestQualityLevel qualityLevel;
- (nullable NSArray<NSNumber *> *)supportedOutputPixelFormatsAndReturnError:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), visionos(2.0));
@property (readwrite, nonatomic) OSType outputPixelFormat;
@property (readonly, copy, nullable) NSArray<VNPixelBufferObservation *> *results;
@end

API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0)) static const NSUInteger VNGeneratePersonSegmentationRequestRevision1 = 1;

#ifdef __cplusplus
}
#endif
