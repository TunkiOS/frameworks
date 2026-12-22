#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLArgument.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Values for a function's constants.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12), ios(10.0))
@interface MTLFunctionConstantValues : NSObject <NSCopying>
/// Sets constants.
- (void)setConstantValue:(nonnull const void *)value type:(MTLDataType)type atIndex:(NSUInteger)index;
/// Sets several constant values of the function.
- (void)setConstantValues:(nonnull const void *)values type:(MTLDataType)type withRange:(NSRange)range;
/// Sets constants.
- (void)setConstantValue:(nonnull const void *)value type:(MTLDataType)type withName:(nonnull NSString *)name;
/// Makes everything as it was at first.
- (void)reset;
@end

#ifdef __cplusplus
}
#endif
