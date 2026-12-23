#pragma once
#include <os/availability.h>
#import <MetalKit/MTKDefines.h>
#import <ModelIO/ModelIO.h>
#import <Metal/Metal.h>
#import <simd/simd.h>

/// The domain of the errors about meshes, and the key of what they say.
typedef NSString *MTKModelError __attribute__((swift_wrapper(enum)));

#ifdef __cplusplus
extern "C" {
#endif

/// The domain of errors from turning meshes and vertex descriptors into the other framework's.
__attribute__((visibility("default"))) extern MTKModelError MTKModelErrorDomain API_AVAILABLE(macos(10.11));
/// What went wrong, as a string in the error's user info.
__attribute__((visibility("default"))) extern MTKModelError MTKModelErrorKey API_AVAILABLE(macos(10.11));

/// Makes Metal buffers for the meshes of Model I/O, so that they can be drawn without a copy.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface MTKMeshBufferAllocator : NSObject <MDLMeshBufferAllocator>
- (nonnull instancetype)init __attribute__((unavailable));
/// An allocator of buffers of a device.
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device;
/// The device that the buffers belong to.
@property (readonly, nonatomic, nonnull) id<MTLDevice> device;
@end

/// A part of a Metal buffer that holds the vertices or the indices of a mesh.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface MTKMeshBuffer : NSObject <MDLMeshBuffer, MDLNamed>
- (nonnull instancetype)init __attribute__((unavailable));
/// How many bytes the vertices or indices take.
@property (readonly, nonatomic) NSUInteger length;
/// The allocator that made this.
@property (readonly, nonatomic, nonnull) MTKMeshBufferAllocator *allocator;
/// The zone whose Metal buffer this is a part of, if any.
@property (readonly, nonatomic, nullable) id<MDLMeshBufferZone> zone;
/// The Metal buffer, which a zone's buffers share.
@property (readonly, nonatomic, nonnull) id<MTLBuffer> buffer;
/// Where in the Metal buffer this starts, in bytes.
@property (readonly, nonatomic) NSUInteger offset;
/// Whether this holds vertices or indices.
@property (readonly, nonatomic) MDLMeshBufferType type;
@end

@class MTKMesh;

/// A list of indices into a mesh's vertices, and how to draw them.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface MTKSubmesh : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
/// What the indices make: points, lines or triangles.
@property (readonly, nonatomic) MTLPrimitiveType primitiveType;
/// Whether an index has 16 or 32 bits.
@property (readonly, nonatomic) MTLIndexType indexType;
/// The indices.
@property (readonly, nonatomic, nonnull) MTKMeshBuffer *indexBuffer;
/// How many indices to draw.
@property (readonly, nonatomic) NSUInteger indexCount;
/// The mesh that this is a part of.
@property (readonly, nonatomic, weak, nullable) MTKMesh *mesh;
/// The name, which is the Model I/O object's at first.
@property (copy, nonatomic, nonnull) NSString *name;
@end

/// The buffers of a Model I/O mesh, ready to be drawn with Metal.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface MTKMesh : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
/// A mesh that draws a Model I/O mesh. Its buffers have to be from an MTKMeshBufferAllocator.
- (nullable instancetype)initWithMesh:(nonnull MDLMesh *)mesh device:(nonnull id<MTLDevice>)device error:(NSError * _Nullable * _Nullable)error;
/// Meshes for all those of an asset, nested ones too. The Model I/O meshes are given back in the same order.
+ (nullable NSArray<MTKMesh *> *)newMeshesFromAsset:(nonnull MDLAsset *)asset device:(nonnull id<MTLDevice>)device sourceMeshes:(NSArray<MDLMesh *> * _Nullable * _Nullable)sourceMeshes error:(NSError * _Nullable * _Nullable)error;
/// The buffers of the vertices, in the order of the descriptor's layouts.
@property (readonly, nonatomic, nonnull) NSArray<MTKMeshBuffer *> *vertexBuffers;
/// How the vertices lie in the buffers.
@property (readonly, nonatomic, nonnull) MDLVertexDescriptor *vertexDescriptor;
/// The parts to draw.
@property (readonly, nonatomic, nonnull) NSArray<MTKSubmesh *> *submeshes;
/// How many vertices the buffers have.
@property (readonly, nonatomic) NSUInteger vertexCount;
/// The name, which is the Model I/O object's at first.
@property (copy, nonatomic, nonnull) NSString *name;
@end

/// Model I/O's form of a Metal vertex descriptor. The attributes have no names; it's empty when a format has no counterpart.
__attribute__((visibility("default"))) extern MDLVertexDescriptor * _Nonnull MTKModelIOVertexDescriptorFromMetal(MTLVertexDescriptor * _Nonnull metalDescriptor) API_AVAILABLE(macos(10.11));
/// The same, with an error that says which format has no counterpart.
__attribute__((visibility("default"))) extern MDLVertexDescriptor * _Nonnull MTKModelIOVertexDescriptorFromMetalWithError(MTLVertexDescriptor * _Nonnull metalDescriptor, NSError * _Nullable * _Nullable error) API_AVAILABLE(macos(10.12));
/// Metal's form of a Model I/O vertex descriptor, or nil when a format has no counterpart.
__attribute__((visibility("default"))) extern MTLVertexDescriptor * _Nullable MTKMetalVertexDescriptorFromModelIO(MDLVertexDescriptor * _Nonnull modelIODescriptor) API_AVAILABLE(macos(10.11));
/// The same, with an error that says which format has no counterpart.
__attribute__((visibility("default"))) extern MTLVertexDescriptor * _Nullable MTKMetalVertexDescriptorFromModelIOWithError(MDLVertexDescriptor * _Nonnull modelIODescriptor, NSError * _Nullable * _Nullable error) API_AVAILABLE(macos(10.12));
/// The Model I/O format of the same components, or the invalid one.
__attribute__((visibility("default"))) extern MDLVertexFormat MTKModelIOVertexFormatFromMetal(MTLVertexFormat vertexFormat) API_AVAILABLE(macos(10.11));
/// The Metal format of the same components, or the invalid one.
__attribute__((visibility("default"))) extern MTLVertexFormat MTKMetalVertexFormatFromModelIO(MDLVertexFormat vertexFormat) API_AVAILABLE(macos(10.11));

#ifdef __cplusplus
}
#endif
