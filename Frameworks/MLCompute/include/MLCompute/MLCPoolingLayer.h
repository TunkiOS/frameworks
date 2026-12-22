#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <MLCompute/MLCDefines.h>
#import <MLCompute/MLCTypes.h>
#import <MLCompute/MLCLayer.h>

@class MLCDevice;
@class MLCPoolingDescriptor;
@class MLCTensor;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(11.0, 14.3), ios(14.0, 17.4), tvos(14.0, 17.4))
@interface MLCPoolingLayer : MLCLayer
@property (readonly, copy, nonatomic) MLCPoolingDescriptor * _Nonnull descriptor;
+ (nonnull instancetype)layerWithDescriptor:(nonnull MLCPoolingDescriptor *)descriptor;
@end

#ifdef __cplusplus
}
#endif
