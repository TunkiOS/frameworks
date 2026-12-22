#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <ImageIO/ImageIO.h>
#import <SensitiveContentAnalysis/SCSensitivityAnalysis.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) SCSensitivityAnalysisPolicy : NSInteger;
typedef enum SCSensitivityAnalysisPolicy SCSensitivityAnalysisPolicy;

enum API_AVAILABLE(macos(14.0), ios(17.0), visionos(2.0)) API_UNAVAILABLE(watchos, tvos) SCSensitivityAnalysisPolicy : NSInteger {
    SCSensitivityAnalysisPolicyDisabled = 0,
    SCSensitivityAnalysisPolicySimpleInterventions = 1,
    SCSensitivityAnalysisPolicyDescriptiveInterventions = 2
};

API_AVAILABLE(macos(14.0), ios(17.0), visionos(2.0)) API_UNAVAILABLE(watchos, tvos)
@interface SCSensitivityAnalyzer : NSObject
- (nonnull instancetype)init;
@property (readonly, assign) SCSensitivityAnalysisPolicy analysisPolicy;
- (void)analyzeImageFile:(nonnull NSURL *)fileURL completionHandler:(nonnull void (^)(SCSensitivityAnalysis * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_name("analyzeImage(at:completionHandler:)")));
- (void)analyzeCGImage:(nonnull CGImageRef)image completionHandler:(nonnull void (^)(SCSensitivityAnalysis * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_name("analyzeImage(_:completionHandler:)")));
- (nonnull NSProgress *)analyzeVideoFile:(nonnull NSURL *)fileURL completionHandler:(nonnull void (^)(SCSensitivityAnalysis * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
