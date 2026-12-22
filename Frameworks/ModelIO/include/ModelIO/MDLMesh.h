#pragma once
#include <os/availability.h>
#import <ModelIO/MDLTypes.h>
#import <ModelIO/MDLLight.h>
#import <ModelIO/MDLTransform.h>
#import <ModelIO/MDLSubmesh.h>
#import <ModelIO/MDLMeshBuffer.h>
#import <ModelIO/MDLVertexDescriptor.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Where something about vertices is in memory.
API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLVertexAttributeData : NSObject
/// Keeps the memory there.
@property (retain, nonatomic) MDLMeshBufferMap * _Nonnull map;
/// Where the first one is.
@property (nonatomic) void * _Nonnull dataStart;
/// How many bytes it is from one to the next.
@property (nonatomic) NSUInteger stride;
/// What each is made of.
@property (nonatomic) MDLVertexFormat format;
/// How many bytes there are.
@property (nonatomic) NSUInteger bufferSize API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0));
@end

/// Vertices, and the faces between them.
API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLMesh : MDLObject
/// Makes one with nothing in it.
- (nonnull instancetype)initWithBufferAllocator:(nullable id<MDLMeshBufferAllocator>)bufferAllocator;
/// Makes one whose vertices are in a buffer.
- (nonnull instancetype)initWithVertexBuffer:(nonnull id<MDLMeshBuffer>)vertexBuffer vertexCount:(NSUInteger)vertexCount descriptor:(nonnull MDLVertexDescriptor *)descriptor submeshes:(nonnull NSArray<MDLSubmesh *> *)submeshes;
/// Makes one whose vertices are in several buffers.
- (nonnull instancetype)initWithVertexBuffers:(nonnull NSArray<id<MDLMeshBuffer>> *)vertexBuffers vertexCount:(NSUInteger)vertexCount descriptor:(nonnull MDLVertexDescriptor *)descriptor submeshes:(nonnull NSArray<MDLSubmesh *> *)submeshes;
/// Something about the vertices, as it is.
- (nullable MDLVertexAttributeData *)vertexAttributeDataForAttributeNamed:(nonnull NSString *)name;
/// Something about the vertices, in another format.
- (nullable MDLVertexAttributeData *)vertexAttributeDataForAttributeNamed:(nonnull NSString *)name asFormat:(MDLVertexFormat)format;
/// The smallest box with everything in it.
@property (readonly, nonatomic) MDLAxisAlignedBoundingBox boundingBox;
/// What the vertices are made of.
@property (readwrite, copy, nonatomic) MDLVertexDescriptor * _Nonnull vertexDescriptor;
/// How many vertices there are.
@property (readwrite, nonatomic) NSUInteger vertexCount;
/// The buffers with the vertices.
@property (readwrite, retain, nonatomic) NSArray<id<MDLMeshBuffer>> * _Nonnull vertexBuffers;
/// The faces.
@property (copy, nonatomic, nullable) NSMutableArray<MDLSubmesh *> *submeshes;
/// What made the buffers.
@property (readonly, retain, nonatomic) id<MDLMeshBufferAllocator> _Nonnull allocator;
@end

/// Changes to a mesh.
@interface MDLMesh(Modifiers)
/// Adds something about the vertices, which is 0 at first.
- (void)addAttributeWithName:(nonnull NSString *)name format:(MDLVertexFormat)format;
/// Adds something about the vertices.
- (void)addAttributeWithName:(nonnull NSString *)name format:(MDLVertexFormat)format type:(nonnull NSString *)type data:(nonnull NSData *)data stride:(NSInteger)stride;
/// Adds something about the vertices at a time.
- (void)addAttributeWithName:(nonnull NSString *)name format:(MDLVertexFormat)format type:(nonnull NSString *)type data:(nonnull NSData *)data stride:(NSInteger)stride time:(NSTimeInterval)time;
/// Works out which way the vertices face. Edges sharper than the threshold stay sharp.
- (void)addNormalsWithAttributeNamed:(nullable NSString *)attributeName creaseThreshold:(float)creaseThreshold;
/// Works out which ways the image goes at the vertices.
- (void)addTangentBasisForTextureCoordinateAttributeNamed:(nonnull NSString *)textureCoordinateAttributeName tangentAttributeNamed:(nonnull NSString *)tangentAttributeName bitangentAttributeNamed:(nullable NSString *)bitangentAttributeName;
/// Works out which way the image goes at the vertices, with a sign for the other way.
- (void)addTangentBasisForTextureCoordinateAttributeNamed:(nonnull NSString *)textureCoordinateAttributeName normalAttributeNamed:(nonnull NSString *)normalAttributeName tangentAttributeNamed:(nonnull NSString *)tangentAttributeName;
/// Works out which way the image goes at the vertices, square to the way they face.
- (void)addOrthTanBasisForTextureCoordinateAttributeNamed:(nonnull NSString *)textureCoordinateAttributeName normalAttributeNamed:(nonnull NSString *)normalAttributeName tangentAttributeNamed:(nonnull NSString *)tangentAttributeName API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
/// Gives each face its own place in an image.
- (void)addUnwrappedTextureCoordinatesForAttributeNamed:(nonnull NSString *)textureCoordinateAttributeName;
/// Turns places in the image upside down.
- (void)flipTextureCoordinatesInAttributeNamed:(nonnull NSString *)textureCoordinateAttributeName API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
/// Gives each face its own vertices.
- (void)makeVerticesUnique API_DEPRECATED("No longer supported.", macos(10.11, 10.13));
/// Gives each face its own vertices, and says why if that failed.
- (BOOL)makeVerticesUniqueAndReturnError:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
/// Puts something else about the vertices in place of what is there.
- (void)replaceAttributeNamed:(nonnull NSString *)name withData:(nonnull MDLVertexAttributeData *)newData;
/// Copies something about the vertices over what is there.
- (void)updateAttributeNamed:(nonnull NSString *)name withData:(nonnull MDLVertexAttributeData *)newData;
/// Removes something about the vertices.
- (void)removeAttributeNamed:(nonnull NSString *)name;
@end

/// Meshes of simple shapes.
@interface MDLMesh(Generators)
/// Makes a box.
- (nonnull instancetype)initBoxWithExtent:(vector_float3)extent segments:(vector_uint3)segments inwardNormals:(BOOL)inwardNormals geometryType:(MDLGeometryType)geometryType allocator:(nullable id<MDLMeshBufferAllocator>)allocator;
/// Makes a sphere.
- (nonnull instancetype)initSphereWithExtent:(vector_float3)extent segments:(vector_uint2)segments inwardNormals:(BOOL)inwardNormals geometryType:(MDLGeometryType)geometryType allocator:(nullable id<MDLMeshBufferAllocator>)allocator;
/// Makes half a sphere, open or closed.
- (nonnull instancetype)initHemisphereWithExtent:(vector_float3)extent segments:(vector_uint2)segments inwardNormals:(BOOL)inwardNormals cap:(BOOL)cap geometryType:(MDLGeometryType)geometryType allocator:(nullable id<MDLMeshBufferAllocator>)allocator;
/// Makes a cylinder, open or closed.
- (nonnull instancetype)initCylinderWithExtent:(vector_float3)extent segments:(vector_uint2)segments inwardNormals:(BOOL)inwardNormals topCap:(BOOL)topCap bottomCap:(BOOL)bottomCap geometryType:(MDLGeometryType)geometryType allocator:(nullable id<MDLMeshBufferAllocator>)allocator;
/// Makes a cylinder with half a sphere at each end.
- (nonnull instancetype)initCapsuleWithExtent:(vector_float3)extent cylinderSegments:(vector_uint2)segments hemisphereSegments:(int)hemisphereSegments inwardNormals:(BOOL)inwardNormals geometryType:(MDLGeometryType)geometryType allocator:(nullable id<MDLMeshBufferAllocator>)allocator;
/// Makes a cone, open or closed.
- (nonnull instancetype)initConeWithExtent:(vector_float3)extent segments:(vector_uint2)segments inwardNormals:(BOOL)inwardNormals cap:(BOOL)cap geometryType:(MDLGeometryType)geometryType allocator:(nullable id<MDLMeshBufferAllocator>)allocator;
/// Makes a rectangle.
- (nonnull instancetype)initPlaneWithExtent:(vector_float3)extent segments:(vector_uint2)segments geometryType:(MDLGeometryType)geometryType allocator:(nullable id<MDLMeshBufferAllocator>)allocator;
/// Makes a solid of twenty triangles.
- (nonnull instancetype)initIcosahedronWithExtent:(vector_float3)extent inwardNormals:(BOOL)inwardNormals geometryType:(MDLGeometryType)geometryType allocator:(nullable id<MDLMeshBufferAllocator>)allocator;
/// Makes a smoother mesh of another.
- (nonnull instancetype)initMeshBySubdividingMesh:(nonnull MDLMesh *)mesh submeshIndex:(int)submeshIndex subdivisionLevels:(unsigned int)subdivisionLevels allocator:(nullable id<MDLMeshBufferAllocator>)allocator;
/// Makes a box.
+ (nonnull instancetype)newBoxWithDimensions:(vector_float3)dimensions segments:(vector_uint3)segments geometryType:(MDLGeometryType)geometryType inwardNormals:(BOOL)inwardNormals allocator:(nullable id<MDLMeshBufferAllocator>)allocator;
/// Makes a sphere or half of one.
+ (nonnull instancetype)newEllipsoidWithRadii:(vector_float3)radii radialSegments:(NSUInteger)radialSegments verticalSegments:(NSUInteger)verticalSegments geometryType:(MDLGeometryType)geometryType inwardNormals:(BOOL)inwardNormals hemisphere:(BOOL)hemisphere allocator:(nullable id<MDLMeshBufferAllocator>)allocator;
/// Makes a closed cylinder.
+ (nonnull instancetype)newCylinderWithHeight:(float)height radii:(vector_float2)radii radialSegments:(NSUInteger)radialSegments verticalSegments:(NSUInteger)verticalSegments geometryType:(MDLGeometryType)geometryType inwardNormals:(BOOL)inwardNormals allocator:(nullable id<MDLMeshBufferAllocator>)allocator;
/// Makes a cylinder with half a sphere at each end.
+ (nonnull instancetype)newCapsuleWithHeight:(float)height radii:(vector_float2)radii radialSegments:(NSUInteger)radialSegments verticalSegments:(NSUInteger)verticalSegments hemisphereSegments:(NSUInteger)hemisphereSegments geometryType:(MDLGeometryType)geometryType inwardNormals:(BOOL)inwardNormals allocator:(nullable id<MDLMeshBufferAllocator>)allocator API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
/// Makes a closed cone.
+ (nonnull instancetype)newEllipticalConeWithHeight:(float)height radii:(vector_float2)radii radialSegments:(NSUInteger)radialSegments verticalSegments:(NSUInteger)verticalSegments geometryType:(MDLGeometryType)geometryType inwardNormals:(BOOL)inwardNormals allocator:(nullable id<MDLMeshBufferAllocator>)allocator;
/// Makes a rectangle.
+ (nonnull instancetype)newPlaneWithDimensions:(vector_float2)dimensions segments:(vector_uint2)segments geometryType:(MDLGeometryType)geometryType allocator:(nullable id<MDLMeshBufferAllocator>)allocator;
/// Makes a solid of twenty triangles.
+ (nonnull instancetype)newIcosahedronWithRadius:(float)radius inwardNormals:(BOOL)inwardNormals geometryType:(MDLGeometryType)geometryType allocator:(nullable id<MDLMeshBufferAllocator>)allocator API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
/// Makes a solid of twenty triangles.
+ (nonnull instancetype)newIcosahedronWithRadius:(float)radius inwardNormals:(BOOL)inwardNormals allocator:(nullable id<MDLMeshBufferAllocator>)allocator;
/// Makes a smoother mesh of another.
+ (nullable instancetype)newSubdividedMesh:(nonnull MDLMesh *)mesh submeshIndex:(NSUInteger)submeshIndex subdivisionLevels:(NSUInteger)subdivisionLevels;
@end

/// Light that is worked out beforehand.
@interface MDLMesh(MDLLightBaking)
/// Works out how little light from all around comes to each place, as an image of a size.
- (BOOL)generateAmbientOcclusionTextureWithSize:(vector_int2)textureSize raysPerSample:(NSInteger)raysPerSample attenuationFactor:(float)attenuationFactor objectsToConsider:(nonnull NSArray<MDLObject *> *)objectsToConsider vertexAttributeNamed:(nonnull NSString *)vertexAttributeName materialPropertyNamed:(nonnull NSString *)materialPropertyName;
/// The same, as well as a number from 0 to 1 says.
- (BOOL)generateAmbientOcclusionTextureWithQuality:(float)bakeQuality attenuationFactor:(float)attenuationFactor objectsToConsider:(nonnull NSArray<MDLObject *> *)objectsToConsider vertexAttributeNamed:(nonnull NSString *)vertexAttributeName materialPropertyNamed:(nonnull NSString *)materialPropertyName;
/// The same, for each vertex.
- (BOOL)generateAmbientOcclusionVertexColorsWithRaysPerSample:(NSInteger)raysPerSample attenuationFactor:(float)attenuationFactor objectsToConsider:(nonnull NSArray<MDLObject *> *)objectsToConsider vertexAttributeNamed:(nonnull NSString *)vertexAttributeName;
/// The same for each vertex, as well as a number from 0 to 1 says.
- (BOOL)generateAmbientOcclusionVertexColorsWithQuality:(float)bakeQuality attenuationFactor:(float)attenuationFactor objectsToConsider:(nonnull NSArray<MDLObject *> *)objectsToConsider vertexAttributeNamed:(nonnull NSString *)vertexAttributeName;
/// Works out the light of some lights at each place, as an image of a size.
- (BOOL)generateLightMapTextureWithTextureSize:(vector_int2)textureSize lightsToConsider:(nonnull NSArray<MDLLight *> *)lightsToConsider objectsToConsider:(nonnull NSArray<MDLObject *> *)objectsToConsider vertexAttributeNamed:(nonnull NSString *)vertexAttributeName materialPropertyNamed:(nonnull NSString *)materialPropertyName;
/// The same, as well as a number from 0 to 1 says.
- (BOOL)generateLightMapTextureWithQuality:(float)bakeQuality lightsToConsider:(nonnull NSArray<MDLLight *> *)lightsToConsider objectsToConsider:(nonnull NSArray<MDLObject *> *)objectsToConsider vertexAttributeNamed:(nonnull NSString *)vertexAttributeName materialPropertyNamed:(nonnull NSString *)materialPropertyName;
/// The same, for each vertex.
- (BOOL)generateLightMapVertexColorsWithLightsToConsider:(nonnull NSArray<MDLLight *> *)lightsToConsider objectsToConsider:(nonnull NSArray<MDLObject *> *)objectsToConsider vertexAttributeNamed:(nonnull NSString *)vertexAttributeName;
@end

#ifdef __cplusplus
}
#endif
