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

API_AVAILABLE(macos(15.0), ios(18.0))
@interface MTLResidencySetDescriptor : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSString *label;
@property (nonatomic) NSUInteger initialCapacity;
@end

API_AVAILABLE(ios(18.0), macos(15.0))
@protocol MTLResidencySet <NSObject>
@property (readonly) id<MTLDevice> _Nonnull device;
@property (readonly, nullable) NSString *label;
@property (readonly) uint64_t allocatedSize;
- (void)requestResidency;
- (void)endResidency;
- (void)addAllocation:(nonnull id<MTLAllocation>)allocation;
- (void)addAllocations:(id<MTLAllocation> _Nonnull const __unsafe_unretained * _Nonnull)allocations count:(NSUInteger)count;
- (void)removeAllocation:(nonnull id<MTLAllocation>)allocation;
- (void)removeAllocations:(id<MTLAllocation> _Nonnull const __unsafe_unretained * _Nonnull)allocations count:(NSUInteger)count;
- (void)removeAllAllocations;
- (BOOL)containsAllocation:(nonnull id<MTLAllocation>)anAllocation;
@property (readonly, copy, nonnull) NSArray<id<MTLAllocation>> *allAllocations;
@property (readonly) NSUInteger allocationCount;
- (void)commit;
@end

#ifdef __cplusplus
}
#endif
