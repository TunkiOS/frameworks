#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLDefines.h>

typedef struct {
    uint64_t timestamp;
} MTL4TimestampHeapEntry API_AVAILABLE(macos(26.0), ios(26.0));

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MTL4CounterHeapType : NSInteger;
typedef enum MTL4CounterHeapType MTL4CounterHeapType;

enum API_AVAILABLE(macos(26.0), ios(26.0)) MTL4CounterHeapType : NSInteger {
    MTL4CounterHeapTypeInvalid,
    MTL4CounterHeapTypeTimestamp
};
enum __attribute__((enum_extensibility(open))) MTL4TimestampGranularity : NSInteger;
typedef enum MTL4TimestampGranularity MTL4TimestampGranularity;

enum API_AVAILABLE(macos(26.0), ios(26.0)) MTL4TimestampGranularity : NSInteger {
    MTL4TimestampGranularityRelaxed = 0,
    MTL4TimestampGranularityPrecise = 1
};

API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4CounterHeapDescriptor : NSObject <NSCopying>
@property (nonatomic) MTL4CounterHeapType type;
@property (nonatomic) NSUInteger count;
@end

API_AVAILABLE(ios(26.0), macos(26.0))
@protocol MTL4CounterHeap <NSObject>
@property (copy, atomic, nullable) NSString *label;
@property (readonly) NSUInteger count;
@property (readonly) MTL4CounterHeapType type;
- (nullable NSData *)resolveCounterRange:(NSRange)range;
- (void)invalidateCounterRange:(NSRange)range;
@end

#ifdef __cplusplus
}
#endif
