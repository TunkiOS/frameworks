#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <MLCompute/MLCDefines.h>
#import <MLCompute/MLCTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(11.0, 14.3), ios(14.0, 17.4), tvos(14.0, 17.4))
@interface MLCLSTMDescriptor : NSObject <NSCopying>
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, nonatomic) NSUInteger inputSize;
@property (readonly, nonatomic) NSUInteger hiddenSize;
@property (readonly, nonatomic) NSUInteger layerCount;
@property (readonly, nonatomic) BOOL usesBiases;
@property (readonly, nonatomic) BOOL batchFirst;
@property (readonly, nonatomic) BOOL isBidirectional;
@property (readonly, nonatomic) BOOL returnsSequences;
@property (readonly, nonatomic) float dropout;
@property (readonly, nonatomic) MLCLSTMResultMode resultMode;
+ (nonnull instancetype)descriptorWithInputSize:(NSUInteger)inputSize hiddenSize:(NSUInteger)hiddenSize layerCount:(NSUInteger)layerCount;
+ (nonnull instancetype)descriptorWithInputSize:(NSUInteger)inputSize hiddenSize:(NSUInteger)hiddenSize layerCount:(NSUInteger)layerCount usesBiases:(BOOL)usesBiases isBidirectional:(BOOL)isBidirectional dropout:(float)dropout;
+ (nonnull instancetype)descriptorWithInputSize:(NSUInteger)inputSize hiddenSize:(NSUInteger)hiddenSize layerCount:(NSUInteger)layerCount usesBiases:(BOOL)usesBiases batchFirst:(BOOL)batchFirst isBidirectional:(BOOL)isBidirectional dropout:(float)dropout;
+ (nonnull instancetype)descriptorWithInputSize:(NSUInteger)inputSize hiddenSize:(NSUInteger)hiddenSize layerCount:(NSUInteger)layerCount usesBiases:(BOOL)usesBiases batchFirst:(BOOL)batchFirst isBidirectional:(BOOL)isBidirectional returnsSequences:(BOOL)returnsSequences dropout:(float)dropout;
+ (nonnull instancetype)descriptorWithInputSize:(NSUInteger)inputSize hiddenSize:(NSUInteger)hiddenSize layerCount:(NSUInteger)layerCount usesBiases:(BOOL)usesBiases batchFirst:(BOOL)batchFirst isBidirectional:(BOOL)isBidirectional returnsSequences:(BOOL)returnsSequences dropout:(float)dropout resultMode:(MLCLSTMResultMode)resultMode;
@end

#ifdef __cplusplus
}
#endif
