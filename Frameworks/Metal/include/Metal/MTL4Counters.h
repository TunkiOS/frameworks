#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLDefines.h>

/// For the newer commands: timestamp heap entry.
typedef struct {
    /// The timestamp.
    uint64_t timestamp;
} MTL4TimestampHeapEntry API_AVAILABLE(macos(26.0), ios(26.0));

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MTL4CounterHeapType : NSInteger;
typedef enum MTL4CounterHeapType MTL4CounterHeapType;

/// For the newer commands: counter heap type.
enum API_AVAILABLE(macos(26.0), ios(26.0)) MTL4CounterHeapType : NSInteger {
    /// It isn't valid.
    MTL4CounterHeapTypeInvalid,
    /// Timestamp.
    MTL4CounterHeapTypeTimestamp
};
enum __attribute__((enum_extensibility(open))) MTL4TimestampGranularity : NSInteger;
typedef enum MTL4TimestampGranularity MTL4TimestampGranularity;

/// For the newer commands: timestamp granularity.
enum API_AVAILABLE(macos(26.0), ios(26.0)) MTL4TimestampGranularity : NSInteger {
    /// Relaxed.
    MTL4TimestampGranularityRelaxed = 0,
    /// Precise.
    MTL4TimestampGranularityPrecise = 1
};

/// For the newer commands: describes a counter heap.
API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4CounterHeapDescriptor : NSObject <NSCopying>
/// The type.
@property (nonatomic) MTL4CounterHeapType type;
/// The count.
@property (nonatomic) NSUInteger count;
@end

/// For the newer commands: counter heap.
API_AVAILABLE(ios(26.0), macos(26.0))
@protocol MTL4CounterHeap <NSObject>
/// A name for looking at later.
@property (copy, atomic, nullable) NSString *label;
/// The count.
@property (readonly) NSUInteger count;
/// The type.
@property (readonly) MTL4CounterHeapType type;
/// Makes values of counters readable.
- (nullable NSData *)resolveCounterRange:(NSRange)range;
/// Forgets values.
- (void)invalidateCounterRange:(NSRange)range;
@end

#ifdef __cplusplus
}
#endif
