#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <ModelIO/ModelIOExports.h>
#import <ModelIO/MDLTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MDLMeshBufferType : NSUInteger;
typedef enum MDLMeshBufferType MDLMeshBufferType;

/// What is in a buffer.
enum MDLMeshBufferType : NSUInteger {
    /// Vertices.
    MDLMeshBufferTypeVertex = 1,
    /// Which vertices make faces.
    MDLMeshBufferTypeIndex = 2,
    /// Something else.
    MDLMeshBufferTypeCustom = 3
};
@protocol MDLMeshBuffer;
@protocol MDLMeshBufferAllocator;
@protocol MDLMeshBufferZone;

/// Lets a program read and change a buffer for as long as it is there.
API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLMeshBufferMap : NSObject
/// Makes one of memory. The block is called at the end.
- (nonnull instancetype)initWithBytes:(nonnull void *)bytes deallocator:(nullable void (^)(void))deallocator;
/// The memory.
@property (readonly, nonatomic) void * _Nonnull bytes;
@end

/// Memory for a mesh.
API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0))
@protocol MDLMeshBuffer <NSObject, NSCopying>
/// Copies data into it.
- (void)fillData:(nonnull NSData *)data offset:(NSUInteger)offset;
/// Lets the program read and change it.
- (nonnull MDLMeshBufferMap *)map;
/// How many bytes it has.
@property (readonly, nonatomic) NSUInteger length;
/// What made the buffers.
@property (readonly, retain, nonatomic) id<MDLMeshBufferAllocator> _Nonnull allocator;
/// The zone it is from, or nil.
@property (readonly, retain, nonatomic) id<MDLMeshBufferZone> _Nonnull zone;
/// What is in it.
@property (readonly, nonatomic) MDLMeshBufferType type;
@end

/// Such memory as ordinary data.
API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLMeshBufferData : NSObject <MDLMeshBuffer>
/// Makes one of zeros.
- (nonnull instancetype)initWithType:(MDLMeshBufferType)type length:(NSUInteger)length;
/// Makes one of data.
- (nonnull instancetype)initWithType:(MDLMeshBufferType)type data:(nullable NSData *)data;
/// The data.
@property (readonly, retain, nonatomic) NSData * _Nonnull data;
@end

/// Memory that several buffers share.
API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0))
@protocol MDLMeshBufferZone <NSObject>
/// How many bytes it has.
@property (readonly, nonatomic) NSUInteger capacity;
/// What made the buffers.
@property (readonly, nonatomic) id<MDLMeshBufferAllocator> _Nonnull allocator;
@end

/// Makes buffers.
API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0))
@protocol MDLMeshBufferAllocator <NSObject>
/// Makes a zone with a number of bytes.
- (nonnull id<MDLMeshBufferZone>)newZone:(NSUInteger)capacity;
/// Makes a zone that is large enough for some buffers.
- (nonnull id<MDLMeshBufferZone>)newZoneForBuffersWithSize:(nonnull NSArray<NSNumber *> *)sizes andType:(nonnull NSArray<NSNumber *> *)types;
/// Makes a buffer with a number of bytes.
- (nonnull id<MDLMeshBuffer>)newBuffer:(NSUInteger)length type:(MDLMeshBufferType)type;
/// Makes a buffer of data.
- (nonnull id<MDLMeshBuffer>)newBufferWithData:(nonnull NSData *)data type:(MDLMeshBufferType)type;
/// Makes a buffer in a zone, or returns nil if there is no room.
- (nullable id<MDLMeshBuffer>)newBufferFromZone:(nullable id<MDLMeshBufferZone>)zone length:(NSUInteger)length type:(MDLMeshBufferType)type;
/// Makes a buffer of data in a zone, or returns nil if there is no room.
- (nullable id<MDLMeshBuffer>)newBufferFromZone:(nullable id<MDLMeshBufferZone>)zone data:(nonnull NSData *)data type:(MDLMeshBufferType)type;
@end

/// Makes buffers of ordinary data.
API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLMeshBufferDataAllocator : NSObject <MDLMeshBufferAllocator>
@end

/// The zones of that one.
API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MDLMeshBufferZoneDefault : NSObject <MDLMeshBufferZone>
/// How many bytes it has.
@property (readonly, nonatomic) NSUInteger capacity;
/// What made the buffers.
@property (readonly, retain, nonatomic) id<MDLMeshBufferAllocator> _Nonnull allocator;
@end

#ifdef __cplusplus
}
#endif
