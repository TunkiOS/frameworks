#pragma once
#include <os/availability.h>
#import <Virtualization/VZDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0))
@interface VZVirtioQueueElement : NSObject
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly) NSUInteger readBuffersByteCount;
@property (readonly) NSUInteger readBuffersAvailableByteCount;
@property (readonly) NSUInteger writeBuffersByteCount;
@property (readonly) NSUInteger writeBuffersAvailableByteCount;
@property (readonly) NSUInteger writtenByteCount;
- (nonnull NSArray<NSData *> *)readBuffers;
- (nullable NSData *)peekIntoReadBuffersWithExactLength:(NSUInteger)exactLength error:(NSError * _Nullable * _Nullable)error;
- (nullable NSData *)readBytesWithExactLength:(NSUInteger)exactLength error:(NSError * _Nullable * _Nullable)error;
- (BOOL)readBytesIntoBuffer:(nonnull void *)buffer exactLength:(NSUInteger)exactLength error:(NSError * _Nullable * _Nullable)error;
- (BOOL)writeData:(nonnull NSData *)data error:(NSError * _Nullable * _Nullable)error;
- (BOOL)writeBuffer:(nonnull void *)buffer exactLength:(NSUInteger)exactLength error:(NSError * _Nullable * _Nullable)error;
- (void)returnToQueue;
@end

#ifdef __cplusplus
}
#endif
