#pragma once
#include <os/availability.h>
#import <ModelIO/ModelIOExports.h>
#import <ModelIO/MDLAssetResolver.h>
#import <ModelIO/MDLObject.h>
#import <ModelIO/MDLVertexDescriptor.h>
#import <ModelIO/MDLMeshBuffer.h>
#import <ModelIO/MDLAnimation.h>
#import <Foundation/NSURL.h>
#import <simd/simd.h>

@class MDLLightProbe;
@class MDLTexture;

#ifdef __cplusplus
extern "C" {
#endif

/// Everything that is in a file of 3D objects.
API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLAsset : NSObject <NSCopying, NSFastEnumeration>
/// Reads a file.
- (nonnull instancetype)initWithURL:(nonnull NSURL *)URL;
/// Reads a file into vertices and buffers of a kind.
- (nonnull instancetype)initWithURL:(nullable NSURL *)URL vertexDescriptor:(nullable MDLVertexDescriptor *)vertexDescriptor bufferAllocator:(nullable id<MDLMeshBufferAllocator>)bufferAllocator;
/// Makes one with nothing in it.
- (nonnull instancetype)initWithBufferAllocator:(nullable id<MDLMeshBufferAllocator>)bufferAllocator;
/// Reads a file, with or without turning its faces into triangles.
- (nonnull instancetype)initWithURL:(nonnull NSURL *)URL vertexDescriptor:(nullable MDLVertexDescriptor *)vertexDescriptor bufferAllocator:(nullable id<MDLMeshBufferAllocator>)bufferAllocator preserveTopology:(BOOL)preserveTopology error:(NSError * _Nullable * _Nullable)error;
/// Writes a file, and returns whether that worked.
- (BOOL)exportAssetToURL:(nonnull NSURL *)URL NS_SWIFT_UNAVAILABLE("Not available in Swift.");
/// Writes a file, and says why if that failed.
- (BOOL)exportAssetToURL:(nonnull NSURL *)URL error:(NSError * _Nullable * _Nullable)error;
/// The object with a path.
- (nonnull MDLObject *)objectAtPath:(nonnull NSString *)path API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
/// Whether files with an extension can be read.
+ (BOOL)canImportFileExtension:(nonnull NSString *)extension;
/// Whether files with an extension can be written.
+ (BOOL)canExportFileExtension:(nonnull NSString *)extension;
/// All objects of a class.
- (nonnull NSArray<MDLObject *> *)childObjectsOfClass:(nonnull Class)objectClass;
/// Reads the images that its materials name.
- (void)loadTextures API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
/// The smallest box with everything in it, at a time.
- (MDLAxisAlignedBoundingBox)boundingBoxAtTime:(NSTimeInterval)time;
/// The smallest box with everything in it.
@property (readonly, nonatomic) MDLAxisAlignedBoundingBox boundingBox;
/// How many seconds a frame takes.
@property (readwrite, nonatomic) NSTimeInterval frameInterval;
/// When movement starts.
@property (readwrite, nonatomic) NSTimeInterval startTime;
/// When movement ends.
@property (readwrite, nonatomic) NSTimeInterval endTime;
/// Which way is up.
@property (readwrite, nonatomic) vector_float3 upAxis API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0));
/// The file it was read from.
@property (readonly, retain, nonatomic, nullable) NSURL *URL;
/// What finds files that it names.
@property (retain, nonatomic, nullable) id<MDLAssetResolver> resolver API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0));
/// What makes its buffers.
@property (readonly, retain, nonatomic) id<MDLMeshBufferAllocator> _Nonnull bufferAllocator;
/// What the vertices are made of.
@property (readonly, retain, nonatomic, nullable) MDLVertexDescriptor *vertexDescriptor;
/// Adds an object at the top.
- (void)addObject:(nonnull MDLObject *)object;
/// Removes an object from the top.
- (void)removeObject:(nonnull MDLObject *)object;
/// How many objects are at the top.
@property (readonly, nonatomic) NSUInteger count;
/// An object at the top, for subscripts.
- (nullable MDLObject *)objectAtIndexedSubscript:(NSUInteger)index;
/// An object at the top.
- (nonnull MDLObject *)objectAtIndex:(NSUInteger)index;
/// Objects that others are copies of, under an older name.
@property (retain, nonatomic) id<MDLObjectContainerComponent> _Nonnull masters API_DEPRECATED("No longer supported.", ios(10.0, 15.0), macos(10.12, 12.0), tvos(10.0, 15.0));
/// Objects that others are copies of.
@property (retain, nonatomic) id<MDLObjectContainerComponent> _Nonnull originals API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0));
/// What moves its skeletons.
@property (retain, nonatomic) id<MDLObjectContainerComponent> _Nonnull animations API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0));
@end

/// Tells how much light there is in a space.
@protocol MDLLightProbeIrradianceDataSource <NSObject>
/// The smallest box with everything in it.
@property MDLAxisAlignedBoundingBox boundingBox;
@optional
/// How many levels of spherical harmonics describe the light.
@property NSUInteger sphericalHarmonicsLevel;
/// The light at a place.
- (nonnull NSData *)sphericalHarmonicsCoefficientsAtPosition:(vector_float3)position;
@end

/// Light that is worked out beforehand.
@interface MDLAsset(MDLLightBaking)
/// Makes probes in a space, more or fewer.
+ (nonnull NSArray<MDLLightProbe *> *)placeLightProbesWithDensity:(float)value heuristic:(MDLProbePlacement)type usingIrradianceDataSource:(nonnull id<MDLLightProbeIrradianceDataSource>)dataSource;
@end

#ifdef __cplusplus
}
#endif
