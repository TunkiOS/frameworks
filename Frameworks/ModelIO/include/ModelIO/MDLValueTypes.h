#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <ModelIO/MDLTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MDLMatrix4x4Array : NSObject <NSCopying>
@property (readonly, nonatomic) NSUInteger elementCount;
@property (readonly, nonatomic) MDLDataPrecision precision;
- (void)clear;
- (nonnull instancetype)initWithElementCount:(NSUInteger)arrayElementCount;
- (void)setFloat4x4Array:(nonnull const matrix_float4x4 *)valuesArray count:(NSUInteger)count __attribute__((swift_private));
- (void)setDouble4x4Array:(nonnull const matrix_double4x4 *)valuesArray count:(NSUInteger)count __attribute__((swift_private));
- (NSUInteger)getFloat4x4Array:(nonnull matrix_float4x4 *)valuesArray maxCount:(NSUInteger)maxCount __attribute__((swift_private));
- (NSUInteger)getDouble4x4Array:(nonnull matrix_double4x4 *)valuesArray maxCount:(NSUInteger)maxCount __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
