#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) BASizeCalculationMethod : NSInteger;
typedef enum BASizeCalculationMethod BASizeCalculationMethod;

enum API_AVAILABLE(ios(27.2), macos(27.2), tvos(27.2), visionos(27.2)) API_UNAVAILABLE(watchos) __attribute__((swift_name("SizeCalculationMethod"))) BASizeCalculationMethod : NSInteger {
    BASizeCalculationMethodLogical,
    BASizeCalculationMethodAllocated
};

#ifdef __cplusplus
}
#endif
