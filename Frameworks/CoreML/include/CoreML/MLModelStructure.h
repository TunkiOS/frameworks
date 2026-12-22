#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreML/MLExport.h>

@class MLModelAsset;
@class MLModelStructureNeuralNetwork;
@class MLModelStructureProgram;
@class MLModelStructurePipeline;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) __attribute__((swift_private)) API_AVAILABLE(macos(14.4), ios(17.4), watchos(10.4), tvos(17.4))
@interface MLModelStructure : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
+ (void)loadContentsOfURL:(nonnull NSURL *)url completionHandler:(nonnull void (^)(MLModelStructure * _Nullable __strong, NSError * _Nullable))handler __attribute__((swift_async_name("load(contentsOf:)")));
+ (void)loadModelAsset:(nonnull MLModelAsset *)asset completionHandler:(nonnull void (^)(MLModelStructure * _Nullable __strong, NSError * _Nullable))handler __attribute__((swift_async_name("load(asset:)")));
@property (readonly, nonatomic, strong, nullable) MLModelStructureNeuralNetwork *neuralNetwork;
@property (readonly, nonatomic, strong, nullable) MLModelStructureProgram *program;
@property (readonly, nonatomic, strong, nullable) MLModelStructurePipeline *pipeline;
@end

#ifdef __cplusplus
}
#endif
