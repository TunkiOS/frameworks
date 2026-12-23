#pragma once
#include <os/availability.h>
#import <ModelIO/MDLTypes.h>
#import <ModelIO/MDLMaterial.h>
#import <ModelIO/MDLMeshBuffer.h>

@class MDLSubmesh;

#ifdef __cplusplus
extern "C" {
#endif

/// What faces are like that aren't only triangles.
API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLSubmeshTopology : NSObject
/// Takes them from a submesh.
- (nonnull instancetype)initWithSubmesh:(nonnull MDLSubmesh *)submesh;
/// How many corners each face has.
@property (retain, nonatomic, nullable) id<MDLMeshBuffer> faceTopology;
/// How many faces there are.
@property (nonatomic) NSUInteger faceCount;
/// Which corners stay sharp when it is made smoother.
@property (retain, nonatomic, nullable) id<MDLMeshBuffer> vertexCreaseIndices;
/// How sharp they are.
@property (retain, nonatomic, nullable) id<MDLMeshBuffer> vertexCreases;
/// How many there are.
@property (nonatomic) NSUInteger vertexCreaseCount;
/// Which edges stay sharp when it is made smoother.
@property (retain, nonatomic, nullable) id<MDLMeshBuffer> edgeCreaseIndices;
/// How sharp they are.
@property (retain, nonatomic, nullable) id<MDLMeshBuffer> edgeCreases;
/// How many there are.
@property (nonatomic) NSUInteger edgeCreaseCount;
/// Which faces are holes.
@property (retain, nonatomic, nullable) id<MDLMeshBuffer> holes;
/// How many there are.
@property (nonatomic) NSUInteger holeCount;
@end

/// Faces of a mesh with one material.
API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLSubmesh : NSObject <MDLNamed>
/// Makes one with a name.
- (nonnull instancetype)initWithName:(nonnull NSString *)name indexBuffer:(nonnull id<MDLMeshBuffer>)indexBuffer indexCount:(NSUInteger)indexCount indexType:(MDLIndexBitDepth)indexType geometryType:(MDLGeometryType)geometryType material:(nullable MDLMaterial *)material;
/// Makes one.
- (nonnull instancetype)initWithIndexBuffer:(nonnull id<MDLMeshBuffer>)indexBuffer indexCount:(NSUInteger)indexCount indexType:(MDLIndexBitDepth)indexType geometryType:(MDLGeometryType)geometryType material:(nullable MDLMaterial *)material;
/// Makes one whose faces aren't only triangles.
- (nonnull instancetype)initWithName:(nonnull NSString *)name indexBuffer:(nonnull id<MDLMeshBuffer>)indexBuffer indexCount:(NSUInteger)indexCount indexType:(MDLIndexBitDepth)indexType geometryType:(MDLGeometryType)geometryType material:(nullable MDLMaterial *)material topology:(nullable MDLSubmeshTopology *)topology;
/// Makes one of another, with other faces.
- (nullable instancetype)initWithMDLSubmesh:(nonnull MDLSubmesh *)submesh indexType:(MDLIndexBitDepth)indexType geometryType:(MDLGeometryType)geometryType;
/// Which vertices make faces.
@property (readonly, retain, nonatomic) id<MDLMeshBuffer> _Nonnull indexBuffer;
/// The same with numbers of another size.
- (nonnull id<MDLMeshBuffer>)indexBufferAsIndexType:(MDLIndexBitDepth)indexType;
/// How many numbers there are.
@property (readonly, nonatomic) NSUInteger indexCount;
/// How large they are.
@property (readonly, nonatomic) MDLIndexBitDepth indexType;
/// What the faces are.
@property (readonly, nonatomic) MDLGeometryType geometryType;
/// What it looks like.
@property (retain, nonatomic, nullable) MDLMaterial *material;
/// What the faces are like, if they aren't only triangles.
@property (retain, nonatomic, nullable) MDLSubmeshTopology *topology;
/// Its name.
@property (copy, nonatomic) NSString * _Nonnull name;
@end

#ifdef __cplusplus
}
#endif
