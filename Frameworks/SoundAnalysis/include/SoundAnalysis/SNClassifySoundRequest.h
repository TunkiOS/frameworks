#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreML/CoreML.h>
#import <CoreMedia/CoreMedia.h>
#import <SoundAnalysis/SNDefines.h>
#import <SoundAnalysis/SNTypes.h>
#import <SoundAnalysis/SNRequest.h>

@class SNTimeDurationConstraint;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0), visionos(1.0))
@interface SNClassifySoundRequest : NSObject <SNRequest>
@property (assign, readwrite) double overlapFactor;
@property (assign, readwrite) CMTime windowDuration API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0), visionos(1.0));
@property (readonly, strong) SNTimeDurationConstraint *windowDurationConstraint __attribute__((swift_private)) API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0), visionos(1.0));
@property (readonly, copy) NSArray<NSString *> * _Nonnull knownClassifications API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0), visionos(1.0));
- (nullable instancetype)initWithMLModel:(nonnull MLModel *)mlModel error:(NSError * _Nullable * _Nullable)error;
- (nullable instancetype)initWithClassifierIdentifier:(nonnull SNClassifierIdentifier)classifierIdentifier error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
