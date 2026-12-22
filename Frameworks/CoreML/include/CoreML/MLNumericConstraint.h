#pragma once
#include <os/availability.h>
#import <CoreML/CoreML.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.15), ios(13.0), tvos(14.0))
@interface MLNumericConstraint : NSObject <NSSecureCoding>
@property (readonly, nonatomic) NSNumber * _Nonnull minNumber;
@property (readonly, nonatomic) NSNumber * _Nonnull maxNumber;
@property (readonly, nonatomic, nullable) NSSet<NSNumber *> *enumeratedNumbers;
@end

#ifdef __cplusplus
}
#endif
