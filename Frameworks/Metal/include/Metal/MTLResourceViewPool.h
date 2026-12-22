#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLAllocation.h>
#import <Metal/MTLDevice.h>
#import <Metal/MTLTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTLResourceViewPoolDescriptor : NSObject <NSCopying>
@property (readwrite, nonatomic) NSUInteger resourceViewCount;
@property (copy, nonatomic, nullable) NSString *label;
@end

API_AVAILABLE(ios(26.0), macos(26.0))
@protocol MTLResourceViewPool <NSObject>
@property (readonly, nonatomic) MTLResourceID baseResourceID;
@property (readonly, nonatomic) NSUInteger resourceViewCount;
@property (readonly) id<MTLDevice> _Nonnull device;
@property (readonly, nonatomic, nullable) NSString *label;
- (MTLResourceID)copyResourceViewsFromPool:(nonnull id<MTLResourceViewPool>)sourcePool sourceRange:(NSRange)sourceRange destinationIndex:(NSUInteger)destinationIndex;
@end

#ifdef __cplusplus
}
#endif
