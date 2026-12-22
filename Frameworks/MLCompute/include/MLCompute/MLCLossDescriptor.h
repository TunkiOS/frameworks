#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <MLCompute/MLCDefines.h>
#import <MLCompute/MLCTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(11.0, 14.3), ios(14.0, 17.4), tvos(14.0, 17.4))
@interface MLCLossDescriptor : NSObject <NSCopying>
@property (readonly, nonatomic) MLCLossType lossType;
@property (readonly, nonatomic) MLCReductionType reductionType;
@property (readonly, nonatomic) float weight;
@property (readonly, nonatomic) float labelSmoothing;
@property (readonly, nonatomic) NSUInteger classCount;
@property (readonly, nonatomic) float epsilon;
@property (readonly, nonatomic) float delta;
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)descriptorWithType:(MLCLossType)lossType reductionType:(MLCReductionType)reductionType;
+ (nonnull instancetype)descriptorWithType:(MLCLossType)lossType reductionType:(MLCReductionType)reductionType weight:(float)weight;
+ (nonnull instancetype)descriptorWithType:(MLCLossType)lossType reductionType:(MLCReductionType)reductionType weight:(float)weight labelSmoothing:(float)labelSmoothing classCount:(NSUInteger)classCount;
+ (nonnull instancetype)descriptorWithType:(MLCLossType)lossType reductionType:(MLCReductionType)reductionType weight:(float)weight labelSmoothing:(float)labelSmoothing classCount:(NSUInteger)classCount epsilon:(float)epsilon delta:(float)delta;
@end

#ifdef __cplusplus
}
#endif
