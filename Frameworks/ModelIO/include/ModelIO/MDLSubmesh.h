#pragma once
#include <os/availability.h>
#import <ModelIO/MDLTypes.h>
#import <ModelIO/MDLMaterial.h>
#import <ModelIO/MDLMeshBuffer.h>

@class MDLSubmesh;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLSubmeshTopology : NSObject
- (nonnull instancetype)initWithSubmesh:(nonnull MDLSubmesh *)submesh;
@property (retain, nonatomic, nullable) id<MDLMeshBuffer> faceTopology;
@property (nonatomic) NSUInteger faceCount;
@property (retain, nonatomic, nullable) id<MDLMeshBuffer> vertexCreaseIndices;
@property (retain, nonatomic, nullable) id<MDLMeshBuffer> vertexCreases;
@property (nonatomic) NSUInteger vertexCreaseCount;
@property (retain, nonatomic, nullable) id<MDLMeshBuffer> edgeCreaseIndices;
@property (retain, nonatomic, nullable) id<MDLMeshBuffer> edgeCreases;
@property (nonatomic) NSUInteger edgeCreaseCount;
@property (retain, nonatomic, nullable) id<MDLMeshBuffer> holes;
@property (nonatomic) NSUInteger holeCount;
@end

API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLSubmesh : NSObject <MDLNamed>
- (nonnull instancetype)initWithName:(nonnull NSString *)name indexBuffer:(nonnull id<MDLMeshBuffer>)indexBuffer indexCount:(NSUInteger)indexCount indexType:(MDLIndexBitDepth)indexType geometryType:(MDLGeometryType)geometryType material:(nullable MDLMaterial *)material;
- (nonnull instancetype)initWithIndexBuffer:(nonnull id<MDLMeshBuffer>)indexBuffer indexCount:(NSUInteger)indexCount indexType:(MDLIndexBitDepth)indexType geometryType:(MDLGeometryType)geometryType material:(nullable MDLMaterial *)material;
- (nonnull instancetype)initWithName:(nonnull NSString *)name indexBuffer:(nonnull id<MDLMeshBuffer>)indexBuffer indexCount:(NSUInteger)indexCount indexType:(MDLIndexBitDepth)indexType geometryType:(MDLGeometryType)geometryType material:(nullable MDLMaterial *)material topology:(nullable MDLSubmeshTopology *)topology;
- (nullable instancetype)initWithMDLSubmesh:(nonnull MDLSubmesh *)submesh indexType:(MDLIndexBitDepth)indexType geometryType:(MDLGeometryType)geometryType;
@property (readonly, retain, nonatomic) id<MDLMeshBuffer> _Nonnull indexBuffer;
- (nonnull id<MDLMeshBuffer>)indexBufferAsIndexType:(MDLIndexBitDepth)indexType;
@property (readonly, nonatomic) NSUInteger indexCount;
@property (readonly, nonatomic) MDLIndexBitDepth indexType;
@property (readonly, nonatomic) MDLGeometryType geometryType;
@property (retain, nonatomic, nullable) MDLMaterial *material;
@property (retain, nonatomic, nullable) MDLSubmeshTopology *topology;
@property (copy, nonatomic) NSString * _Nonnull name;
@end

#ifdef __cplusplus
}
#endif
