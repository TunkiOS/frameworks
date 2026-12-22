#pragma once
#include <os/availability.h>
#import <MetalKit/MTKDefines.h>
#import <ModelIO/ModelIO.h>
#import <Metal/Metal.h>
#import <simd/simd.h>

typedef NSString *MTKModelError __attribute__((swift_wrapper(enum)));

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern MTKModelError MTKModelErrorDomain API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern MTKModelError MTKModelErrorKey API_AVAILABLE(macos(10.11));

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface MTKMeshBufferAllocator : NSObject <MDLMeshBufferAllocator>
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device;
@property (readonly, nonatomic, nonnull) id<MTLDevice> device;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface MTKMeshBuffer : NSObject <MDLMeshBuffer, MDLNamed>
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, nonatomic) NSUInteger length;
@property (readonly, nonatomic, nonnull) MTKMeshBufferAllocator *allocator;
@property (readonly, nonatomic, nullable) id<MDLMeshBufferZone> zone;
@property (readonly, nonatomic, nonnull) id<MTLBuffer> buffer;
@property (readonly, nonatomic) NSUInteger offset;
@property (readonly, nonatomic) MDLMeshBufferType type;
@end

@class MTKMesh;

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface MTKSubmesh : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, nonatomic) MTLPrimitiveType primitiveType;
@property (readonly, nonatomic) MTLIndexType indexType;
@property (readonly, nonatomic, nonnull) MTKMeshBuffer *indexBuffer;
@property (readonly, nonatomic) NSUInteger indexCount;
@property (readonly, nonatomic, weak, nullable) MTKMesh *mesh;
@property (copy, nonatomic, nonnull) NSString *name;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface MTKMesh : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
- (nullable instancetype)initWithMesh:(nonnull MDLMesh *)mesh device:(nonnull id<MTLDevice>)device error:(NSError * _Nullable * _Nullable)error;
+ (nullable NSArray<MTKMesh *> *)newMeshesFromAsset:(nonnull MDLAsset *)asset device:(nonnull id<MTLDevice>)device sourceMeshes:(NSArray<MDLMesh *> * _Nullable * _Nullable)sourceMeshes error:(NSError * _Nullable * _Nullable)error;
@property (readonly, nonatomic, nonnull) NSArray<MTKMeshBuffer *> *vertexBuffers;
@property (readonly, nonatomic, nonnull) MDLVertexDescriptor *vertexDescriptor;
@property (readonly, nonatomic, nonnull) NSArray<MTKSubmesh *> *submeshes;
@property (readonly, nonatomic) NSUInteger vertexCount;
@property (copy, nonatomic, nonnull) NSString *name;
@end

__attribute__((visibility("default"))) extern MDLVertexDescriptor * _Nonnull MTKModelIOVertexDescriptorFromMetal(MTLVertexDescriptor * _Nonnull metalDescriptor) API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern MDLVertexDescriptor * _Nonnull MTKModelIOVertexDescriptorFromMetalWithError(MTLVertexDescriptor * _Nonnull metalDescriptor, NSError * _Nullable * _Nullable error) API_AVAILABLE(macos(10.12));
__attribute__((visibility("default"))) extern MTLVertexDescriptor * _Nullable MTKMetalVertexDescriptorFromModelIO(MDLVertexDescriptor * _Nonnull modelIODescriptor) API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern MTLVertexDescriptor * _Nullable MTKMetalVertexDescriptorFromModelIOWithError(MDLVertexDescriptor * _Nonnull modelIODescriptor, NSError * _Nullable * _Nullable error) API_AVAILABLE(macos(10.12));
__attribute__((visibility("default"))) extern MDLVertexFormat MTKModelIOVertexFormatFromMetal(MTLVertexFormat vertexFormat) API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern MTLVertexFormat MTKMetalVertexFormatFromModelIO(MDLVertexFormat vertexFormat) API_AVAILABLE(macos(10.11));

#ifdef __cplusplus
}
#endif
