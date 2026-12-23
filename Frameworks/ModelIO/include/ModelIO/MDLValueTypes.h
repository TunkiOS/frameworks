#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <ModelIO/MDLTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Matrices.
API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MDLMatrix4x4Array : NSObject <NSCopying>
/// How many elements it has.
@property (readonly, nonatomic) NSUInteger elementCount;
/// How exact they are kept.
@property (readonly, nonatomic) MDLDataPrecision precision;
/// Makes all of them 0.
- (void)clear;
/// Makes one for a number of elements.
- (nonnull instancetype)initWithElementCount:(NSUInteger)arrayElementCount;
/// Sets all elements.
- (void)setFloat4x4Array:(nonnull const matrix_float4x4 *)valuesArray count:(NSUInteger)count __attribute__((swift_private));
/// Sets all elements.
- (void)setDouble4x4Array:(nonnull const matrix_double4x4 *)valuesArray count:(NSUInteger)count __attribute__((swift_private));
/// Copies the values of all times, and returns how many.
- (NSUInteger)getFloat4x4Array:(nonnull matrix_float4x4 *)valuesArray maxCount:(NSUInteger)maxCount __attribute__((swift_private));
/// Copies the values of all times, and returns how many.
- (NSUInteger)getDouble4x4Array:(nonnull matrix_double4x4 *)valuesArray maxCount:(NSUInteger)maxCount __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
