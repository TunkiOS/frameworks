#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MLMultiArrayShapeConstraintType : NSInteger;
typedef enum MLMultiArrayShapeConstraintType MLMultiArrayShapeConstraintType API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));

enum MLMultiArrayShapeConstraintType : NSInteger {
    MLMultiArrayShapeConstraintTypeUnspecified = 1,
    MLMultiArrayShapeConstraintTypeEnumerated = 2,
    MLMultiArrayShapeConstraintTypeRange = 3
};

#ifdef __cplusplus
}
#endif
