#pragma once
#include <os/availability.h>
#import <CoreML/CoreML.h>

@class MLNumericConstraint;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.15), ios(13.0), tvos(14.0))
@interface MLParameterDescription : NSObject <NSSecureCoding>
@property (readonly, nonatomic) MLParameterKey * _Nonnull key;
@property (readonly, nonatomic) id _Nonnull defaultValue;
@property (readonly, nonatomic, nullable) MLNumericConstraint *numericConstraint;
@end

#ifdef __cplusplus
}
#endif
