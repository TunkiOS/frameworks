#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLDefines.h>

@protocol MTLDevice;
@protocol MTLAllocation;
@protocol MTLResource;
@protocol MTLHeap;

#ifdef __cplusplus
extern "C" {
#endif

/// Describes a set of what has to be in memory.
API_AVAILABLE(macos(15.0), ios(18.0))
@interface MTLResidencySetDescriptor : NSObject <NSCopying>
/// A name for looking at later.
@property (copy, nonatomic, nullable) NSString *label;
/// The initial capacity.
@property (nonatomic) NSUInteger initialCapacity;
@end

/// What has to be in memory together.
API_AVAILABLE(ios(18.0), macos(15.0))
@protocol MTLResidencySet <NSObject>
/// The device it belongs to.
@property (readonly) id<MTLDevice> _Nonnull device;
/// A name for looking at later.
@property (readonly, nullable) NSString *label;
/// How many bytes it takes.
@property (readonly) uint64_t allocatedSize;
/// Has everything in memory now.
- (void)requestResidency;
/// No longer needs everything in memory.
- (void)endResidency;
/// Adds something.
- (void)addAllocation:(nonnull id<MTLAllocation>)allocation;
/// Adds several things.
- (void)addAllocations:(id<MTLAllocation> _Nonnull const __unsafe_unretained * _Nonnull)allocations count:(NSUInteger)count;
/// Removes something.
- (void)removeAllocation:(nonnull id<MTLAllocation>)allocation;
/// Removes several things.
- (void)removeAllocations:(id<MTLAllocation> _Nonnull const __unsafe_unretained * _Nonnull)allocations count:(NSUInteger)count;
/// Removes everything.
- (void)removeAllAllocations;
/// Whether something is in it.
- (BOOL)containsAllocation:(nonnull id<MTLAllocation>)anAllocation;
/// The all allocations.
@property (readonly, copy, nonnull) NSArray<id<MTLAllocation>> *allAllocations;
/// How many there are: allocation.
@property (readonly) NSUInteger allocationCount;
/// Gives the work to the device.
- (void)commit;
@end

#ifdef __cplusplus
}
#endif
