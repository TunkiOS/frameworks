#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <MLCompute/MLCDefines.h>
#import <MLCompute/MLCTypes.h>
#import <MLCompute/MLCLayer.h>
#import <MLCompute/MLCLossLayer.h>
#import <MLCompute/MLCYOLOLossDescriptor.h>

@class MLCDevice;
@class MLCTensor;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(11.0, 14.3), ios(14.0, 17.4), tvos(14.0, 17.4))
@interface MLCYOLOLossLayer : MLCLossLayer
@property (readonly, copy, nonatomic) MLCYOLOLossDescriptor * _Nonnull yoloLossDescriptor;
+ (nonnull instancetype)layerWithDescriptor:(nonnull MLCYOLOLossDescriptor *)lossDescriptor;
@end

#ifdef __cplusplus
}
#endif
