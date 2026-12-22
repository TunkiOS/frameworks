#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLDevice.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MTLIOCompressionStatus : NSInteger;
typedef enum MTLIOCompressionStatus MTLIOCompressionStatus;

enum API_AVAILABLE(macos(13.0), ios(16.0)) MTLIOCompressionStatus : NSInteger {
    MTLIOCompressionStatusComplete = 0,
    MTLIOCompressionStatusError = 1
};
typedef void *MTLIOCompressionContext;
__attribute__((visibility("default"))) extern size_t MTLIOCompressionContextDefaultChunkSize(void);
__attribute__((visibility("default"))) extern MTLIOCompressionContext _Nullable MTLIOCreateCompressionContext(const char * _Nonnull path, MTLIOCompressionMethod type, size_t chunkSize) API_AVAILABLE(macos(13.0), ios(16.0));
__attribute__((visibility("default"))) extern void MTLIOCompressionContextAppendData(MTLIOCompressionContext _Nonnull context, const void * _Nonnull data, size_t size) API_AVAILABLE(macos(13.0), ios(16.0));
__attribute__((visibility("default"))) extern MTLIOCompressionStatus MTLIOFlushAndDestroyCompressionContext(MTLIOCompressionContext _Nonnull context) API_AVAILABLE(macos(13.0), ios(16.0));

#ifdef __cplusplus
}
#endif
