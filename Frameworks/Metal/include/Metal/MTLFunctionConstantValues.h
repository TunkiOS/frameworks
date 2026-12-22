#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLArgument.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12), ios(10.0))
@interface MTLFunctionConstantValues : NSObject <NSCopying>
- (void)setConstantValue:(nonnull const void *)value type:(MTLDataType)type atIndex:(NSUInteger)index;
- (void)setConstantValues:(nonnull const void *)values type:(MTLDataType)type withRange:(NSRange)range;
- (void)setConstantValue:(nonnull const void *)value type:(MTLDataType)type withName:(nonnull NSString *)name;
- (void)reset;
@end

#ifdef __cplusplus
}
#endif
