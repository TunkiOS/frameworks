#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <MLCompute/MLCDefines.h>
#import <MLCompute/MLCTypes.h>
#import <MLCompute/MLCLayer.h>

@class MLCDevice;
@class MLCTensor;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(11.0, 14.3), ios(14.0, 17.4), tvos(14.0, 17.4))
@interface MLCSoftmaxLayer : MLCLayer
@property (readonly, nonatomic) MLCSoftmaxOperation operation;
@property (readonly, nonatomic) NSUInteger dimension;
+ (nonnull instancetype)layerWithOperation:(MLCSoftmaxOperation)operation;
+ (nonnull instancetype)layerWithOperation:(MLCSoftmaxOperation)operation dimension:(NSUInteger)dimension;
@end

#ifdef __cplusplus
}
#endif
