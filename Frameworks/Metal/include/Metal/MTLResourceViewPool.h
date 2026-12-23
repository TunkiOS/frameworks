#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLAllocation.h>
#import <Metal/MTLDevice.h>
#import <Metal/MTLTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Describes a pool of views.
__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTLResourceViewPoolDescriptor : NSObject <NSCopying>
/// How many there are: resource view.
@property (readwrite, nonatomic) NSUInteger resourceViewCount;
/// A name for looking at later.
@property (copy, nonatomic, nullable) NSString *label;
@end

/// Views of resources, by number.
API_AVAILABLE(ios(26.0), macos(26.0))
@protocol MTLResourceViewPool <NSObject>
/// The base resource ID.
@property (readonly, nonatomic) MTLResourceID baseResourceID;
/// How many there are: resource view.
@property (readonly, nonatomic) NSUInteger resourceViewCount;
/// The device it belongs to.
@property (readonly) id<MTLDevice> _Nonnull device;
/// A name for looking at later.
@property (readonly, nonatomic, nullable) NSString *label;
/// Copies views.
- (MTLResourceID)copyResourceViewsFromPool:(nonnull id<MTLResourceViewPool>)sourcePool sourceRange:(NSRange)sourceRange destinationIndex:(NSUInteger)destinationIndex;
@end

#ifdef __cplusplus
}
#endif
