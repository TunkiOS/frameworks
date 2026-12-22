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

API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLAsset : NSObject <NSCopying, NSFastEnumeration>
- (nonnull instancetype)initWithURL:(nonnull NSURL *)URL;
- (nonnull instancetype)initWithURL:(nullable NSURL *)URL vertexDescriptor:(nullable MDLVertexDescriptor *)vertexDescriptor bufferAllocator:(nullable id<MDLMeshBufferAllocator>)bufferAllocator;
- (nonnull instancetype)initWithBufferAllocator:(nullable id<MDLMeshBufferAllocator>)bufferAllocator;
- (nonnull instancetype)initWithURL:(nonnull NSURL *)URL vertexDescriptor:(nullable MDLVertexDescriptor *)vertexDescriptor bufferAllocator:(nullable id<MDLMeshBufferAllocator>)bufferAllocator preserveTopology:(BOOL)preserveTopology error:(NSError * _Nullable * _Nullable)error;
- (BOOL)exportAssetToURL:(nonnull NSURL *)URL NS_SWIFT_UNAVAILABLE("Not available in Swift.");
- (BOOL)exportAssetToURL:(nonnull NSURL *)URL error:(NSError * _Nullable * _Nullable)error;
- (nonnull MDLObject *)objectAtPath:(nonnull NSString *)path API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
+ (BOOL)canImportFileExtension:(nonnull NSString *)extension;
+ (BOOL)canExportFileExtension:(nonnull NSString *)extension;
- (nonnull NSArray<MDLObject *> *)childObjectsOfClass:(nonnull Class)objectClass;
- (void)loadTextures API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
- (MDLAxisAlignedBoundingBox)boundingBoxAtTime:(NSTimeInterval)time;
@property (readonly, nonatomic) MDLAxisAlignedBoundingBox boundingBox;
@property (readwrite, nonatomic) NSTimeInterval frameInterval;
@property (readwrite, nonatomic) NSTimeInterval startTime;
@property (readwrite, nonatomic) NSTimeInterval endTime;
@property (readwrite, nonatomic) vector_float3 upAxis API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0));
@property (readonly, retain, nonatomic, nullable) NSURL *URL;
@property (retain, nonatomic, nullable) id<MDLAssetResolver> resolver API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0));
@property (readonly, retain, nonatomic) id<MDLMeshBufferAllocator> _Nonnull bufferAllocator;
@property (readonly, retain, nonatomic, nullable) MDLVertexDescriptor *vertexDescriptor;
- (void)addObject:(nonnull MDLObject *)object;
- (void)removeObject:(nonnull MDLObject *)object;
@property (readonly, nonatomic) NSUInteger count;
- (nullable MDLObject *)objectAtIndexedSubscript:(NSUInteger)index;
- (nonnull MDLObject *)objectAtIndex:(NSUInteger)index;
@property (retain, nonatomic) id<MDLObjectContainerComponent> _Nonnull masters API_DEPRECATED("No longer supported.", ios(10.0, 15.0), macos(10.12, 12.0), tvos(10.0, 15.0));
@property (retain, nonatomic) id<MDLObjectContainerComponent> _Nonnull originals API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0));
@property (retain, nonatomic) id<MDLObjectContainerComponent> _Nonnull animations API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0));
@end

@protocol MDLLightProbeIrradianceDataSource <NSObject>
@property MDLAxisAlignedBoundingBox boundingBox;
@optional
@property NSUInteger sphericalHarmonicsLevel;
- (nonnull NSData *)sphericalHarmonicsCoefficientsAtPosition:(vector_float3)position;
@end

@interface MDLAsset(MDLLightBaking)
+ (nonnull NSArray<MDLLightProbe *> *)placeLightProbesWithDensity:(float)value heuristic:(MDLProbePlacement)type usingIrradianceDataSource:(nonnull id<MDLLightProbeIrradianceDataSource>)dataSource;
@end

#ifdef __cplusplus
}
#endif
