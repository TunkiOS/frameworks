#pragma once
#include <os/availability.h>
#import <SceneKit/SceneKitTypes.h>
#import <SceneKit/SCNAnimation.h>
#import <SceneKit/SCNBoundingVolume.h>
#import <SceneKit/SCNShadable.h>

@class SCNGeometrySource;
@class SCNGeometryElement;
@class SCNGeometryTessellator;
@class SCNLevelOfDetail;
@protocol MTLBuffer;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) SCNGeometryPrimitiveType : NSInteger;
typedef enum SCNGeometryPrimitiveType SCNGeometryPrimitiveType;

enum SCNGeometryPrimitiveType : NSInteger {
    SCNGeometryPrimitiveTypeTriangles = 0,
    SCNGeometryPrimitiveTypeTriangleStrip = 1,
    SCNGeometryPrimitiveTypeLine = 2,
    SCNGeometryPrimitiveTypePoint = 3,
    SCNGeometryPrimitiveTypePolygon API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0)) = 4
};
typedef NSString *SCNGeometrySourceSemantic __attribute__((swift_wrapper(struct)));
__attribute__((visibility("default"))) extern const SCNGeometrySourceSemantic _Nonnull SCNGeometrySourceSemanticVertex;
__attribute__((visibility("default"))) extern const SCNGeometrySourceSemantic _Nonnull SCNGeometrySourceSemanticNormal;
__attribute__((visibility("default"))) extern const SCNGeometrySourceSemantic _Nonnull SCNGeometrySourceSemanticColor;
__attribute__((visibility("default"))) extern const SCNGeometrySourceSemantic _Nonnull SCNGeometrySourceSemanticTexcoord;
__attribute__((visibility("default"))) extern const SCNGeometrySourceSemantic _Nonnull SCNGeometrySourceSemanticTangent API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0));
__attribute__((visibility("default"))) extern const SCNGeometrySourceSemantic SCNGeometrySourceSemanticVertexCrease API_AVAILABLE(macos(10.10));
__attribute__((visibility("default"))) extern const SCNGeometrySourceSemantic SCNGeometrySourceSemanticEdgeCrease API_AVAILABLE(macos(10.10));
__attribute__((visibility("default"))) extern const SCNGeometrySourceSemantic SCNGeometrySourceSemanticBoneWeights API_AVAILABLE(macos(10.10));
__attribute__((visibility("default"))) extern const SCNGeometrySourceSemantic SCNGeometrySourceSemanticBoneIndices API_AVAILABLE(macos(10.10));

__attribute__((visibility("default")))
@interface SCNGeometry : NSObject <SCNAnimatable, SCNBoundingVolume, SCNShadable, NSCopying, NSSecureCoding>
+ (nonnull instancetype)geometry API_AVAILABLE(macos(10.9));
@property (copy, nonatomic, nullable) NSString *name;
@property (copy, nonatomic) NSArray<SCNMaterial *> * _Nonnull materials;
@property (retain, nonatomic, nullable) SCNMaterial *firstMaterial;
- (void)insertMaterial:(nonnull SCNMaterial *)material atIndex:(NSUInteger)index;
- (void)removeMaterialAtIndex:(NSUInteger)index;
- (void)replaceMaterialAtIndex:(NSUInteger)index withMaterial:(nonnull SCNMaterial *)material;
- (nullable SCNMaterial *)materialWithName:(nonnull NSString *)name;
+ (nonnull instancetype)geometryWithSources:(nonnull NSArray<SCNGeometrySource *> *)sources elements:(nullable NSArray<SCNGeometryElement *> *)elements;
+ (nonnull instancetype)geometryWithSources:(nonnull NSArray<SCNGeometrySource *> *)sources elements:(nullable NSArray<SCNGeometryElement *> *)elements sourceChannels:(nullable NSArray<NSNumber *> *)sourceChannels API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), watchos(9.0), visionos(1.0));
@property (readonly, nonatomic) NSArray<SCNGeometrySource *> *geometrySources API_AVAILABLE(macos(10.10));
- (nonnull NSArray<SCNGeometrySource *> *)geometrySourcesForSemantic:(nonnull SCNGeometrySourceSemantic)semantic;
@property (readonly, nonatomic) NSArray<SCNGeometryElement *> *geometryElements API_AVAILABLE(macos(10.10));
@property (readonly, nonatomic) NSInteger geometryElementCount;
- (nonnull SCNGeometryElement *)geometryElementAtIndex:(NSInteger)elementIndex;
@property (readonly, nonatomic, nullable) NSArray<NSNumber *> *geometrySourceChannels API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0), visionos(1.0));
@property (copy, nonatomic, nullable) NSArray<SCNLevelOfDetail *> *levelsOfDetail API_AVAILABLE(macos(10.9));
@property (retain, nonatomic, nullable) SCNGeometryTessellator *tessellator API_AVAILABLE(ios(11.0), macos(10.13), tvos(12.0)) API_UNAVAILABLE(watchos);
@property (nonatomic) NSUInteger subdivisionLevel API_AVAILABLE(macos(10.10));
@property (nonatomic) BOOL wantsAdaptiveSubdivision API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (retain, nonatomic, nullable) SCNGeometryElement *edgeCreasesElement API_AVAILABLE(macos(10.10));
@property (retain, nonatomic, nullable) SCNGeometrySource *edgeCreasesSource API_AVAILABLE(macos(10.10));
@end

__attribute__((visibility("default")))
@interface SCNGeometrySource : NSObject <NSSecureCoding>
+ (nonnull instancetype)geometrySourceWithData:(nonnull NSData *)data semantic:(nonnull SCNGeometrySourceSemantic)semantic vectorCount:(NSInteger)vectorCount floatComponents:(BOOL)floatComponents componentsPerVector:(NSInteger)componentsPerVector bytesPerComponent:(NSInteger)bytesPerComponent dataOffset:(NSInteger)offset dataStride:(NSInteger)stride;
+ (nonnull instancetype)geometrySourceWithVertices:(nonnull const SCNVector3 *)vertices count:(NSInteger)count;
+ (nonnull instancetype)geometrySourceWithNormals:(nonnull const SCNVector3 *)normals count:(NSInteger)count;
+ (nonnull instancetype)geometrySourceWithTextureCoordinates:(nonnull const CGPoint *)texcoord count:(NSInteger)count;
+ (nonnull instancetype)geometrySourceWithBuffer:(nonnull id<MTLBuffer>)buffer vertexFormat:(MTLVertexFormat)vertexFormat semantic:(nonnull SCNGeometrySourceSemantic)semantic vertexCount:(NSInteger)vertexCount dataOffset:(NSInteger)offset dataStride:(NSInteger)stride API_AVAILABLE(macos(10.11), ios(9.0));
@property (readonly, nonatomic) NSData * _Nonnull data;
@property (readonly, nonatomic) SCNGeometrySourceSemantic _Nonnull semantic;
@property (readonly, nonatomic) NSInteger vectorCount;
@property (readonly, nonatomic) BOOL floatComponents;
@property (readonly, nonatomic) NSInteger componentsPerVector;
@property (readonly, nonatomic) NSInteger bytesPerComponent;
@property (readonly, nonatomic) NSInteger dataOffset;
@property (readonly, nonatomic) NSInteger dataStride;
@end

__attribute__((visibility("default")))
@interface SCNGeometryElement : NSObject <NSSecureCoding>
+ (nonnull instancetype)geometryElementWithData:(nullable NSData *)data primitiveType:(SCNGeometryPrimitiveType)primitiveType primitiveCount:(NSInteger)primitiveCount bytesPerIndex:(NSInteger)bytesPerIndex;
+ (nonnull instancetype)geometryElementWithData:(nullable NSData *)data primitiveType:(SCNGeometryPrimitiveType)primitiveType primitiveCount:(NSInteger)primitiveCount indicesChannelCount:(NSInteger)indicesChannelCount interleavedIndicesChannels:(BOOL)interleavedIndicesChannels bytesPerIndex:(NSInteger)bytesPerIndex API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), watchos(9.0), visionos(1.0));
+ (nonnull instancetype)geometryElementWithBuffer:(nonnull id<MTLBuffer>)buffer primitiveType:(SCNGeometryPrimitiveType)primitiveType primitiveCount:(NSInteger)primitiveCount bytesPerIndex:(NSInteger)bytesPerIndex API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0), watchos(7.0));
+ (nonnull instancetype)geometryElementWithBuffer:(nonnull id<MTLBuffer>)buffer primitiveType:(SCNGeometryPrimitiveType)primitiveType primitiveCount:(NSInteger)primitiveCount indicesChannelCount:(NSInteger)indicesChannelCount interleavedIndicesChannels:(BOOL)interleavedIndicesChannels bytesPerIndex:(NSInteger)bytesPerIndex API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), watchos(9.0), visionos(1.0));
@property (readonly, nonatomic) NSData * _Nonnull data;
@property (readonly, nonatomic) SCNGeometryPrimitiveType primitiveType;
@property (readonly, nonatomic) NSInteger primitiveCount;
@property (readonly, getter=hasInterleavedIndicesChannels, nonatomic) BOOL interleavedIndicesChannels API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0), visionos(1.0));
@property (readonly, nonatomic) NSInteger indicesChannelCount API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0), visionos(1.0));
@property (readonly, nonatomic) NSInteger bytesPerIndex;
@property (nonatomic) NSRange primitiveRange API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (nonatomic) CGFloat pointSize API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (nonatomic) CGFloat minimumPointScreenSpaceRadius API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (nonatomic) CGFloat maximumPointScreenSpaceRadius API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@end

enum __attribute__((enum_extensibility(open))) SCNTessellationSmoothingMode : NSInteger;
typedef enum SCNTessellationSmoothingMode SCNTessellationSmoothingMode;

enum API_AVAILABLE(macos(10.13), ios(11.0), tvos(12.0)) API_UNAVAILABLE(watchos) SCNTessellationSmoothingMode : NSInteger {
    SCNTessellationSmoothingModeNone = 0,
    SCNTessellationSmoothingModePNTriangles,
    SCNTessellationSmoothingModePhong
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13), ios(11.0), tvos(12.0)) API_UNAVAILABLE(watchos)
@interface SCNGeometryTessellator : NSObject <NSCopying, NSSecureCoding>
@property (nonatomic) CGFloat tessellationFactorScale;
@property (nonatomic) MTLTessellationPartitionMode tessellationPartitionMode;
@property (getter=isAdaptive, nonatomic) BOOL adaptive;
@property (getter=isScreenSpace, nonatomic) BOOL screenSpace;
@property (nonatomic) CGFloat edgeTessellationFactor;
@property (nonatomic) CGFloat insideTessellationFactor;
@property (nonatomic) CGFloat maximumEdgeLength;
@property (nonatomic) SCNTessellationSmoothingMode smoothingMode;
@end

#ifdef __cplusplus
}
#endif
