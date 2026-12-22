#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <MLCompute/MLCDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(11.0, 14.3), ios(14.0, 17.4), tvos(14.0, 17.4))
@interface MLCTensorData : NSObject
@property (readonly, nonatomic) void * _Nonnull bytes;
@property (readonly, nonatomic) NSUInteger length;
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)dataWithBytesNoCopy:(nonnull void *)bytes length:(NSUInteger)length;
+ (nonnull instancetype)dataWithImmutableBytesNoCopy:(nonnull const void *)bytes length:(NSUInteger)length;
+ (nonnull instancetype)dataWithBytesNoCopy:(nonnull void *)bytes length:(NSUInteger)length deallocator:(nonnull void (^)(void * _Nonnull, NSUInteger))deallocator API_AVAILABLE(macos(11.3), ios(14.5), tvos(14.5));
@end

#ifdef __cplusplus
}
#endif
