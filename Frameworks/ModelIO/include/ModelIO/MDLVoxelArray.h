#pragma once
#include <os/availability.h>
#import <ModelIO/MDLTypes.h>
#import <ModelIO/MDLMeshBuffer.h>
#import <ModelIO/MDLObject.h>
#import <simd/simd.h>

@class MDLAsset;
@class MDLMesh;
typedef vector_int4 MDLVoxelIndex;

typedef struct {
    MDLVoxelIndex minimumExtent;
    MDLVoxelIndex maximumExtent;
} MDLVoxelIndexExtent;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLVoxelArray : MDLObject
- (nonnull instancetype)initWithAsset:(nonnull MDLAsset *)asset divisions:(int)divisions patchRadius:(float)patchRadius;
- (nonnull instancetype)initWithData:(nonnull NSData *)voxelData boundingBox:(MDLAxisAlignedBoundingBox)boundingBox voxelExtent:(float)voxelExtent;
- (nonnull instancetype)initWithAsset:(nonnull MDLAsset *)asset divisions:(int)divisions interiorShells:(int)interiorShells exteriorShells:(int)exteriorShells patchRadius:(float)patchRadius API_DEPRECATED("No longer supported.", macos(10.11, 10.12));
- (nonnull instancetype)initWithAsset:(nonnull MDLAsset *)asset divisions:(int)divisions interiorNBWidth:(float)interiorNBWidth exteriorNBWidth:(float)exteriorNBWidth patchRadius:(float)patchRadius API_DEPRECATED("No longer supported.", macos(10.11, 10.12));
@property (readonly, nonatomic) NSUInteger count;
@property (readonly, nonatomic) MDLVoxelIndexExtent voxelIndexExtent;
- (BOOL)voxelExistsAtIndex:(MDLVoxelIndex)index allowAnyX:(BOOL)allowAnyX allowAnyY:(BOOL)allowAnyY allowAnyZ:(BOOL)allowAnyZ allowAnyShell:(BOOL)allowAnyShell;
- (nullable NSData *)voxelsWithinExtent:(MDLVoxelIndexExtent)extent;
- (nullable NSData *)voxelIndices;
- (void)setVoxelAtIndex:(MDLVoxelIndex)index;
- (void)setVoxelsForMesh:(nonnull MDLMesh *)mesh divisions:(int)divisions patchRadius:(float)patchRadius;
- (void)setVoxelsForMesh:(nonnull MDLMesh *)mesh divisions:(int)divisions interiorShells:(int)interiorShells exteriorShells:(int)exteriorShells patchRadius:(float)patchRadius API_DEPRECATED("No longer supported.", macos(10.11, 10.12));
- (void)setVoxelsForMesh:(nonnull MDLMesh *)mesh divisions:(int)divisions interiorNBWidth:(float)interiorNBWidth exteriorNBWidth:(float)exteriorNBWidth patchRadius:(float)patchRadius API_DEPRECATED("No longer supported.", macos(10.11, 10.12));
- (void)unionWithVoxels:(nonnull MDLVoxelArray *)voxels;
- (void)intersectWithVoxels:(nonnull MDLVoxelArray *)voxels;
- (void)differenceWithVoxels:(nonnull MDLVoxelArray *)voxels;
@property (readonly, nonatomic) MDLAxisAlignedBoundingBox boundingBox;
- (MDLVoxelIndex)indexOfSpatialLocation:(vector_float3)location;
- (vector_float3)spatialLocationOfIndex:(MDLVoxelIndex)index;
- (MDLAxisAlignedBoundingBox)voxelBoundingBoxAtIndex:(MDLVoxelIndex)index;
- (void)convertToSignedShellField;
@property (readonly, nonatomic) BOOL isValidSignedShellField;
@property (nonatomic) float shellFieldInteriorThickness;
@property (nonatomic) float shellFieldExteriorThickness;
- (nullable MDLMesh *)coarseMesh;
- (nullable MDLMesh *)coarseMeshUsingAllocator:(nullable id<MDLMeshBufferAllocator>)allocator;
- (nullable MDLMesh *)meshUsingAllocator:(nullable id<MDLMeshBufferAllocator>)allocator;
@end

#ifdef __cplusplus
}
#endif
