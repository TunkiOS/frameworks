#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MLImageSizeConstraintType : NSInteger;
typedef enum MLImageSizeConstraintType MLImageSizeConstraintType;

enum API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) MLImageSizeConstraintType : NSInteger {
    MLImageSizeConstraintTypeUnspecified = 0,
    MLImageSizeConstraintTypeEnumerated = 2,
    MLImageSizeConstraintTypeRange = 3
};

#ifdef __cplusplus
}
#endif
