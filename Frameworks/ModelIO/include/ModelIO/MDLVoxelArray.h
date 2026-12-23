#pragma once
#include <os/availability.h>
#import <ModelIO/MDLTypes.h>
#import <ModelIO/MDLMeshBuffer.h>
#import <ModelIO/MDLObject.h>
#import <simd/simd.h>

@class MDLAsset;
@class MDLMesh;
/// Which voxel is meant, by x, y, z and its shell.
typedef vector_int4 MDLVoxelIndex;

/// A box of voxels.
typedef struct {
    /// The lowest.
    MDLVoxelIndex minimumExtent;
    /// The highest.
    MDLVoxelIndex maximumExtent;
} MDLVoxelIndexExtent;

#ifdef __cplusplus
extern "C" {
#endif

/// Small cubes that fill a space.
API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLVoxelArray : MDLObject
/// Makes them of the surfaces in an asset.
- (nonnull instancetype)initWithAsset:(nonnull MDLAsset *)asset divisions:(int)divisions patchRadius:(float)patchRadius;
/// Makes them of data that was kept.
- (nonnull instancetype)initWithData:(nonnull NSData *)voxelData boundingBox:(MDLAxisAlignedBoundingBox)boundingBox voxelExtent:(float)voxelExtent;
/// Makes them of the surfaces in an asset, with some layers inside and outside.
- (nonnull instancetype)initWithAsset:(nonnull MDLAsset *)asset divisions:(int)divisions interiorShells:(int)interiorShells exteriorShells:(int)exteriorShells patchRadius:(float)patchRadius API_DEPRECATED("No longer supported.", macos(10.11, 10.12));
/// Makes them of the surfaces in an asset, with layers inside and outside of some thickness.
- (nonnull instancetype)initWithAsset:(nonnull MDLAsset *)asset divisions:(int)divisions interiorNBWidth:(float)interiorNBWidth exteriorNBWidth:(float)exteriorNBWidth patchRadius:(float)patchRadius API_DEPRECATED("No longer supported.", macos(10.11, 10.12));
/// How many there are.
@property (readonly, nonatomic) NSUInteger count;
/// The box of all of them.
@property (readonly, nonatomic) MDLVoxelIndexExtent voxelIndexExtent;
/// Whether there is one at an index, some of whose parts may not count.
- (BOOL)voxelExistsAtIndex:(MDLVoxelIndex)index allowAnyX:(BOOL)allowAnyX allowAnyY:(BOOL)allowAnyY allowAnyZ:(BOOL)allowAnyZ allowAnyShell:(BOOL)allowAnyShell;
/// Those in a box, as data of their indices.
- (nullable NSData *)voxelsWithinExtent:(MDLVoxelIndexExtent)extent;
/// All of them, as data of their indices.
- (nullable NSData *)voxelIndices;
/// Adds one.
- (void)setVoxelAtIndex:(MDLVoxelIndex)index;
/// Adds those of a mesh's surface.
- (void)setVoxelsForMesh:(nonnull MDLMesh *)mesh divisions:(int)divisions patchRadius:(float)patchRadius;
/// Adds those of a mesh's surface, with some layers inside and outside.
- (void)setVoxelsForMesh:(nonnull MDLMesh *)mesh divisions:(int)divisions interiorShells:(int)interiorShells exteriorShells:(int)exteriorShells patchRadius:(float)patchRadius API_DEPRECATED("No longer supported.", macos(10.11, 10.12));
/// Adds those of a mesh's surface, with layers inside and outside of some thickness.
- (void)setVoxelsForMesh:(nonnull MDLMesh *)mesh divisions:(int)divisions interiorNBWidth:(float)interiorNBWidth exteriorNBWidth:(float)exteriorNBWidth patchRadius:(float)patchRadius API_DEPRECATED("No longer supported.", macos(10.11, 10.12));
/// Adds those of another.
- (void)unionWithVoxels:(nonnull MDLVoxelArray *)voxels;
/// Keeps only those that another has too.
- (void)intersectWithVoxels:(nonnull MDLVoxelArray *)voxels;
/// Removes those that another has.
- (void)differenceWithVoxels:(nonnull MDLVoxelArray *)voxels;
/// The smallest box with everything in it.
@property (readonly, nonatomic) MDLAxisAlignedBoundingBox boundingBox;
/// The index of a place.
- (MDLVoxelIndex)indexOfSpatialLocation:(vector_float3)location;
/// The place of an index.
- (vector_float3)spatialLocationOfIndex:(MDLVoxelIndex)index;
/// The box of the one at an index.
- (MDLAxisAlignedBoundingBox)voxelBoundingBoxAtIndex:(MDLVoxelIndex)index;
/// Works out for each how far from the surface it is, and on which side.
- (void)convertToSignedShellField;
/// Whether that is known.
@property (readonly, nonatomic) BOOL isValidSignedShellField;
/// How thick the layers inside are.
@property (nonatomic) float shellFieldInteriorThickness;
/// How thick the layers outside are.
@property (nonatomic) float shellFieldExteriorThickness;
/// Makes a mesh of the cubes.
- (nullable MDLMesh *)coarseMesh;
/// Makes a mesh of the cubes, in buffers of a kind.
- (nullable MDLMesh *)coarseMeshUsingAllocator:(nullable id<MDLMeshBufferAllocator>)allocator;
/// Makes a smooth mesh, in buffers of a kind.
- (nullable MDLMesh *)meshUsingAllocator:(nullable id<MDLMeshBufferAllocator>)allocator;
@end

#ifdef __cplusplus
}
#endif
