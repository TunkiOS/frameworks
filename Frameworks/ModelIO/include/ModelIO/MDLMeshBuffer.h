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

enum MDLMeshBufferType : NSUInteger {
    MDLMeshBufferTypeVertex = 1,
    MDLMeshBufferTypeIndex = 2,
    MDLMeshBufferTypeCustom = 3
};
@protocol MDLMeshBuffer;
@protocol MDLMeshBufferAllocator;
@protocol MDLMeshBufferZone;

API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLMeshBufferMap : NSObject
- (nonnull instancetype)initWithBytes:(nonnull void *)bytes deallocator:(nullable void (^)(void))deallocator;
@property (readonly, nonatomic) void * _Nonnull bytes;
@end

API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0))
@protocol MDLMeshBuffer <NSObject, NSCopying>
- (void)fillData:(nonnull NSData *)data offset:(NSUInteger)offset;
- (nonnull MDLMeshBufferMap *)map;
@property (readonly, nonatomic) NSUInteger length;
@property (readonly, retain, nonatomic) id<MDLMeshBufferAllocator> _Nonnull allocator;
@property (readonly, retain, nonatomic) id<MDLMeshBufferZone> _Nonnull zone;
@property (readonly, nonatomic) MDLMeshBufferType type;
@end

API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLMeshBufferData : NSObject <MDLMeshBuffer>
- (nonnull instancetype)initWithType:(MDLMeshBufferType)type length:(NSUInteger)length;
- (nonnull instancetype)initWithType:(MDLMeshBufferType)type data:(nullable NSData *)data;
@property (readonly, retain, nonatomic) NSData * _Nonnull data;
@end

API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0))
@protocol MDLMeshBufferZone <NSObject>
@property (readonly, nonatomic) NSUInteger capacity;
@property (readonly, nonatomic) id<MDLMeshBufferAllocator> _Nonnull allocator;
@end

API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0))
@protocol MDLMeshBufferAllocator <NSObject>
- (nonnull id<MDLMeshBufferZone>)newZone:(NSUInteger)capacity;
- (nonnull id<MDLMeshBufferZone>)newZoneForBuffersWithSize:(nonnull NSArray<NSNumber *> *)sizes andType:(nonnull NSArray<NSNumber *> *)types;
- (nonnull id<MDLMeshBuffer>)newBuffer:(NSUInteger)length type:(MDLMeshBufferType)type;
- (nonnull id<MDLMeshBuffer>)newBufferWithData:(nonnull NSData *)data type:(MDLMeshBufferType)type;
- (nullable id<MDLMeshBuffer>)newBufferFromZone:(nullable id<MDLMeshBufferZone>)zone length:(NSUInteger)length type:(MDLMeshBufferType)type;
- (nullable id<MDLMeshBuffer>)newBufferFromZone:(nullable id<MDLMeshBufferZone>)zone data:(nonnull NSData *)data type:(MDLMeshBufferType)type;
@end

API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLMeshBufferDataAllocator : NSObject <MDLMeshBufferAllocator>
@end

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MDLMeshBufferZoneDefault : NSObject <MDLMeshBufferZone>
@property (readonly, nonatomic) NSUInteger capacity;
@property (readonly, retain, nonatomic) id<MDLMeshBufferAllocator> _Nonnull allocator;
@end

#ifdef __cplusplus
}
#endif
