#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreML/MLMultiArray.h>
#import <CoreML/MLMultiArrayShapeConstraint.h>
#import <CoreML/MLExport.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MLMultiArrayConstraint : NSObject <NSSecureCoding>
@property (readonly, nonatomic) NSArray<NSNumber *> * _Nonnull shape;
@property (readonly, nonatomic) MLMultiArrayDataType dataType;
@property (readonly, nonatomic) MLMultiArrayShapeConstraint * _Nonnull shapeConstraint API_AVAILABLE(ios(12.0), macos(10.14), tvos(12.0), watchos(5.0));
@end

#ifdef __cplusplus
}
#endif
