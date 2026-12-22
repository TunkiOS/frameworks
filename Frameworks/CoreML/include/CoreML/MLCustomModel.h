#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreML/MLModelDescription.h>
#import <CoreML/MLFeatureProvider.h>
#import <CoreML/MLBatchProvider.h>
#import <CoreML/MLPredictionOptions.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(12.0), macos(10.14), tvos(12.0), watchos(5.0))
@protocol MLCustomModel
- (nullable instancetype)initWithModelDescription:(nonnull MLModelDescription *)modelDescription parameterDictionary:(nonnull NSDictionary<NSString *,id> *)parameters error:(NSError * _Nullable * _Nullable)error;
- (nullable id<MLFeatureProvider>)predictionFromFeatures:(nonnull id<MLFeatureProvider>)input options:(nonnull MLPredictionOptions *)options error:(NSError * _Nullable * _Nullable)error;
@optional
- (nullable id<MLBatchProvider>)predictionsFromBatch:(nonnull id<MLBatchProvider>)inputBatch options:(nonnull MLPredictionOptions *)options error:(NSError * _Nullable * _Nullable)error;
@end

#ifdef __cplusplus
}
#endif
