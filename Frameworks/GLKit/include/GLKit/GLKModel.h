#pragma once
#include <os/availability.h>
#import <Availability.h>
#import <ModelIO/ModelIO.h>
#import <GLKit/GLKitBase.h>

#ifdef __cplusplus
extern "C" {
#endif

extern NSString *const kGLKModelErrorDomain API_DEPRECATED("No longer supported.", macos(10.11, 10.14));
extern NSString *const kGLKModelErrorKey API_DEPRECATED("No longer supported.", macos(10.11, 10.14));

API_DEPRECATED("No longer supported.", macos(10.11, 10.14))
@interface GLKMeshBufferAllocator : NSObject <MDLMeshBufferAllocator>
@end

API_DEPRECATED("No longer supported.", macos(10.11, 10.14))
@interface GLKMeshBuffer : NSObject <MDLMeshBuffer>
@property (readonly, nonatomic) NSUInteger length;
@property (readonly, nonatomic, nonnull) GLKMeshBufferAllocator *allocator;
@property (readonly, nonatomic) GLuint glBufferName;
@property (readonly, nonatomic) NSUInteger offset;
@property (readonly, nonatomic, nullable) id<MDLMeshBufferZone> zone;
@property (readonly, nonatomic) MDLMeshBufferType type;
@end

@class GLKMesh;

API_DEPRECATED("No longer supported.", macos(10.11, 10.14))
@interface GLKSubmesh : NSObject
- (nullable instancetype)init __attribute__((unavailable));
@property (readonly, nonatomic) GLenum type;
@property (readonly, nonatomic) GLenum mode;
@property (readonly, nonatomic) GLsizei elementCount;
@property (readonly, nonatomic, nonnull) GLKMeshBuffer *elementBuffer;
@property (readonly, nonatomic, weak, nullable) GLKMesh *mesh;
@property (readonly, nonatomic, nonnull) NSString *name;
@end

API_DEPRECATED("No longer supported.", macos(10.11, 10.14))
@interface GLKMesh : NSObject
- (nullable instancetype)init __attribute__((unavailable));
- (nullable instancetype)initWithMesh:(nonnull MDLMesh *)mesh error:(NSError * _Nullable * _Nullable)error;
+ (nullable NSArray<GLKMesh *> *)newMeshesFromAsset:(nonnull MDLAsset *)asset sourceMeshes:(NSArray<MDLMesh *> * _Nullable * _Nullable)sourceMeshes error:(NSError * _Nullable * _Nullable)error;
@property (readonly, nonatomic) NSUInteger vertexCount;
@property (readonly, nonatomic, nonnull) NSArray<GLKMeshBuffer *> *vertexBuffers;
@property (readonly, nonatomic, nonnull) MDLVertexDescriptor *vertexDescriptor;
@property (readonly, nonatomic, nonnull) NSArray<GLKSubmesh *> *submeshes;
@property (readonly, nonatomic, nonnull) NSString *name;
@end

struct _GLKVertexAttributeParameters {
    GLenum type;
    GLint size;
    GLboolean normalized;
};
typedef struct _GLKVertexAttributeParameters GLKVertexAttributeParameters;
/// What OpenGL is told of an attribute with a Model I/O format, or zeros for a format that OpenGL doesn't have.
extern GLKVertexAttributeParameters GLKVertexAttributeParametersFromModelIO(MDLVertexFormat vertexFormat);

#ifdef __cplusplus
}
#endif
