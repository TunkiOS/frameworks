#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreML/MLModelDescription.h>
#import <CoreML/MLFeatureProvider.h>
#import <CoreML/MLBatchProvider.h>
#import <CoreML/MLPredictionOptions.h>
#import <CoreML/MLModelConfiguration.h>
#import <CoreML/MLModelAsset.h>
#import <CoreML/MLExport.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MLModel : NSObject
@property (readonly, nonatomic) MLModelDescription * _Nonnull modelDescription;
@property (readonly, nonatomic) MLModelConfiguration * _Nonnull configuration API_AVAILABLE(ios(12.0), macos(10.14), tvos(12.0), watchos(5.0));
+ (nullable instancetype)modelWithContentsOfURL:(nonnull NSURL *)url error:(NSError * _Nullable * _Nullable)error;
+ (nullable instancetype)modelWithContentsOfURL:(nonnull NSURL *)url configuration:(nonnull MLModelConfiguration *)configuration error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
+ (void)loadContentsOfURL:(nonnull NSURL *)url configuration:(nonnull MLModelConfiguration *)configuration completionHandler:(nonnull void (^)(MLModel * _Nullable __strong, NSError * _Nullable))handler API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) __attribute__((swift_private)) __attribute__((swift_async(none)));
- (nullable id<MLFeatureProvider>)predictionFromFeatures:(nonnull id<MLFeatureProvider>)input error:(NSError * _Nullable * _Nullable)error;
- (nullable id<MLFeatureProvider>)predictionFromFeatures:(nonnull id<MLFeatureProvider>)input options:(nonnull MLPredictionOptions *)options error:(NSError * _Nullable * _Nullable)error;
- (void)predictionFromFeatures:(nonnull id<MLFeatureProvider>)input completionHandler:(nonnull void (^)(id<MLFeatureProvider> _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) __attribute__((swift_private)) __attribute__((swift_async(none)));
- (void)predictionFromFeatures:(nonnull id<MLFeatureProvider>)input options:(nonnull MLPredictionOptions *)options completionHandler:(nonnull void (^)(id<MLFeatureProvider> _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) __attribute__((swift_private)) __attribute__((swift_async(none)));
- (nullable id<MLBatchProvider>)predictionsFromBatch:(nonnull id<MLBatchProvider>)inputBatch error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
- (nullable id<MLBatchProvider>)predictionsFromBatch:(nonnull id<MLBatchProvider>)inputBatch options:(nonnull MLPredictionOptions *)options error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
- (nullable id)parameterValueForKey:(nonnull MLParameterKey *)key error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0));
+ (void)loadModelAsset:(nonnull MLModelAsset *)asset configuration:(nonnull MLModelConfiguration *)configuration completionHandler:(nonnull void (^)(MLModel * _Nullable __strong, NSError * _Nullable))handler API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), watchos(9.0)) __attribute__((swift_async_name("load(asset:configuration:)")));
@end

#ifdef __cplusplus
}
#endif
