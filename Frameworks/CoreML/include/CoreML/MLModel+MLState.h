#pragma once
#include <os/availability.h>
#import <CoreML/MLModel.h>
#import <CoreML/MLState.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0))
@interface MLModel(MLState)
- (nonnull MLState *)newState __attribute__((swift_private)) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
- (nullable id<MLFeatureProvider>)predictionFromFeatures:(nonnull id<MLFeatureProvider>)inputFeatures usingState:(nonnull MLState *)state error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("prediction(from:using:)"))) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
- (nullable id<MLFeatureProvider>)predictionFromFeatures:(nonnull id<MLFeatureProvider>)inputFeatures usingState:(nonnull MLState *)state options:(nonnull MLPredictionOptions *)options error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("prediction(from:using:options:)"))) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
- (void)predictionFromFeatures:(nonnull id<MLFeatureProvider>)inputFeatures usingState:(nonnull MLState *)state options:(nonnull MLPredictionOptions *)options completionHandler:(nonnull void (^)(id<MLFeatureProvider> _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) __attribute__((swift_private)) __attribute__((swift_async(none)));
@end

#ifdef __cplusplus
}
#endif
