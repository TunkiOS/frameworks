#pragma once
#include <os/availability.h>
#import <stdint.h>
#import <Metal/Metal.h>
#import <IOSurface/IOSurface.h>
#import <ParavirtualizedGraphics/PGDefines.h>

@protocol PGDevice;
@protocol PGDisplay;
@class PGDisplayDescriptor;

#ifdef __cplusplus
extern "C" {
#endif

struct PGPhysicalMemoryRange_s {
    uint64_t physicalAddress;
    uint64_t physicalLength;
};
typedef struct PGPhysicalMemoryRange_s PGPhysicalMemoryRange_t API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, tvos);
struct PGTask_s;
typedef struct PGTask_s PGTask_t API_OBSOLETED("No longer supported.", macos(11.0, 27.0, 27.0)) API_UNAVAILABLE(ios, tvos);
struct PGTraceRange_s;
typedef struct PGTraceRange_s PGTraceRange_t API_OBSOLETED("No longer supported.", macos(11.0, 27.0, 27.0)) API_UNAVAILABLE(ios, tvos);
typedef PGTask_t * _Nullable (^PGCreateTask)(uint64_t, void * _Nullable * _Nonnull) API_OBSOLETED("No longer supported.", macos(11.0, 27.0, 27.0)) API_UNAVAILABLE(ios, tvos);
typedef void (^PGDestroyTask)(PGTask_t * _Nonnull) API_OBSOLETED("No longer supported.", macos(11.0, 27.0, 27.0)) API_UNAVAILABLE(ios, tvos);
typedef bool (^PGMapMemory)(PGTask_t * _Nonnull, uint32_t, uint64_t, bool, PGPhysicalMemoryRange_t * _Nonnull) API_OBSOLETED("No longer supported.", macos(11.0, 27.0, 27.0)) API_UNAVAILABLE(ios, tvos);
typedef bool (^PGUnmapMemory)(PGTask_t * _Nonnull, uint64_t, uint64_t) API_OBSOLETED("No longer supported.", macos(11.0, 27.0, 27.0)) API_UNAVAILABLE(ios, tvos);
typedef bool (^PGReadMemory)(uint64_t, uint64_t, void * _Nonnull) API_OBSOLETED("No longer supported.", macos(11.0, 27.0, 27.0)) API_UNAVAILABLE(ios, tvos);
typedef void (^PGRaiseInterrupt)(uint32_t) API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, tvos);
typedef void (^PGTraceRangeHandler)(PGPhysicalMemoryRange_t * _Nonnull) API_OBSOLETED("No longer supported.", macos(11.0, 27.0, 27.0)) API_UNAVAILABLE(ios, tvos);
typedef PGTraceRange_t * _Nullable (^PGAddTraceRange)(PGPhysicalMemoryRange_t * _Nonnull, PGTraceRangeHandler _Nonnull) API_OBSOLETED("No longer supported.", macos(11.0, 27.0, 27.0)) API_UNAVAILABLE(ios, tvos);
typedef void (^PGRemoveTraceRange)(PGTraceRange_t * _Nonnull) API_OBSOLETED("No longer supported.", macos(11.0, 27.0, 27.0)) API_UNAVAILABLE(ios, tvos);

__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, tvos)
@interface PGDeviceDescriptor : NSObject
@property (readwrite, retain, nonatomic, nullable) id<MTLDevice> device API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, tvos);
@property (readwrite, nonatomic) size_t mmioLength API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, tvos);
@property (readwrite, copy, nonatomic, nullable) PGCreateTask createTask API_OBSOLETED("No longer supported.", macos(11.0, 27.0, 27.0)) API_UNAVAILABLE(ios, tvos);
@property (readwrite, copy, nonatomic, nullable) PGDestroyTask destroyTask API_OBSOLETED("No longer supported.", macos(11.0, 27.0, 27.0)) API_UNAVAILABLE(ios, tvos);
@property (readwrite, copy, nonatomic, nullable) PGMapMemory mapMemory API_OBSOLETED("No longer supported.", macos(11.0, 27.0, 27.0)) API_UNAVAILABLE(ios, tvos);
@property (readwrite, copy, nonatomic, nullable) PGUnmapMemory unmapMemory API_OBSOLETED("No longer supported.", macos(11.0, 27.0, 27.0)) API_UNAVAILABLE(ios, tvos);
@property (readwrite, copy, nonatomic, nullable) PGReadMemory readMemory API_OBSOLETED("No longer supported.", macos(11.0, 27.0, 27.0)) API_UNAVAILABLE(ios, tvos);
@property (readwrite, copy, nonatomic, nullable) PGRaiseInterrupt raiseInterrupt API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, tvos);
@property (readwrite, copy, nonatomic, nullable) PGAddTraceRange addTraceRange API_OBSOLETED("No longer supported.", macos(11.0, 27.0, 27.0)) API_UNAVAILABLE(ios, tvos);
@property (readwrite, copy, nonatomic, nullable) PGRemoveTraceRange removeTraceRange API_OBSOLETED("No longer supported.", macos(11.0, 27.0, 27.0)) API_UNAVAILABLE(ios, tvos);
@property (readwrite, nonatomic) uint32_t displayPortCount API_AVAILABLE(macos(13.0)) API_UNAVAILABLE(ios, tvos);
@end

API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, tvos)
@protocol PGDevice <NSObject>
- (uint32_t)mmioReadAtOffset:(size_t)offset API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, tvos);
- (void)mmioWriteAtOffset:(size_t)offset value:(uint32_t)value API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, tvos);
- (id<PGDisplay> _Nullable)newDisplayWithDescriptor:(PGDisplayDescriptor * _Nonnull)descriptor port:(NSUInteger)port serialNum:(uint32_t)serialNum API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, tvos);
- (void)willSuspend API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, tvos);
- (NSData * _Nullable)finishSuspend __attribute__((ns_returns_retained)) API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, tvos);
- (bool)willResumeWithSuspendState:(NSData * _Nonnull)suspendState error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, tvos);
- (void)didResume API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, tvos);
- (void)pause API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, tvos);
- (void)unpause API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, tvos);
- (void)stop API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, tvos);
- (void)reset API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, tvos);
@end

__attribute__((visibility("default"))) extern id<PGDevice> _Nullable PGNewDeviceWithDescriptor(PGDeviceDescriptor * _Nonnull descriptor) API_OBSOLETED("No longer supported.", macos(11.0, 15.2, 27.0)) API_UNAVAILABLE(ios, tvos);
__attribute__((visibility("default"))) extern id<PGDevice> _Nullable PGCreateDeviceWithDescriptor(PGDeviceDescriptor * _Nonnull descriptor) API_AVAILABLE(macos(15.2)) API_UNAVAILABLE(ios, tvos);
__attribute__((visibility("default"))) extern uint32_t PGMaxDisplayPortCount(void) API_AVAILABLE(macos(13.0)) API_UNAVAILABLE(ios, tvos);
__attribute__((visibility("default"))) extern NSErrorDomain PGResumeErrorDomain API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, tvos);
enum __attribute__((enum_extensibility(open))) PGResumeErrorCode : NSUInteger;
typedef enum PGResumeErrorCode PGResumeErrorCode;

enum API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, tvos) PGResumeErrorCode : NSUInteger {
    PGResumeErrorCodeInternalFault = 0,
    PGResumeErrorCodeInvalidSuspendStateVersion,
    PGResumeErrorCodeInvalidContent,
    PGResumeErrorCodeInvalidGuestVersion,
    PGResumeErrorCodeIncompatibleDevice,
    PGResumeErrorCodeInvalidDisplayPortCount
};
__attribute__((visibility("default"))) extern NSURL * _Nonnull PGCopyOptionROMURL(void) API_DEPRECATED("No longer supported.", macos(11.0, 27.0)) API_UNAVAILABLE(ios);

#ifdef __cplusplus
}
#endif
