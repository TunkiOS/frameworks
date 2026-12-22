#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <MLCompute/MLCLayer.h>

@class MLCEmbeddingDescriptor;
@class MLCTensorParameter;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(11.0, 14.3), ios(14.0, 17.4), tvos(14.0, 17.4))
@interface MLCEmbeddingLayer : MLCLayer
@property (readonly, copy, nonatomic) MLCEmbeddingDescriptor * _Nonnull descriptor;
@property (readonly, retain, nonatomic) MLCTensor * _Nonnull weights;
@property (readonly, retain, nonatomic) MLCTensorParameter * _Nonnull weightsParameter;
+ (nonnull instancetype)layerWithDescriptor:(nonnull MLCEmbeddingDescriptor *)descriptor weights:(nonnull MLCTensor *)weights;
@end

#ifdef __cplusplus
}
#endif
