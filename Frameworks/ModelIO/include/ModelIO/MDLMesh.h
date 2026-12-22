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

API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLVertexAttributeData : NSObject
@property (retain, nonatomic) MDLMeshBufferMap * _Nonnull map;
@property (nonatomic) void * _Nonnull dataStart;
@property (nonatomic) NSUInteger stride;
@property (nonatomic) MDLVertexFormat format;
@property (nonatomic) NSUInteger bufferSize API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0));
@end

API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLMesh : MDLObject
- (nonnull instancetype)initWithBufferAllocator:(nullable id<MDLMeshBufferAllocator>)bufferAllocator;
- (nonnull instancetype)initWithVertexBuffer:(nonnull id<MDLMeshBuffer>)vertexBuffer vertexCount:(NSUInteger)vertexCount descriptor:(nonnull MDLVertexDescriptor *)descriptor submeshes:(nonnull NSArray<MDLSubmesh *> *)submeshes;
- (nonnull instancetype)initWithVertexBuffers:(nonnull NSArray<id<MDLMeshBuffer>> *)vertexBuffers vertexCount:(NSUInteger)vertexCount descriptor:(nonnull MDLVertexDescriptor *)descriptor submeshes:(nonnull NSArray<MDLSubmesh *> *)submeshes;
- (nullable MDLVertexAttributeData *)vertexAttributeDataForAttributeNamed:(nonnull NSString *)name;
- (nullable MDLVertexAttributeData *)vertexAttributeDataForAttributeNamed:(nonnull NSString *)name asFormat:(MDLVertexFormat)format;
@property (readonly, nonatomic) MDLAxisAlignedBoundingBox boundingBox;
@property (readwrite, copy, nonatomic) MDLVertexDescriptor * _Nonnull vertexDescriptor;
@property (readwrite, nonatomic) NSUInteger vertexCount;
@property (readwrite, retain, nonatomic) NSArray<id<MDLMeshBuffer>> * _Nonnull vertexBuffers;
@property (copy, nonatomic, nullable) NSMutableArray<MDLSubmesh *> *submeshes;
@property (readonly, retain, nonatomic) id<MDLMeshBufferAllocator> _Nonnull allocator;
@end

@interface MDLMesh(Modifiers)
- (void)addAttributeWithName:(nonnull NSString *)name format:(MDLVertexFormat)format;
- (void)addAttributeWithName:(nonnull NSString *)name format:(MDLVertexFormat)format type:(nonnull NSString *)type data:(nonnull NSData *)data stride:(NSInteger)stride;
- (void)addAttributeWithName:(nonnull NSString *)name format:(MDLVertexFormat)format type:(nonnull NSString *)type data:(nonnull NSData *)data stride:(NSInteger)stride time:(NSTimeInterval)time;
- (void)addNormalsWithAttributeNamed:(nullable NSString *)attributeName creaseThreshold:(float)creaseThreshold;
- (void)addTangentBasisForTextureCoordinateAttributeNamed:(nonnull NSString *)textureCoordinateAttributeName tangentAttributeNamed:(nonnull NSString *)tangentAttributeName bitangentAttributeNamed:(nullable NSString *)bitangentAttributeName;
- (void)addTangentBasisForTextureCoordinateAttributeNamed:(nonnull NSString *)textureCoordinateAttributeName normalAttributeNamed:(nonnull NSString *)normalAttributeName tangentAttributeNamed:(nonnull NSString *)tangentAttributeName;
- (void)addOrthTanBasisForTextureCoordinateAttributeNamed:(nonnull NSString *)textureCoordinateAttributeName normalAttributeNamed:(nonnull NSString *)normalAttributeName tangentAttributeNamed:(nonnull NSString *)tangentAttributeName API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
- (void)addUnwrappedTextureCoordinatesForAttributeNamed:(nonnull NSString *)textureCoordinateAttributeName;
- (void)flipTextureCoordinatesInAttributeNamed:(nonnull NSString *)textureCoordinateAttributeName API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
- (void)makeVerticesUnique API_DEPRECATED("No longer supported.", macos(10.11, 10.13));
- (BOOL)makeVerticesUniqueAndReturnError:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
- (void)replaceAttributeNamed:(nonnull NSString *)name withData:(nonnull MDLVertexAttributeData *)newData;
- (void)updateAttributeNamed:(nonnull NSString *)name withData:(nonnull MDLVertexAttributeData *)newData;
- (void)removeAttributeNamed:(nonnull NSString *)name;
@end

@interface MDLMesh(Generators)
- (nonnull instancetype)initBoxWithExtent:(vector_float3)extent segments:(vector_uint3)segments inwardNormals:(BOOL)inwardNormals geometryType:(MDLGeometryType)geometryType allocator:(nullable id<MDLMeshBufferAllocator>)allocator;
- (nonnull instancetype)initSphereWithExtent:(vector_float3)extent segments:(vector_uint2)segments inwardNormals:(BOOL)inwardNormals geometryType:(MDLGeometryType)geometryType allocator:(nullable id<MDLMeshBufferAllocator>)allocator;
- (nonnull instancetype)initHemisphereWithExtent:(vector_float3)extent segments:(vector_uint2)segments inwardNormals:(BOOL)inwardNormals cap:(BOOL)cap geometryType:(MDLGeometryType)geometryType allocator:(nullable id<MDLMeshBufferAllocator>)allocator;
- (nonnull instancetype)initCylinderWithExtent:(vector_float3)extent segments:(vector_uint2)segments inwardNormals:(BOOL)inwardNormals topCap:(BOOL)topCap bottomCap:(BOOL)bottomCap geometryType:(MDLGeometryType)geometryType allocator:(nullable id<MDLMeshBufferAllocator>)allocator;
- (nonnull instancetype)initCapsuleWithExtent:(vector_float3)extent cylinderSegments:(vector_uint2)segments hemisphereSegments:(int)hemisphereSegments inwardNormals:(BOOL)inwardNormals geometryType:(MDLGeometryType)geometryType allocator:(nullable id<MDLMeshBufferAllocator>)allocator;
- (nonnull instancetype)initConeWithExtent:(vector_float3)extent segments:(vector_uint2)segments inwardNormals:(BOOL)inwardNormals cap:(BOOL)cap geometryType:(MDLGeometryType)geometryType allocator:(nullable id<MDLMeshBufferAllocator>)allocator;
- (nonnull instancetype)initPlaneWithExtent:(vector_float3)extent segments:(vector_uint2)segments geometryType:(MDLGeometryType)geometryType allocator:(nullable id<MDLMeshBufferAllocator>)allocator;
- (nonnull instancetype)initIcosahedronWithExtent:(vector_float3)extent inwardNormals:(BOOL)inwardNormals geometryType:(MDLGeometryType)geometryType allocator:(nullable id<MDLMeshBufferAllocator>)allocator;
- (nonnull instancetype)initMeshBySubdividingMesh:(nonnull MDLMesh *)mesh submeshIndex:(int)submeshIndex subdivisionLevels:(unsigned int)subdivisionLevels allocator:(nullable id<MDLMeshBufferAllocator>)allocator;
+ (nonnull instancetype)newBoxWithDimensions:(vector_float3)dimensions segments:(vector_uint3)segments geometryType:(MDLGeometryType)geometryType inwardNormals:(BOOL)inwardNormals allocator:(nullable id<MDLMeshBufferAllocator>)allocator;
+ (nonnull instancetype)newEllipsoidWithRadii:(vector_float3)radii radialSegments:(NSUInteger)radialSegments verticalSegments:(NSUInteger)verticalSegments geometryType:(MDLGeometryType)geometryType inwardNormals:(BOOL)inwardNormals hemisphere:(BOOL)hemisphere allocator:(nullable id<MDLMeshBufferAllocator>)allocator;
+ (nonnull instancetype)newCylinderWithHeight:(float)height radii:(vector_float2)radii radialSegments:(NSUInteger)radialSegments verticalSegments:(NSUInteger)verticalSegments geometryType:(MDLGeometryType)geometryType inwardNormals:(BOOL)inwardNormals allocator:(nullable id<MDLMeshBufferAllocator>)allocator;
+ (nonnull instancetype)newCapsuleWithHeight:(float)height radii:(vector_float2)radii radialSegments:(NSUInteger)radialSegments verticalSegments:(NSUInteger)verticalSegments hemisphereSegments:(NSUInteger)hemisphereSegments geometryType:(MDLGeometryType)geometryType inwardNormals:(BOOL)inwardNormals allocator:(nullable id<MDLMeshBufferAllocator>)allocator API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
+ (nonnull instancetype)newEllipticalConeWithHeight:(float)height radii:(vector_float2)radii radialSegments:(NSUInteger)radialSegments verticalSegments:(NSUInteger)verticalSegments geometryType:(MDLGeometryType)geometryType inwardNormals:(BOOL)inwardNormals allocator:(nullable id<MDLMeshBufferAllocator>)allocator;
+ (nonnull instancetype)newPlaneWithDimensions:(vector_float2)dimensions segments:(vector_uint2)segments geometryType:(MDLGeometryType)geometryType allocator:(nullable id<MDLMeshBufferAllocator>)allocator;
+ (nonnull instancetype)newIcosahedronWithRadius:(float)radius inwardNormals:(BOOL)inwardNormals geometryType:(MDLGeometryType)geometryType allocator:(nullable id<MDLMeshBufferAllocator>)allocator API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
+ (nonnull instancetype)newIcosahedronWithRadius:(float)radius inwardNormals:(BOOL)inwardNormals allocator:(nullable id<MDLMeshBufferAllocator>)allocator;
+ (nullable instancetype)newSubdividedMesh:(nonnull MDLMesh *)mesh submeshIndex:(NSUInteger)submeshIndex subdivisionLevels:(NSUInteger)subdivisionLevels;
@end

@interface MDLMesh(MDLLightBaking)
- (BOOL)generateAmbientOcclusionTextureWithSize:(vector_int2)textureSize raysPerSample:(NSInteger)raysPerSample attenuationFactor:(float)attenuationFactor objectsToConsider:(nonnull NSArray<MDLObject *> *)objectsToConsider vertexAttributeNamed:(nonnull NSString *)vertexAttributeName materialPropertyNamed:(nonnull NSString *)materialPropertyName;
- (BOOL)generateAmbientOcclusionTextureWithQuality:(float)bakeQuality attenuationFactor:(float)attenuationFactor objectsToConsider:(nonnull NSArray<MDLObject *> *)objectsToConsider vertexAttributeNamed:(nonnull NSString *)vertexAttributeName materialPropertyNamed:(nonnull NSString *)materialPropertyName;
- (BOOL)generateAmbientOcclusionVertexColorsWithRaysPerSample:(NSInteger)raysPerSample attenuationFactor:(float)attenuationFactor objectsToConsider:(nonnull NSArray<MDLObject *> *)objectsToConsider vertexAttributeNamed:(nonnull NSString *)vertexAttributeName;
- (BOOL)generateAmbientOcclusionVertexColorsWithQuality:(float)bakeQuality attenuationFactor:(float)attenuationFactor objectsToConsider:(nonnull NSArray<MDLObject *> *)objectsToConsider vertexAttributeNamed:(nonnull NSString *)vertexAttributeName;
- (BOOL)generateLightMapTextureWithTextureSize:(vector_int2)textureSize lightsToConsider:(nonnull NSArray<MDLLight *> *)lightsToConsider objectsToConsider:(nonnull NSArray<MDLObject *> *)objectsToConsider vertexAttributeNamed:(nonnull NSString *)vertexAttributeName materialPropertyNamed:(nonnull NSString *)materialPropertyName;
- (BOOL)generateLightMapTextureWithQuality:(float)bakeQuality lightsToConsider:(nonnull NSArray<MDLLight *> *)lightsToConsider objectsToConsider:(nonnull NSArray<MDLObject *> *)objectsToConsider vertexAttributeNamed:(nonnull NSString *)vertexAttributeName materialPropertyNamed:(nonnull NSString *)materialPropertyName;
- (BOOL)generateLightMapVertexColorsWithLightsToConsider:(nonnull NSArray<MDLLight *> *)lightsToConsider objectsToConsider:(nonnull NSArray<MDLObject *> *)objectsToConsider vertexAttributeNamed:(nonnull NSString *)vertexAttributeName;
@end

#ifdef __cplusplus
}
#endif
