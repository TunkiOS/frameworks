#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <MLCompute/MLCDefines.h>
#import <MLCompute/MLCTypes.h>

@class MLCTensor;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(11.0, 14.3), ios(14.0, 17.4), tvos(14.0, 17.4))
@interface MLCTensorParameter : NSObject
@property (readonly, retain, nonatomic) MLCTensor * _Nonnull tensor;
@property (readwrite, nonatomic) BOOL isUpdatable;
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)parameterWithTensor:(nonnull MLCTensor *)tensor;
+ (nonnull instancetype)parameterWithTensor:(nonnull MLCTensor *)tensor optimizerData:(NSArray<MLCTensorData *> * _Nullable)optimizerData;
@end

#ifdef __cplusplus
}
#endif
