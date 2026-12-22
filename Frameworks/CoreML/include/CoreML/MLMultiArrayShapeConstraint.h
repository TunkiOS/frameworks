#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreML/MLMultiArrayShapeConstraintType.h>
#import <CoreML/MLExport.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) __attribute__((visibility("default")))
@interface MLMultiArrayShapeConstraint : NSObject <NSSecureCoding>
@property (readonly, nonatomic) MLMultiArrayShapeConstraintType type;
@property (readonly, nonatomic) NSArray<NSValue *> * _Nonnull sizeRangeForDimension;
@property (readonly, nonatomic) NSArray<NSArray<NSNumber *> *> * _Nonnull enumeratedShapes;
@end

#ifdef __cplusplus
}
#endif
