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

/// What the indices of an element make.
enum SCNGeometryPrimitiveType : NSInteger {
    /// A triangle for each three.
    SCNGeometryPrimitiveTypeTriangles = 0,
    /// A triangle for each one after the first two.
    SCNGeometryPrimitiveTypeTriangleStrip = 1,
    /// A line for each two.
    SCNGeometryPrimitiveTypeLine = 2,
    /// A point for each.
    SCNGeometryPrimitiveTypePoint = 3,
    /// Polygons: first how many corners each has, then the corners.
    SCNGeometryPrimitiveTypePolygon API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0)) = 4
};
/// What a source's values are.
typedef NSString *SCNGeometrySourceSemantic __attribute__((swift_wrapper(struct)));
/// Places.
__attribute__((visibility("default"))) extern const SCNGeometrySourceSemantic _Nonnull SCNGeometrySourceSemanticVertex;
/// The ways the surface faces.
__attribute__((visibility("default"))) extern const SCNGeometrySourceSemantic _Nonnull SCNGeometrySourceSemanticNormal;
/// Colors.
__attribute__((visibility("default"))) extern const SCNGeometrySourceSemantic _Nonnull SCNGeometrySourceSemanticColor;
/// Places in a texture.
__attribute__((visibility("default"))) extern const SCNGeometrySourceSemantic _Nonnull SCNGeometrySourceSemanticTexcoord;
/// The ways a texture goes along the surface.
__attribute__((visibility("default"))) extern const SCNGeometrySourceSemantic _Nonnull SCNGeometrySourceSemanticTangent API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0));
/// How sharp corners stay when subdivided.
__attribute__((visibility("default"))) extern const SCNGeometrySourceSemantic SCNGeometrySourceSemanticVertexCrease API_AVAILABLE(macos(10.10));
/// How sharp edges stay when subdivided.
__attribute__((visibility("default"))) extern const SCNGeometrySourceSemantic SCNGeometrySourceSemanticEdgeCrease API_AVAILABLE(macos(10.10));
/// How much each bone moves a vertex.
__attribute__((visibility("default"))) extern const SCNGeometrySourceSemantic SCNGeometrySourceSemanticBoneWeights API_AVAILABLE(macos(10.10));
/// Which bones move a vertex.
__attribute__((visibility("default"))) extern const SCNGeometrySourceSemantic SCNGeometrySourceSemanticBoneIndices API_AVAILABLE(macos(10.10));

/// A shape and its materials, which any number of nodes can show.
__attribute__((visibility("default")))
@interface SCNGeometry : NSObject <SCNAnimatable, SCNBoundingVolume, SCNShadable, NSCopying, NSSecureCoding>
/// Makes one with nothing in it.
+ (nonnull instancetype)geometry API_AVAILABLE(macos(10.9));
/// A name to find it by.
@property (copy, nonatomic, nullable) NSString *name;
/// Its materials. An element has the one at its own index, starting again after the last.
@property (copy, nonatomic) NSArray<SCNMaterial *> * _Nonnull materials;
/// The first material.
@property (retain, nonatomic, nullable) SCNMaterial *firstMaterial;
/// Puts a material in at an index.
- (void)insertMaterial:(nonnull SCNMaterial *)material atIndex:(NSUInteger)index;
/// Takes the material at an index away.
- (void)removeMaterialAtIndex:(NSUInteger)index;
/// Puts another material at an index.
- (void)replaceMaterialAtIndex:(NSUInteger)index withMaterial:(nonnull SCNMaterial *)material;
/// The first material with a name.
- (nullable SCNMaterial *)materialWithName:(nonnull NSString *)name;
/// Makes one of vertices and what they make.
+ (nonnull instancetype)geometryWithSources:(nonnull NSArray<SCNGeometrySource *> *)sources elements:(nullable NSArray<SCNGeometryElement *> *)elements;
/// Makes one whose sources each have indices of their own.
+ (nonnull instancetype)geometryWithSources:(nonnull NSArray<SCNGeometrySource *> *)sources elements:(nullable NSArray<SCNGeometryElement *> *)elements sourceChannels:(nullable NSArray<NSNumber *> *)sourceChannels API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), watchos(9.0), visionos(1.0));
/// What its vertices are made of.
@property (readonly, nonatomic) NSArray<SCNGeometrySource *> *geometrySources API_AVAILABLE(macos(10.10));
/// The sources of one kind.
- (nonnull NSArray<SCNGeometrySource *> *)geometrySourcesForSemantic:(nonnull SCNGeometrySourceSemantic)semantic;
/// What its vertices make.
@property (readonly, nonatomic) NSArray<SCNGeometryElement *> *geometryElements API_AVAILABLE(macos(10.10));
/// How many elements it has.
@property (readonly, nonatomic) NSInteger geometryElementCount;
/// The element at an index.
- (nonnull SCNGeometryElement *)geometryElementAtIndex:(NSInteger)elementIndex;
/// Which of an element's indices each source goes by.
@property (readonly, nonatomic, nullable) NSArray<NSNumber *> *geometrySourceChannels API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0), visionos(1.0));
/// Simpler shapes for when it is small or far.
@property (copy, nonatomic, nullable) NSArray<SCNLevelOfDetail *> *levelsOfDetail API_AVAILABLE(macos(10.9));
/// How to divide it as it is drawn. It is kept; the shape is drawn as it is.
@property (retain, nonatomic, nullable) SCNGeometryTessellator *tessellator API_AVAILABLE(ios(11.0), macos(10.13), tvos(12.0)) API_UNAVAILABLE(watchos);
/// How many times to divide and smooth it. It is kept; the shape is drawn as it is.
@property (nonatomic) NSUInteger subdivisionLevel API_AVAILABLE(macos(10.10));
/// Whether the subdivision depends on how near it is. It is kept, and changes nothing here.
@property (nonatomic) BOOL wantsAdaptiveSubdivision API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// The edges that stay sharp when it is subdivided.
@property (retain, nonatomic, nullable) SCNGeometryElement *edgeCreasesElement API_AVAILABLE(macos(10.10));
/// How sharp those edges are.
@property (retain, nonatomic, nullable) SCNGeometrySource *edgeCreasesSource API_AVAILABLE(macos(10.10));
@end

/// One value for each vertex of a geometry.
__attribute__((visibility("default")))
@interface SCNGeometrySource : NSObject <NSSecureCoding>
/// Makes one from bytes, saying where each value is.
+ (nonnull instancetype)geometrySourceWithData:(nonnull NSData *)data semantic:(nonnull SCNGeometrySourceSemantic)semantic vectorCount:(NSInteger)vectorCount floatComponents:(BOOL)floatComponents componentsPerVector:(NSInteger)componentsPerVector bytesPerComponent:(NSInteger)bytesPerComponent dataOffset:(NSInteger)offset dataStride:(NSInteger)stride;
/// Makes one of places.
+ (nonnull instancetype)geometrySourceWithVertices:(nonnull const SCNVector3 *)vertices count:(NSInteger)count;
/// Makes one of normals.
+ (nonnull instancetype)geometrySourceWithNormals:(nonnull const SCNVector3 *)normals count:(NSInteger)count;
/// Makes one of places in a texture.
+ (nonnull instancetype)geometrySourceWithTextureCoordinates:(nonnull const CGPoint *)texcoord count:(NSInteger)count;
/// Makes one from a Metal buffer.
+ (nonnull instancetype)geometrySourceWithBuffer:(nonnull id<MTLBuffer>)buffer vertexFormat:(MTLVertexFormat)vertexFormat semantic:(nonnull SCNGeometrySourceSemantic)semantic vertexCount:(NSInteger)vertexCount dataOffset:(NSInteger)offset dataStride:(NSInteger)stride API_AVAILABLE(macos(10.11), ios(9.0));
/// The bytes.
@property (readonly, nonatomic) NSData * _Nonnull data;
/// What the values are.
@property (readonly, nonatomic) SCNGeometrySourceSemantic _Nonnull semantic;
/// How many values there are.
@property (readonly, nonatomic) NSInteger vectorCount;
/// Whether the numbers are floating-point.
@property (readonly, nonatomic) BOOL floatComponents;
/// How many numbers are in a value.
@property (readonly, nonatomic) NSInteger componentsPerVector;
/// How many bytes are in a number.
@property (readonly, nonatomic) NSInteger bytesPerComponent;
/// Where the first value starts.
@property (readonly, nonatomic) NSInteger dataOffset;
/// How many bytes there are from one value to the next.
@property (readonly, nonatomic) NSInteger dataStride;
@end

/// What the vertices of a geometry make, drawn with one material.
__attribute__((visibility("default")))
@interface SCNGeometryElement : NSObject <NSSecureCoding>
/// Makes one from indices, or of the vertices in order when there are none.
+ (nonnull instancetype)geometryElementWithData:(nullable NSData *)data primitiveType:(SCNGeometryPrimitiveType)primitiveType primitiveCount:(NSInteger)primitiveCount bytesPerIndex:(NSInteger)bytesPerIndex;
/// Makes one with several indices for each vertex, side by side or one list after another.
+ (nonnull instancetype)geometryElementWithData:(nullable NSData *)data primitiveType:(SCNGeometryPrimitiveType)primitiveType primitiveCount:(NSInteger)primitiveCount indicesChannelCount:(NSInteger)indicesChannelCount interleavedIndicesChannels:(BOOL)interleavedIndicesChannels bytesPerIndex:(NSInteger)bytesPerIndex API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), watchos(9.0), visionos(1.0));
/// Makes one from indices in a Metal buffer.
+ (nonnull instancetype)geometryElementWithBuffer:(nonnull id<MTLBuffer>)buffer primitiveType:(SCNGeometryPrimitiveType)primitiveType primitiveCount:(NSInteger)primitiveCount bytesPerIndex:(NSInteger)bytesPerIndex API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0), watchos(7.0));
/// Makes one from several indices for each vertex in a Metal buffer.
+ (nonnull instancetype)geometryElementWithBuffer:(nonnull id<MTLBuffer>)buffer primitiveType:(SCNGeometryPrimitiveType)primitiveType primitiveCount:(NSInteger)primitiveCount indicesChannelCount:(NSInteger)indicesChannelCount interleavedIndicesChannels:(BOOL)interleavedIndicesChannels bytesPerIndex:(NSInteger)bytesPerIndex API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), watchos(9.0), visionos(1.0));
/// The indices.
@property (readonly, nonatomic) NSData * _Nonnull data;
/// What the indices make.
@property (readonly, nonatomic) SCNGeometryPrimitiveType primitiveType;
/// How many of them there are.
@property (readonly, nonatomic) NSInteger primitiveCount;
/// Whether a vertex's indices are side by side.
@property (readonly, getter=hasInterleavedIndicesChannels, nonatomic) BOOL interleavedIndicesChannels API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0), visionos(1.0));
/// How many indices a vertex has.
@property (readonly, nonatomic) NSInteger indicesChannelCount API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0), visionos(1.0));
/// How many bytes are in an index.
@property (readonly, nonatomic) NSInteger bytesPerIndex;
/// The part to draw; all of it when the location is NSNotFound.
@property (nonatomic) NSRange primitiveRange API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// How big a point is, in the shape's units.
@property (nonatomic) CGFloat pointSize API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// The smallest a point is drawn, in pixels.
@property (nonatomic) CGFloat minimumPointScreenSpaceRadius API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// The biggest a point is drawn, in pixels.
@property (nonatomic) CGFloat maximumPointScreenSpaceRadius API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@end

enum __attribute__((enum_extensibility(open))) SCNTessellationSmoothingMode : NSInteger;
typedef enum SCNTessellationSmoothingMode SCNTessellationSmoothingMode;

/// How new vertices are placed.
enum API_AVAILABLE(macos(10.13), ios(11.0), tvos(12.0)) API_UNAVAILABLE(watchos) SCNTessellationSmoothingMode : NSInteger {
    /// On the flat triangles.
    SCNTessellationSmoothingModeNone = 0,
    /// On curves through the corners and their normals.
    SCNTessellationSmoothingModePNTriangles,
    /// By projecting onto the corners' planes.
    SCNTessellationSmoothingModePhong
};

/// How to divide a geometry as it is drawn. It is kept; nothing is divided.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13), ios(11.0), tvos(12.0)) API_UNAVAILABLE(watchos)
@interface SCNGeometryTessellator : NSObject <NSCopying, NSSecureCoding>
/// A factor for how finely it is divided.
@property (nonatomic) CGFloat tessellationFactorScale;
/// How the parts are rounded.
@property (nonatomic) MTLTessellationPartitionMode tessellationPartitionMode;
/// Whether nearer parts are divided more.
@property (getter=isAdaptive, nonatomic) BOOL adaptive;
/// Whether the length of an edge is measured on the screen.
@property (getter=isScreenSpace, nonatomic) BOOL screenSpace;
/// How finely edges are divided.
@property (nonatomic) CGFloat edgeTessellationFactor;
/// How finely the insides are divided.
@property (nonatomic) CGFloat insideTessellationFactor;
/// How long an edge may stay.
@property (nonatomic) CGFloat maximumEdgeLength;
/// How new vertices are placed.
@property (nonatomic) SCNTessellationSmoothingMode smoothingMode;
@end

#ifdef __cplusplus
}
#endif
