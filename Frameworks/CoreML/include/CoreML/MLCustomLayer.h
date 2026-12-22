#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreML/MLMultiArray.h>

@protocol MTLTexture;
@protocol MTLCommandBuffer;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(11.2), macos(10.13.2), tvos(11.2), watchos(4.2))
@protocol MLCustomLayer
- (nullable instancetype)initWithParameterDictionary:(nonnull NSDictionary<NSString *,id> *)parameters error:(NSError * _Nullable * _Nullable)error;
- (BOOL)setWeightData:(nonnull NSArray<NSData *> *)weights error:(NSError * _Nullable * _Nullable)error;
- (nullable NSArray<NSArray<NSNumber *> *> *)outputShapesForInputShapes:(nonnull NSArray<NSArray<NSNumber *> *> *)inputShapes error:(NSError * _Nullable * _Nullable)error;
- (BOOL)evaluateOnCPUWithInputs:(nonnull NSArray<MLMultiArray *> *)inputs outputs:(nonnull NSArray<MLMultiArray *> *)outputs error:(NSError * _Nullable * _Nullable)error;
@optional
- (BOOL)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer inputs:(nonnull NSArray<id<MTLTexture>> *)inputs outputs:(nonnull NSArray<id<MTLTexture>> *)outputs error:(NSError * _Nullable * _Nullable)error;
@end

#ifdef __cplusplus
}
#endif
