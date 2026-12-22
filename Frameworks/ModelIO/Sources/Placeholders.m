// Placeholder bodies for what ModelIO declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <ModelIO/ModelIO.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "ModelIO: %s is not implemented\n", name);
    abort();
}


@implementation MDLAnimatedMatrix4x4
- (void)setFloat4x4:(matrix_float4x4)value atTime:(NSTimeInterval)time { Stop(__func__); }
- (void)setDouble4x4:(matrix_double4x4)value atTime:(NSTimeInterval)time { Stop(__func__); }
- (matrix_float4x4)float4x4AtTime:(NSTimeInterval)time { Stop(__func__); }
- (matrix_double4x4)double4x4AtTime:(NSTimeInterval)time { Stop(__func__); }
- (void)resetWithFloat4x4Array:(nonnull const matrix_float4x4 *)valuesArray atTimes:(nonnull const NSTimeInterval *)timesArray count:(NSUInteger)count { Stop(__func__); }
- (void)resetWithDouble4x4Array:(nonnull const matrix_double4x4 *)valuesArray atTimes:(nonnull const NSTimeInterval *)timesArray count:(NSUInteger)count { Stop(__func__); }
- (NSUInteger)getFloat4x4Array:(nonnull matrix_float4x4 *)valuesArray maxCount:(NSUInteger)maxCount { Stop(__func__); }
- (NSUInteger)getDouble4x4Array:(nonnull matrix_double4x4 *)valuesArray maxCount:(NSUInteger)maxCount { Stop(__func__); }
@end

@implementation MDLAnimatedQuaternion
- (void)setFloatQuaternion:(simd_quatf)value atTime:(NSTimeInterval)time { Stop(__func__); }
- (void)setDoubleQuaternion:(simd_quatd)value atTime:(NSTimeInterval)time { Stop(__func__); }
- (simd_quatf)floatQuaternionAtTime:(NSTimeInterval)time { Stop(__func__); }
- (simd_quatd)doubleQuaternionAtTime:(NSTimeInterval)time { Stop(__func__); }
- (void)resetWithFloatQuaternionArray:(nonnull const simd_quatf *)valuesArray atTimes:(nonnull const NSTimeInterval *)timesArray count:(NSUInteger)count { Stop(__func__); }
- (void)resetWithDoubleQuaternionArray:(nonnull const simd_quatd *)valuesArray atTimes:(nonnull const NSTimeInterval *)timesArray count:(NSUInteger)count { Stop(__func__); }
- (NSUInteger)getFloatQuaternionArray:(nonnull simd_quatf *)valuesArray maxCount:(NSUInteger)maxCount { Stop(__func__); }
- (NSUInteger)getDoubleQuaternionArray:(nonnull simd_quatd *)valuesArray maxCount:(NSUInteger)maxCount { Stop(__func__); }
@end

@implementation MDLAnimatedQuaternionArray
- (NSUInteger)elementCount { Stop(__func__); }
- (nonnull id)initWithElementCount:(NSUInteger)arrayElementCount { Stop(__func__); }
- (void)setFloatQuaternionArray:(nonnull const simd_quatf *)array count:(NSUInteger)count atTime:(NSTimeInterval)time { Stop(__func__); }
- (void)setDoubleQuaternionArray:(nonnull const simd_quatd *)array count:(NSUInteger)count atTime:(NSTimeInterval)time { Stop(__func__); }
- (NSUInteger)getFloatQuaternionArray:(nonnull simd_quatf *)array maxCount:(NSUInteger)maxCount atTime:(NSTimeInterval)time { Stop(__func__); }
- (NSUInteger)getDoubleQuaternionArray:(nonnull simd_quatd *)array maxCount:(NSUInteger)maxCount atTime:(NSTimeInterval)time { Stop(__func__); }
- (void)resetWithFloatQuaternionArray:(nonnull const simd_quatf *)valuesArray count:(NSUInteger)valuesCount atTimes:(nonnull const NSTimeInterval *)timesArray count:(NSUInteger)timesCount { Stop(__func__); }
- (void)resetWithDoubleQuaternionArray:(nonnull const simd_quatd *)valuesArray count:(NSUInteger)valuesCount atTimes:(nonnull const NSTimeInterval *)timesArray count:(NSUInteger)timesCount { Stop(__func__); }
- (NSUInteger)getFloatQuaternionArray:(nonnull simd_quatf *)valuesArray maxCount:(NSUInteger)maxCount { Stop(__func__); }
- (NSUInteger)getDoubleQuaternionArray:(nonnull simd_quatd *)valuesArray maxCount:(NSUInteger)maxCount { Stop(__func__); }
@end

@implementation MDLAnimatedScalar
- (void)setFloat:(float)value atTime:(NSTimeInterval)time { Stop(__func__); }
- (void)setDouble:(double)value atTime:(NSTimeInterval)time { Stop(__func__); }
- (float)floatAtTime:(NSTimeInterval)time { Stop(__func__); }
- (double)doubleAtTime:(NSTimeInterval)time { Stop(__func__); }
- (void)resetWithFloatArray:(nonnull const float *)valuesArray atTimes:(nonnull const NSTimeInterval *)timesArray count:(NSUInteger)count { Stop(__func__); }
- (void)resetWithDoubleArray:(nonnull const double *)valuesArray atTimes:(nonnull const NSTimeInterval *)timesArray count:(NSUInteger)count { Stop(__func__); }
- (NSUInteger)getFloatArray:(nonnull float *)valuesArray maxCount:(NSUInteger)maxCount { Stop(__func__); }
- (NSUInteger)getDoubleArray:(nonnull double *)valuesArray maxCount:(NSUInteger)maxCount { Stop(__func__); }
@end

@implementation MDLAnimatedScalarArray
- (NSUInteger)elementCount { Stop(__func__); }
- (nonnull id)initWithElementCount:(NSUInteger)arrayElementCount { Stop(__func__); }
- (void)setFloatArray:(nonnull const float *)array count:(NSUInteger)count atTime:(NSTimeInterval)time { Stop(__func__); }
- (void)setDoubleArray:(nonnull const double *)array count:(NSUInteger)count atTime:(NSTimeInterval)time { Stop(__func__); }
- (NSUInteger)getFloatArray:(nonnull float *)array maxCount:(NSUInteger)maxCount atTime:(NSTimeInterval)time { Stop(__func__); }
- (NSUInteger)getDoubleArray:(nonnull double *)array maxCount:(NSUInteger)maxCount atTime:(NSTimeInterval)time { Stop(__func__); }
- (void)resetWithFloatArray:(nonnull const float *)valuesArray count:(NSUInteger)valuesCount atTimes:(nonnull const NSTimeInterval *)timesArray count:(NSUInteger)timesCount { Stop(__func__); }
- (void)resetWithDoubleArray:(nonnull const double *)valuesArray count:(NSUInteger)valuesCount atTimes:(nonnull const NSTimeInterval *)timesArray count:(NSUInteger)timesCount { Stop(__func__); }
- (NSUInteger)getFloatArray:(nonnull float *)valuesArray maxCount:(NSUInteger)maxCount { Stop(__func__); }
- (NSUInteger)getDoubleArray:(nonnull double *)valuesArray maxCount:(NSUInteger)maxCount { Stop(__func__); }
@end

@implementation MDLAnimatedValue
- (BOOL)isAnimated { Stop(__func__); }
- (MDLDataPrecision)precision { Stop(__func__); }
- (NSUInteger)timeSampleCount { Stop(__func__); }
- (NSTimeInterval)minimumTime { Stop(__func__); }
- (NSTimeInterval)maximumTime { Stop(__func__); }
- (MDLAnimatedValueInterpolation)interpolation { Stop(__func__); }
- (void)setInterpolation:(MDLAnimatedValueInterpolation)value { Stop(__func__); }
- (NSArray<NSNumber *> *)keyTimes { Stop(__func__); }
- (void)clear { Stop(__func__); }
- (NSUInteger)getTimes:(nonnull NSTimeInterval *)timesArray maxCount:(NSUInteger)maxCount { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MDLAnimatedVector2
- (void)setFloat2:(vector_float2)value atTime:(NSTimeInterval)time { Stop(__func__); }
- (void)setDouble2:(vector_double2)value atTime:(NSTimeInterval)time { Stop(__func__); }
- (vector_float2)float2AtTime:(NSTimeInterval)time { Stop(__func__); }
- (vector_double2)double2AtTime:(NSTimeInterval)time { Stop(__func__); }
- (void)resetWithFloat2Array:(nonnull const vector_float2 *)valuesArray atTimes:(nonnull const NSTimeInterval *)timesArray count:(NSUInteger)count { Stop(__func__); }
- (void)resetWithDouble2Array:(nonnull const vector_double2 *)valuesArray atTimes:(nonnull const NSTimeInterval *)timesArray count:(NSUInteger)count { Stop(__func__); }
- (NSUInteger)getFloat2Array:(nonnull vector_float2 *)valuesArray maxCount:(NSUInteger)maxCount { Stop(__func__); }
- (NSUInteger)getDouble2Array:(nonnull vector_double2 *)valuesArray maxCount:(NSUInteger)maxCount { Stop(__func__); }
@end

@implementation MDLAnimatedVector3
- (void)setFloat3:(vector_float3)value atTime:(NSTimeInterval)time { Stop(__func__); }
- (void)setDouble3:(vector_double3)value atTime:(NSTimeInterval)time { Stop(__func__); }
- (vector_float3)float3AtTime:(NSTimeInterval)time { Stop(__func__); }
- (vector_double3)double3AtTime:(NSTimeInterval)time { Stop(__func__); }
- (void)resetWithFloat3Array:(nonnull const vector_float3 *)valuesArray atTimes:(nonnull const NSTimeInterval *)timesArray count:(NSUInteger)count { Stop(__func__); }
- (void)resetWithDouble3Array:(nonnull const vector_double3 *)valuesArray atTimes:(nonnull const NSTimeInterval *)timesArray count:(NSUInteger)count { Stop(__func__); }
- (NSUInteger)getFloat3Array:(nonnull vector_float3 *)valuesArray maxCount:(NSUInteger)maxCount { Stop(__func__); }
- (NSUInteger)getDouble3Array:(nonnull vector_double3 *)valuesArray maxCount:(NSUInteger)maxCount { Stop(__func__); }
@end

@implementation MDLAnimatedVector3Array
- (NSUInteger)elementCount { Stop(__func__); }
- (nonnull id)initWithElementCount:(NSUInteger)arrayElementCount { Stop(__func__); }
- (void)setFloat3Array:(nonnull const vector_float3 *)array count:(NSUInteger)count atTime:(NSTimeInterval)time { Stop(__func__); }
- (void)setDouble3Array:(nonnull const vector_double3 *)array count:(NSUInteger)count atTime:(NSTimeInterval)time { Stop(__func__); }
- (NSUInteger)getFloat3Array:(nonnull vector_float3 *)array maxCount:(NSUInteger)maxCount atTime:(NSTimeInterval)time { Stop(__func__); }
- (NSUInteger)getDouble3Array:(nonnull vector_double3 *)array maxCount:(NSUInteger)maxCount atTime:(NSTimeInterval)time { Stop(__func__); }
- (void)resetWithFloat3Array:(nonnull const vector_float3 *)valuesArray count:(NSUInteger)valuesCount atTimes:(nonnull const NSTimeInterval *)timesArray count:(NSUInteger)timesCount { Stop(__func__); }
- (void)resetWithDouble3Array:(nonnull const vector_double3 *)valuesArray count:(NSUInteger)valuesCount atTimes:(nonnull const NSTimeInterval *)timesArray count:(NSUInteger)timesCount { Stop(__func__); }
- (NSUInteger)getFloat3Array:(nonnull vector_float3 *)valuesArray maxCount:(NSUInteger)maxCount { Stop(__func__); }
- (NSUInteger)getDouble3Array:(nonnull vector_double3 *)valuesArray maxCount:(NSUInteger)maxCount { Stop(__func__); }
@end

@implementation MDLAnimatedVector4
- (void)setFloat4:(vector_float4)value atTime:(NSTimeInterval)time { Stop(__func__); }
- (void)setDouble4:(vector_double4)value atTime:(NSTimeInterval)time { Stop(__func__); }
- (vector_float4)float4AtTime:(NSTimeInterval)time { Stop(__func__); }
- (vector_double4)double4AtTime:(NSTimeInterval)time { Stop(__func__); }
- (void)resetWithFloat4Array:(nonnull const vector_float4 *)valuesArray atTimes:(nonnull const NSTimeInterval *)timesArray count:(NSUInteger)count { Stop(__func__); }
- (void)resetWithDouble4Array:(nonnull const vector_double4 *)valuesArray atTimes:(nonnull const NSTimeInterval *)timesArray count:(NSUInteger)count { Stop(__func__); }
- (NSUInteger)getFloat4Array:(nonnull vector_float4 *)valuesArray maxCount:(NSUInteger)maxCount { Stop(__func__); }
- (NSUInteger)getDouble4Array:(nonnull vector_double4 *)valuesArray maxCount:(NSUInteger)maxCount { Stop(__func__); }
@end

@implementation MDLAnimationBindComponent
- (MDLSkeleton *)skeleton { Stop(__func__); }
- (void)setSkeleton:(MDLSkeleton *)value { Stop(__func__); }
- (id<MDLJointAnimation>)jointAnimation { Stop(__func__); }
- (void)setJointAnimation:(id<MDLJointAnimation>)value { Stop(__func__); }
- (NSArray<NSString *> *)jointPaths { Stop(__func__); }
- (void)setJointPaths:(NSArray<NSString *> *)value { Stop(__func__); }
- (matrix_double4x4)geometryBindTransform { Stop(__func__); }
- (void)setGeometryBindTransform:(matrix_double4x4)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MDLAreaLight
- (float)areaRadius { Stop(__func__); }
- (void)setAreaRadius:(float)value { Stop(__func__); }
- (vector_float2)superEllipticPower { Stop(__func__); }
- (void)setSuperEllipticPower:(vector_float2)value { Stop(__func__); }
- (float)aspect { Stop(__func__); }
- (void)setAspect:(float)value { Stop(__func__); }
@end

@implementation MDLAsset
- (nonnull instancetype)initWithURL:(nonnull NSURL *)URL { Stop(__func__); }
- (nonnull instancetype)initWithURL:(nullable NSURL *)URL vertexDescriptor:(nullable MDLVertexDescriptor *)vertexDescriptor bufferAllocator:(nullable id<MDLMeshBufferAllocator>)bufferAllocator { Stop(__func__); }
- (nonnull instancetype)initWithBufferAllocator:(nullable id<MDLMeshBufferAllocator>)bufferAllocator { Stop(__func__); }
- (nonnull instancetype)initWithURL:(nonnull NSURL *)URL vertexDescriptor:(nullable MDLVertexDescriptor *)vertexDescriptor bufferAllocator:(nullable id<MDLMeshBufferAllocator>)bufferAllocator preserveTopology:(BOOL)preserveTopology error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)exportAssetToURL:(nonnull NSURL *)URL { Stop(__func__); }
- (BOOL)exportAssetToURL:(nonnull NSURL *)URL error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nonnull MDLObject *)objectAtPath:(nonnull NSString *)path { Stop(__func__); }
+ (BOOL)canImportFileExtension:(nonnull NSString *)extension { Stop(__func__); }
+ (BOOL)canExportFileExtension:(nonnull NSString *)extension { Stop(__func__); }
- (nonnull NSArray<MDLObject *> *)childObjectsOfClass:(nonnull Class)objectClass { Stop(__func__); }
- (void)loadTextures { Stop(__func__); }
- (MDLAxisAlignedBoundingBox)boundingBoxAtTime:(NSTimeInterval)time { Stop(__func__); }
- (MDLAxisAlignedBoundingBox)boundingBox { Stop(__func__); }
- (NSTimeInterval)frameInterval { Stop(__func__); }
- (void)setFrameInterval:(NSTimeInterval)value { Stop(__func__); }
- (NSTimeInterval)startTime { Stop(__func__); }
- (void)setStartTime:(NSTimeInterval)value { Stop(__func__); }
- (NSTimeInterval)endTime { Stop(__func__); }
- (void)setEndTime:(NSTimeInterval)value { Stop(__func__); }
- (vector_float3)upAxis { Stop(__func__); }
- (void)setUpAxis:(vector_float3)value { Stop(__func__); }
- (NSURL *)URL { Stop(__func__); }
- (id<MDLAssetResolver>)resolver { Stop(__func__); }
- (void)setResolver:(id<MDLAssetResolver>)value { Stop(__func__); }
- (id<MDLMeshBufferAllocator>)bufferAllocator { Stop(__func__); }
- (MDLVertexDescriptor *)vertexDescriptor { Stop(__func__); }
- (void)addObject:(nonnull MDLObject *)object { Stop(__func__); }
- (void)removeObject:(nonnull MDLObject *)object { Stop(__func__); }
- (NSUInteger)count { Stop(__func__); }
- (nullable MDLObject *)objectAtIndexedSubscript:(NSUInteger)index { Stop(__func__); }
- (nonnull MDLObject *)objectAtIndex:(NSUInteger)index { Stop(__func__); }
- (id<MDLObjectContainerComponent>)masters { Stop(__func__); }
- (void)setMasters:(id<MDLObjectContainerComponent>)value { Stop(__func__); }
- (id<MDLObjectContainerComponent>)originals { Stop(__func__); }
- (void)setOriginals:(id<MDLObjectContainerComponent>)value { Stop(__func__); }
- (id<MDLObjectContainerComponent>)animations { Stop(__func__); }
- (void)setAnimations:(id<MDLObjectContainerComponent>)value { Stop(__func__); }
+ (nonnull NSArray<MDLLightProbe *> *)placeLightProbesWithDensity:(float)value heuristic:(MDLProbePlacement)type usingIrradianceDataSource:(nonnull id<MDLLightProbeIrradianceDataSource>)dataSource { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (NSUInteger)countByEnumeratingWithState:(nonnull NSFastEnumerationState *)state objects:(__unsafe_unretained id _Nullable * _Nonnull)buffer count:(NSUInteger)len { Stop(__func__); }
@end

@implementation MDLBundleAssetResolver
- (nonnull instancetype)initWithBundle:(nonnull NSString *)path { Stop(__func__); }
- (NSString *)path { Stop(__func__); }
- (void)setPath:(NSString *)value { Stop(__func__); }
- (BOOL)canResolveAssetNamed:(nonnull NSString *)name { Stop(__func__); }
- (nonnull NSURL *)resolveAssetNamed:(nonnull NSString *)name { Stop(__func__); }
@end

@implementation MDLCamera
- (matrix_float4x4)projectionMatrix { Stop(__func__); }
- (MDLCameraProjection)projection { Stop(__func__); }
- (void)setProjection:(MDLCameraProjection)value { Stop(__func__); }
- (void)frameBoundingBox:(MDLAxisAlignedBoundingBox)boundingBox setNearAndFar:(BOOL)setNearAndFar { Stop(__func__); }
- (void)lookAt:(vector_float3)focusPosition { Stop(__func__); }
- (void)lookAt:(vector_float3)focusPosition from:(vector_float3)cameraPosition { Stop(__func__); }
- (vector_float3)rayTo:(vector_int2)pixel forViewPort:(vector_int2)size { Stop(__func__); }
- (float)nearVisibilityDistance { Stop(__func__); }
- (void)setNearVisibilityDistance:(float)value { Stop(__func__); }
- (float)farVisibilityDistance { Stop(__func__); }
- (void)setFarVisibilityDistance:(float)value { Stop(__func__); }
- (float)worldToMetersConversionScale { Stop(__func__); }
- (void)setWorldToMetersConversionScale:(float)value { Stop(__func__); }
- (float)barrelDistortion { Stop(__func__); }
- (void)setBarrelDistortion:(float)value { Stop(__func__); }
- (float)fisheyeDistortion { Stop(__func__); }
- (void)setFisheyeDistortion:(float)value { Stop(__func__); }
- (float)opticalVignetting { Stop(__func__); }
- (void)setOpticalVignetting:(float)value { Stop(__func__); }
- (float)chromaticAberration { Stop(__func__); }
- (void)setChromaticAberration:(float)value { Stop(__func__); }
- (float)focalLength { Stop(__func__); }
- (void)setFocalLength:(float)value { Stop(__func__); }
- (float)focusDistance { Stop(__func__); }
- (void)setFocusDistance:(float)value { Stop(__func__); }
- (float)fieldOfView { Stop(__func__); }
- (void)setFieldOfView:(float)value { Stop(__func__); }
- (float)fStop { Stop(__func__); }
- (void)setFStop:(float)value { Stop(__func__); }
- (NSUInteger)apertureBladeCount { Stop(__func__); }
- (void)setApertureBladeCount:(NSUInteger)value { Stop(__func__); }
- (float)maximumCircleOfConfusion { Stop(__func__); }
- (void)setMaximumCircleOfConfusion:(float)value { Stop(__func__); }
- (nonnull MDLTexture *)bokehKernelWithSize:(vector_int2)size { Stop(__func__); }
- (NSTimeInterval)shutterOpenInterval { Stop(__func__); }
- (void)setShutterOpenInterval:(NSTimeInterval)value { Stop(__func__); }
- (float)sensorVerticalAperture { Stop(__func__); }
- (void)setSensorVerticalAperture:(float)value { Stop(__func__); }
- (float)sensorAspect { Stop(__func__); }
- (void)setSensorAspect:(float)value { Stop(__func__); }
- (vector_float2)sensorEnlargement { Stop(__func__); }
- (void)setSensorEnlargement:(vector_float2)value { Stop(__func__); }
- (vector_float2)sensorShift { Stop(__func__); }
- (void)setSensorShift:(vector_float2)value { Stop(__func__); }
- (vector_float3)flash { Stop(__func__); }
- (void)setFlash:(vector_float3)value { Stop(__func__); }
- (vector_float2)exposureCompression { Stop(__func__); }
- (void)setExposureCompression:(vector_float2)value { Stop(__func__); }
- (vector_float3)exposure { Stop(__func__); }
- (void)setExposure:(vector_float3)value { Stop(__func__); }
@end

@implementation MDLCheckerboardTexture
- (nonnull instancetype)initWithDivisions:(float)divisions name:(nullable NSString *)name dimensions:(vector_int2)dimensions channelCount:(int)channelCount channelEncoding:(MDLTextureChannelEncoding)channelEncoding color1:(nonnull CGColorRef)color1 color2:(nonnull CGColorRef)color2 { Stop(__func__); }
- (float)divisions { Stop(__func__); }
- (void)setDivisions:(float)value { Stop(__func__); }
- (CGColorRef)color1 { Stop(__func__); }
- (void)setColor1:(CGColorRef)value { Stop(__func__); }
- (CGColorRef)color2 { Stop(__func__); }
- (void)setColor2:(CGColorRef)value { Stop(__func__); }
@end

@implementation MDLColorSwatchTexture
- (nonnull instancetype)initWithColorTemperatureGradientFrom:(float)colorTemperature1 toColorTemperature:(float)colorTemperature2 name:(nullable NSString *)name textureDimensions:(vector_int2)textureDimensions { Stop(__func__); }
- (nonnull instancetype)initWithColorGradientFrom:(nonnull CGColorRef)color1 toColor:(nonnull CGColorRef)color2 name:(nullable NSString *)name textureDimensions:(vector_int2)textureDimensions { Stop(__func__); }
@end

@implementation MDLLight
- (nonnull CGColorRef)irradianceAtPoint:(vector_float3)point { Stop(__func__); }
- (nonnull CGColorRef)irradianceAtPoint:(vector_float3)point colorSpace:(nonnull CGColorSpaceRef)colorSpace { Stop(__func__); }
- (MDLLightType)lightType { Stop(__func__); }
- (void)setLightType:(MDLLightType)value { Stop(__func__); }
- (NSString *)colorSpace { Stop(__func__); }
- (void)setColorSpace:(NSString *)value { Stop(__func__); }
@end

@implementation MDLLightProbe
- (nonnull instancetype)initWithReflectiveTexture:(nullable MDLTexture *)reflectiveTexture irradianceTexture:(nullable MDLTexture *)irradianceTexture { Stop(__func__); }
- (void)generateSphericalHarmonicsFromIrradiance:(NSUInteger)sphericalHarmonicsLevel { Stop(__func__); }
- (MDLTexture *)reflectiveTexture { Stop(__func__); }
- (MDLTexture *)irradianceTexture { Stop(__func__); }
- (NSUInteger)sphericalHarmonicsLevel { Stop(__func__); }
- (NSData *)sphericalHarmonicsCoefficients { Stop(__func__); }
+ (nullable MDLLightProbe *)lightProbeWithTextureSize:(NSInteger)textureSize forLocation:(nonnull MDLTransform *)transform lightsToConsider:(nonnull NSArray<MDLLight *> *)lightsToConsider objectsToConsider:(nonnull NSArray<MDLObject *> *)objectsToConsider reflectiveCubemap:(nullable MDLTexture *)reflectiveCubemap irradianceCubemap:(nullable MDLTexture *)irradianceCubemap { Stop(__func__); }
@end

@implementation MDLMaterial
- (nonnull instancetype)initWithName:(nonnull NSString *)name scatteringFunction:(nonnull MDLScatteringFunction *)scatteringFunction { Stop(__func__); }
- (void)setProperty:(nonnull MDLMaterialProperty *)property { Stop(__func__); }
- (void)removeProperty:(nonnull MDLMaterialProperty *)property { Stop(__func__); }
- (nullable MDLMaterialProperty *)propertyNamed:(nonnull NSString *)name { Stop(__func__); }
- (nullable MDLMaterialProperty *)propertyWithSemantic:(MDLMaterialSemantic)semantic { Stop(__func__); }
- (nonnull NSArray<MDLMaterialProperty *> *)propertiesWithSemantic:(MDLMaterialSemantic)semantic { Stop(__func__); }
- (void)removeAllProperties { Stop(__func__); }
- (void)resolveTexturesWithResolver:(nonnull id<MDLAssetResolver>)resolver { Stop(__func__); }
- (void)loadTexturesUsingResolver:(nonnull id<MDLAssetResolver>)resolver { Stop(__func__); }
- (MDLScatteringFunction *)scatteringFunction { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (void)setName:(NSString *)value { Stop(__func__); }
- (MDLMaterial *)baseMaterial { Stop(__func__); }
- (void)setBaseMaterial:(MDLMaterial *)value { Stop(__func__); }
- (nullable MDLMaterialProperty *)objectAtIndexedSubscript:(NSUInteger)idx { Stop(__func__); }
- (nullable MDLMaterialProperty *)objectForKeyedSubscript:(nonnull NSString *)name { Stop(__func__); }
- (NSUInteger)count { Stop(__func__); }
- (MDLMaterialFace)materialFace { Stop(__func__); }
- (void)setMaterialFace:(MDLMaterialFace)value { Stop(__func__); }
- (NSUInteger)countByEnumeratingWithState:(nonnull NSFastEnumerationState *)state objects:(__unsafe_unretained id _Nullable * _Nonnull)buffer count:(NSUInteger)len { Stop(__func__); }
@end

@implementation MDLMaterialProperty
- (nonnull instancetype)initWithName:(nonnull NSString *)name semantic:(MDLMaterialSemantic)semantic { Stop(__func__); }
- (nonnull instancetype)initWithName:(nonnull NSString *)name semantic:(MDLMaterialSemantic)semantic float:(float)value { Stop(__func__); }
- (nonnull instancetype)initWithName:(nonnull NSString *)name semantic:(MDLMaterialSemantic)semantic float2:(vector_float2)value { Stop(__func__); }
- (nonnull instancetype)initWithName:(nonnull NSString *)name semantic:(MDLMaterialSemantic)semantic float3:(vector_float3)value { Stop(__func__); }
- (nonnull instancetype)initWithName:(nonnull NSString *)name semantic:(MDLMaterialSemantic)semantic float4:(vector_float4)value { Stop(__func__); }
- (nonnull instancetype)initWithName:(nonnull NSString *)name semantic:(MDLMaterialSemantic)semantic matrix4x4:(matrix_float4x4)value { Stop(__func__); }
- (nonnull instancetype)initWithName:(nonnull NSString *)name semantic:(MDLMaterialSemantic)semantic URL:(nullable NSURL *)URL { Stop(__func__); }
- (nonnull instancetype)initWithName:(nonnull NSString *)name semantic:(MDLMaterialSemantic)semantic string:(nullable NSString *)string { Stop(__func__); }
- (nonnull instancetype)initWithName:(nonnull NSString *)name semantic:(MDLMaterialSemantic)semantic textureSampler:(nullable MDLTextureSampler *)textureSampler { Stop(__func__); }
- (nonnull instancetype)initWithName:(nonnull NSString *)name semantic:(MDLMaterialSemantic)semantic color:(nonnull CGColorRef)color { Stop(__func__); }
- (void)setProperties:(nonnull MDLMaterialProperty *)property { Stop(__func__); }
- (MDLMaterialSemantic)semantic { Stop(__func__); }
- (void)setSemantic:(MDLMaterialSemantic)value { Stop(__func__); }
- (MDLMaterialPropertyType)type { Stop(__func__); }
- (void)setType:(MDLMaterialPropertyType)value { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (void)setName:(NSString *)value { Stop(__func__); }
- (NSString *)stringValue { Stop(__func__); }
- (void)setStringValue:(NSString *)value { Stop(__func__); }
- (NSURL *)URLValue { Stop(__func__); }
- (void)setURLValue:(NSURL *)value { Stop(__func__); }
- (MDLTextureSampler *)textureSamplerValue { Stop(__func__); }
- (void)setTextureSamplerValue:(MDLTextureSampler *)value { Stop(__func__); }
- (CGColorRef)color { Stop(__func__); }
- (void)setColor:(CGColorRef)value { Stop(__func__); }
- (float)floatValue { Stop(__func__); }
- (void)setFloatValue:(float)value { Stop(__func__); }
- (vector_float2)float2Value { Stop(__func__); }
- (void)setFloat2Value:(vector_float2)value { Stop(__func__); }
- (vector_float3)float3Value { Stop(__func__); }
- (void)setFloat3Value:(vector_float3)value { Stop(__func__); }
- (vector_float4)float4Value { Stop(__func__); }
- (void)setFloat4Value:(vector_float4)value { Stop(__func__); }
- (matrix_float4x4)matrix4x4 { Stop(__func__); }
- (void)setMatrix4x4:(matrix_float4x4)value { Stop(__func__); }
- (float)luminance { Stop(__func__); }
- (void)setLuminance:(float)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MDLMaterialPropertyConnection
- (nonnull instancetype)initWithOutput:(nonnull MDLMaterialProperty *)output input:(nonnull MDLMaterialProperty *)input { Stop(__func__); }
- (MDLMaterialProperty *)output { Stop(__func__); }
- (MDLMaterialProperty *)input { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (void)setName:(NSString *)value { Stop(__func__); }
@end

@implementation MDLMaterialPropertyGraph
- (nonnull instancetype)initWithNodes:(nonnull NSArray<MDLMaterialPropertyNode *> *)nodes connections:(nonnull NSArray<MDLMaterialPropertyConnection *> *)connections { Stop(__func__); }
- (void)evaluate { Stop(__func__); }
- (NSArray<MDLMaterialPropertyNode *> *)nodes { Stop(__func__); }
- (NSArray<MDLMaterialPropertyConnection *> *)connections { Stop(__func__); }
@end

@implementation MDLMaterialPropertyNode
- (nonnull instancetype)initWithInputs:(nonnull NSArray<MDLMaterialProperty *> *)inputs outputs:(nonnull NSArray<MDLMaterialProperty *> *)outputs evaluationFunction:(nonnull void (^)(MDLMaterialPropertyNode * _Nonnull))function { Stop(__func__); }
- (void (^)(MDLMaterialPropertyNode * _Nonnull))evaluationFunction { Stop(__func__); }
- (void)setEvaluationFunction:(void (^)(MDLMaterialPropertyNode * _Nonnull))value { Stop(__func__); }
- (NSArray<MDLMaterialProperty *> *)inputs { Stop(__func__); }
- (NSArray<MDLMaterialProperty *> *)outputs { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (void)setName:(NSString *)value { Stop(__func__); }
@end

@implementation MDLMatrix4x4Array
- (NSUInteger)elementCount { Stop(__func__); }
- (MDLDataPrecision)precision { Stop(__func__); }
- (void)clear { Stop(__func__); }
- (nonnull instancetype)initWithElementCount:(NSUInteger)arrayElementCount { Stop(__func__); }
- (void)setFloat4x4Array:(nonnull const matrix_float4x4 *)valuesArray count:(NSUInteger)count { Stop(__func__); }
- (void)setDouble4x4Array:(nonnull const matrix_double4x4 *)valuesArray count:(NSUInteger)count { Stop(__func__); }
- (NSUInteger)getFloat4x4Array:(nonnull matrix_float4x4 *)valuesArray maxCount:(NSUInteger)maxCount { Stop(__func__); }
- (NSUInteger)getDouble4x4Array:(nonnull matrix_double4x4 *)valuesArray maxCount:(NSUInteger)maxCount { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MDLMesh
- (nonnull instancetype)initWithBufferAllocator:(nullable id<MDLMeshBufferAllocator>)bufferAllocator { Stop(__func__); }
- (nonnull instancetype)initWithVertexBuffer:(nonnull id<MDLMeshBuffer>)vertexBuffer vertexCount:(NSUInteger)vertexCount descriptor:(nonnull MDLVertexDescriptor *)descriptor submeshes:(nonnull NSArray<MDLSubmesh *> *)submeshes { Stop(__func__); }
- (nonnull instancetype)initWithVertexBuffers:(nonnull NSArray<id<MDLMeshBuffer>> *)vertexBuffers vertexCount:(NSUInteger)vertexCount descriptor:(nonnull MDLVertexDescriptor *)descriptor submeshes:(nonnull NSArray<MDLSubmesh *> *)submeshes { Stop(__func__); }
- (nullable MDLVertexAttributeData *)vertexAttributeDataForAttributeNamed:(nonnull NSString *)name { Stop(__func__); }
- (nullable MDLVertexAttributeData *)vertexAttributeDataForAttributeNamed:(nonnull NSString *)name asFormat:(MDLVertexFormat)format { Stop(__func__); }
- (MDLAxisAlignedBoundingBox)boundingBox { Stop(__func__); }
- (MDLVertexDescriptor *)vertexDescriptor { Stop(__func__); }
- (void)setVertexDescriptor:(MDLVertexDescriptor *)value { Stop(__func__); }
- (NSUInteger)vertexCount { Stop(__func__); }
- (void)setVertexCount:(NSUInteger)value { Stop(__func__); }
- (NSArray<id<MDLMeshBuffer>> *)vertexBuffers { Stop(__func__); }
- (void)setVertexBuffers:(NSArray<id<MDLMeshBuffer>> *)value { Stop(__func__); }
- (NSMutableArray<MDLSubmesh *> *)submeshes { Stop(__func__); }
- (void)setSubmeshes:(NSMutableArray<MDLSubmesh *> *)value { Stop(__func__); }
- (id<MDLMeshBufferAllocator>)allocator { Stop(__func__); }
- (void)addAttributeWithName:(nonnull NSString *)name format:(MDLVertexFormat)format { Stop(__func__); }
- (void)addAttributeWithName:(nonnull NSString *)name format:(MDLVertexFormat)format type:(nonnull NSString *)type data:(nonnull NSData *)data stride:(NSInteger)stride { Stop(__func__); }
- (void)addAttributeWithName:(nonnull NSString *)name format:(MDLVertexFormat)format type:(nonnull NSString *)type data:(nonnull NSData *)data stride:(NSInteger)stride time:(NSTimeInterval)time { Stop(__func__); }
- (void)addNormalsWithAttributeNamed:(nullable NSString *)attributeName creaseThreshold:(float)creaseThreshold { Stop(__func__); }
- (void)addTangentBasisForTextureCoordinateAttributeNamed:(nonnull NSString *)textureCoordinateAttributeName tangentAttributeNamed:(nonnull NSString *)tangentAttributeName bitangentAttributeNamed:(nullable NSString *)bitangentAttributeName { Stop(__func__); }
- (void)addTangentBasisForTextureCoordinateAttributeNamed:(nonnull NSString *)textureCoordinateAttributeName normalAttributeNamed:(nonnull NSString *)normalAttributeName tangentAttributeNamed:(nonnull NSString *)tangentAttributeName { Stop(__func__); }
- (void)addOrthTanBasisForTextureCoordinateAttributeNamed:(nonnull NSString *)textureCoordinateAttributeName normalAttributeNamed:(nonnull NSString *)normalAttributeName tangentAttributeNamed:(nonnull NSString *)tangentAttributeName { Stop(__func__); }
- (void)addUnwrappedTextureCoordinatesForAttributeNamed:(nonnull NSString *)textureCoordinateAttributeName { Stop(__func__); }
- (void)flipTextureCoordinatesInAttributeNamed:(nonnull NSString *)textureCoordinateAttributeName { Stop(__func__); }
- (void)makeVerticesUnique { Stop(__func__); }
- (BOOL)makeVerticesUniqueAndReturnError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (void)replaceAttributeNamed:(nonnull NSString *)name withData:(nonnull MDLVertexAttributeData *)newData { Stop(__func__); }
- (void)updateAttributeNamed:(nonnull NSString *)name withData:(nonnull MDLVertexAttributeData *)newData { Stop(__func__); }
- (void)removeAttributeNamed:(nonnull NSString *)name { Stop(__func__); }
- (nonnull instancetype)initBoxWithExtent:(vector_float3)extent segments:(vector_uint3)segments inwardNormals:(BOOL)inwardNormals geometryType:(MDLGeometryType)geometryType allocator:(nullable id<MDLMeshBufferAllocator>)allocator { Stop(__func__); }
- (nonnull instancetype)initSphereWithExtent:(vector_float3)extent segments:(vector_uint2)segments inwardNormals:(BOOL)inwardNormals geometryType:(MDLGeometryType)geometryType allocator:(nullable id<MDLMeshBufferAllocator>)allocator { Stop(__func__); }
- (nonnull instancetype)initHemisphereWithExtent:(vector_float3)extent segments:(vector_uint2)segments inwardNormals:(BOOL)inwardNormals cap:(BOOL)cap geometryType:(MDLGeometryType)geometryType allocator:(nullable id<MDLMeshBufferAllocator>)allocator { Stop(__func__); }
- (nonnull instancetype)initCylinderWithExtent:(vector_float3)extent segments:(vector_uint2)segments inwardNormals:(BOOL)inwardNormals topCap:(BOOL)topCap bottomCap:(BOOL)bottomCap geometryType:(MDLGeometryType)geometryType allocator:(nullable id<MDLMeshBufferAllocator>)allocator { Stop(__func__); }
- (nonnull instancetype)initCapsuleWithExtent:(vector_float3)extent cylinderSegments:(vector_uint2)segments hemisphereSegments:(int)hemisphereSegments inwardNormals:(BOOL)inwardNormals geometryType:(MDLGeometryType)geometryType allocator:(nullable id<MDLMeshBufferAllocator>)allocator { Stop(__func__); }
- (nonnull instancetype)initConeWithExtent:(vector_float3)extent segments:(vector_uint2)segments inwardNormals:(BOOL)inwardNormals cap:(BOOL)cap geometryType:(MDLGeometryType)geometryType allocator:(nullable id<MDLMeshBufferAllocator>)allocator { Stop(__func__); }
- (nonnull instancetype)initPlaneWithExtent:(vector_float3)extent segments:(vector_uint2)segments geometryType:(MDLGeometryType)geometryType allocator:(nullable id<MDLMeshBufferAllocator>)allocator { Stop(__func__); }
- (nonnull instancetype)initIcosahedronWithExtent:(vector_float3)extent inwardNormals:(BOOL)inwardNormals geometryType:(MDLGeometryType)geometryType allocator:(nullable id<MDLMeshBufferAllocator>)allocator { Stop(__func__); }
- (nonnull instancetype)initMeshBySubdividingMesh:(nonnull MDLMesh *)mesh submeshIndex:(int)submeshIndex subdivisionLevels:(unsigned int)subdivisionLevels allocator:(nullable id<MDLMeshBufferAllocator>)allocator { Stop(__func__); }
+ (nonnull instancetype)newBoxWithDimensions:(vector_float3)dimensions segments:(vector_uint3)segments geometryType:(MDLGeometryType)geometryType inwardNormals:(BOOL)inwardNormals allocator:(nullable id<MDLMeshBufferAllocator>)allocator { Stop(__func__); }
+ (nonnull instancetype)newEllipsoidWithRadii:(vector_float3)radii radialSegments:(NSUInteger)radialSegments verticalSegments:(NSUInteger)verticalSegments geometryType:(MDLGeometryType)geometryType inwardNormals:(BOOL)inwardNormals hemisphere:(BOOL)hemisphere allocator:(nullable id<MDLMeshBufferAllocator>)allocator { Stop(__func__); }
+ (nonnull instancetype)newCylinderWithHeight:(float)height radii:(vector_float2)radii radialSegments:(NSUInteger)radialSegments verticalSegments:(NSUInteger)verticalSegments geometryType:(MDLGeometryType)geometryType inwardNormals:(BOOL)inwardNormals allocator:(nullable id<MDLMeshBufferAllocator>)allocator { Stop(__func__); }
+ (nonnull instancetype)newCapsuleWithHeight:(float)height radii:(vector_float2)radii radialSegments:(NSUInteger)radialSegments verticalSegments:(NSUInteger)verticalSegments hemisphereSegments:(NSUInteger)hemisphereSegments geometryType:(MDLGeometryType)geometryType inwardNormals:(BOOL)inwardNormals allocator:(nullable id<MDLMeshBufferAllocator>)allocator { Stop(__func__); }
+ (nonnull instancetype)newEllipticalConeWithHeight:(float)height radii:(vector_float2)radii radialSegments:(NSUInteger)radialSegments verticalSegments:(NSUInteger)verticalSegments geometryType:(MDLGeometryType)geometryType inwardNormals:(BOOL)inwardNormals allocator:(nullable id<MDLMeshBufferAllocator>)allocator { Stop(__func__); }
+ (nonnull instancetype)newPlaneWithDimensions:(vector_float2)dimensions segments:(vector_uint2)segments geometryType:(MDLGeometryType)geometryType allocator:(nullable id<MDLMeshBufferAllocator>)allocator { Stop(__func__); }
+ (nonnull instancetype)newIcosahedronWithRadius:(float)radius inwardNormals:(BOOL)inwardNormals geometryType:(MDLGeometryType)geometryType allocator:(nullable id<MDLMeshBufferAllocator>)allocator { Stop(__func__); }
+ (nonnull instancetype)newIcosahedronWithRadius:(float)radius inwardNormals:(BOOL)inwardNormals allocator:(nullable id<MDLMeshBufferAllocator>)allocator { Stop(__func__); }
+ (nullable instancetype)newSubdividedMesh:(nonnull MDLMesh *)mesh submeshIndex:(NSUInteger)submeshIndex subdivisionLevels:(NSUInteger)subdivisionLevels { Stop(__func__); }
- (BOOL)generateAmbientOcclusionTextureWithSize:(vector_int2)textureSize raysPerSample:(NSInteger)raysPerSample attenuationFactor:(float)attenuationFactor objectsToConsider:(nonnull NSArray<MDLObject *> *)objectsToConsider vertexAttributeNamed:(nonnull NSString *)vertexAttributeName materialPropertyNamed:(nonnull NSString *)materialPropertyName { Stop(__func__); }
- (BOOL)generateAmbientOcclusionTextureWithQuality:(float)bakeQuality attenuationFactor:(float)attenuationFactor objectsToConsider:(nonnull NSArray<MDLObject *> *)objectsToConsider vertexAttributeNamed:(nonnull NSString *)vertexAttributeName materialPropertyNamed:(nonnull NSString *)materialPropertyName { Stop(__func__); }
- (BOOL)generateAmbientOcclusionVertexColorsWithRaysPerSample:(NSInteger)raysPerSample attenuationFactor:(float)attenuationFactor objectsToConsider:(nonnull NSArray<MDLObject *> *)objectsToConsider vertexAttributeNamed:(nonnull NSString *)vertexAttributeName { Stop(__func__); }
- (BOOL)generateAmbientOcclusionVertexColorsWithQuality:(float)bakeQuality attenuationFactor:(float)attenuationFactor objectsToConsider:(nonnull NSArray<MDLObject *> *)objectsToConsider vertexAttributeNamed:(nonnull NSString *)vertexAttributeName { Stop(__func__); }
- (BOOL)generateLightMapTextureWithTextureSize:(vector_int2)textureSize lightsToConsider:(nonnull NSArray<MDLLight *> *)lightsToConsider objectsToConsider:(nonnull NSArray<MDLObject *> *)objectsToConsider vertexAttributeNamed:(nonnull NSString *)vertexAttributeName materialPropertyNamed:(nonnull NSString *)materialPropertyName { Stop(__func__); }
- (BOOL)generateLightMapTextureWithQuality:(float)bakeQuality lightsToConsider:(nonnull NSArray<MDLLight *> *)lightsToConsider objectsToConsider:(nonnull NSArray<MDLObject *> *)objectsToConsider vertexAttributeNamed:(nonnull NSString *)vertexAttributeName materialPropertyNamed:(nonnull NSString *)materialPropertyName { Stop(__func__); }
- (BOOL)generateLightMapVertexColorsWithLightsToConsider:(nonnull NSArray<MDLLight *> *)lightsToConsider objectsToConsider:(nonnull NSArray<MDLObject *> *)objectsToConsider vertexAttributeNamed:(nonnull NSString *)vertexAttributeName { Stop(__func__); }
@end

@implementation MDLMeshBufferData
- (nonnull instancetype)initWithType:(MDLMeshBufferType)type length:(NSUInteger)length { Stop(__func__); }
- (nonnull instancetype)initWithType:(MDLMeshBufferType)type data:(nullable NSData *)data { Stop(__func__); }
- (NSData *)data { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)fillData:(nonnull NSData *)data offset:(NSUInteger)offset { Stop(__func__); }
- (nonnull MDLMeshBufferMap *)map { Stop(__func__); }
- (NSUInteger)length { Stop(__func__); }
- (id<MDLMeshBufferAllocator>)allocator { Stop(__func__); }
- (id<MDLMeshBufferZone>)zone { Stop(__func__); }
- (MDLMeshBufferType)type { Stop(__func__); }
@end

@implementation MDLMeshBufferDataAllocator
- (nonnull id<MDLMeshBufferZone>)newZone:(NSUInteger)capacity { Stop(__func__); }
- (nonnull id<MDLMeshBufferZone>)newZoneForBuffersWithSize:(nonnull NSArray<NSNumber *> *)sizes andType:(nonnull NSArray<NSNumber *> *)types { Stop(__func__); }
- (nonnull id<MDLMeshBuffer>)newBuffer:(NSUInteger)length type:(MDLMeshBufferType)type { Stop(__func__); }
- (nonnull id<MDLMeshBuffer>)newBufferWithData:(nonnull NSData *)data type:(MDLMeshBufferType)type { Stop(__func__); }
- (nullable id<MDLMeshBuffer>)newBufferFromZone:(nullable id<MDLMeshBufferZone>)zone length:(NSUInteger)length type:(MDLMeshBufferType)type { Stop(__func__); }
- (nullable id<MDLMeshBuffer>)newBufferFromZone:(nullable id<MDLMeshBufferZone>)zone data:(nonnull NSData *)data type:(MDLMeshBufferType)type { Stop(__func__); }
@end

@implementation MDLMeshBufferMap
- (nonnull instancetype)initWithBytes:(nonnull void *)bytes deallocator:(nullable void (^)(void))deallocator { Stop(__func__); }
- (void *)bytes { Stop(__func__); }
@end

@implementation MDLMeshBufferZoneDefault
- (NSUInteger)capacity { Stop(__func__); }
- (id<MDLMeshBufferAllocator>)allocator { Stop(__func__); }
@end

@implementation MDLNoiseTexture
- (nonnull instancetype)initVectorNoiseWithSmoothness:(float)smoothness name:(nullable NSString *)name textureDimensions:(vector_int2)textureDimensions channelEncoding:(MDLTextureChannelEncoding)channelEncoding { Stop(__func__); }
- (nonnull instancetype)initScalarNoiseWithSmoothness:(float)smoothness name:(nullable NSString *)name textureDimensions:(vector_int2)textureDimensions channelCount:(int)channelCount channelEncoding:(MDLTextureChannelEncoding)channelEncoding grayscale:(BOOL)grayscale { Stop(__func__); }
- (nonnull instancetype)initCellularNoiseWithFrequency:(float)frequency name:(nullable NSString *)name textureDimensions:(vector_int2)textureDimensions channelEncoding:(MDLTextureChannelEncoding)channelEncoding { Stop(__func__); }
@end

@implementation MDLNormalMapTexture
- (nonnull instancetype)initByGeneratingNormalMapWithTexture:(nonnull MDLTexture *)sourceTexture name:(nullable NSString *)name smoothness:(float)smoothness contrast:(float)contrast { Stop(__func__); }
@end

@implementation MDLObject
- (NSArray<id<MDLComponent>> *)components { Stop(__func__); }
- (void)setComponent:(nonnull id<MDLComponent>)component forProtocol:(nonnull Protocol *)protocol { Stop(__func__); }
- (nullable id<MDLComponent>)componentConformingToProtocol:(nonnull Protocol *)protocol { Stop(__func__); }
- (nullable id<MDLComponent>)objectForKeyedSubscript:(nonnull Protocol *)key { Stop(__func__); }
- (void)setObject:(nullable id<MDLComponent>)obj forKeyedSubscript:(nonnull Protocol *)key { Stop(__func__); }
- (MDLObject *)parent { Stop(__func__); }
- (void)setParent:(MDLObject *)value { Stop(__func__); }
- (MDLObject *)instance { Stop(__func__); }
- (void)setInstance:(MDLObject *)value { Stop(__func__); }
- (NSString *)path { Stop(__func__); }
- (nonnull MDLObject *)objectAtPath:(nonnull NSString *)path { Stop(__func__); }
- (void)enumerateChildObjectsOfClass:(nonnull Class)objectClass root:(nonnull MDLObject *)root usingBlock:(nonnull void (^)(MDLObject * _Nonnull __strong, BOOL * _Nonnull))block stopPointer:(nonnull BOOL *)stopPointer { Stop(__func__); }
- (id<MDLTransformComponent>)transform { Stop(__func__); }
- (void)setTransform:(id<MDLTransformComponent>)value { Stop(__func__); }
- (id<MDLObjectContainerComponent>)children { Stop(__func__); }
- (void)setChildren:(id<MDLObjectContainerComponent>)value { Stop(__func__); }
- (BOOL)hidden { Stop(__func__); }
- (void)setHidden:(BOOL)value { Stop(__func__); }
- (void)addChild:(nonnull MDLObject *)child { Stop(__func__); }
- (MDLAxisAlignedBoundingBox)boundingBoxAtTime:(NSTimeInterval)time { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (void)setName:(NSString *)value { Stop(__func__); }
@end

@implementation MDLObjectContainer
- (NSUInteger)countByEnumeratingWithState:(nonnull NSFastEnumerationState *)state objects:(__unsafe_unretained id _Nullable * _Nonnull)buffer count:(NSUInteger)len { Stop(__func__); }
- (void)addObject:(nonnull MDLObject *)object { Stop(__func__); }
- (void)removeObject:(nonnull MDLObject *)object { Stop(__func__); }
- (nonnull MDLObject *)objectAtIndexedSubscript:(NSUInteger)index { Stop(__func__); }
- (NSUInteger)count { Stop(__func__); }
- (NSArray<MDLObject *> *)objects { Stop(__func__); }
@end

@implementation MDLPackedJointAnimation
- (NSArray<NSString *> *)jointPaths { Stop(__func__); }
- (MDLAnimatedVector3Array *)translations { Stop(__func__); }
- (MDLAnimatedQuaternionArray *)rotations { Stop(__func__); }
- (MDLAnimatedVector3Array *)scales { Stop(__func__); }
- (nonnull instancetype)initWithName:(nonnull NSString *)name jointPaths:(nonnull NSArray<NSString *> *)jointPaths { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MDLPathAssetResolver
- (nonnull instancetype)initWithPath:(nonnull NSString *)path { Stop(__func__); }
- (NSString *)path { Stop(__func__); }
- (void)setPath:(NSString *)value { Stop(__func__); }
- (BOOL)canResolveAssetNamed:(nonnull NSString *)name { Stop(__func__); }
- (nonnull NSURL *)resolveAssetNamed:(nonnull NSString *)name { Stop(__func__); }
@end

@implementation MDLPhotometricLight
- (nullable instancetype)initWithIESProfile:(nonnull NSURL *)URL { Stop(__func__); }
- (void)generateSphericalHarmonicsFromLight:(NSUInteger)sphericalHarmonicsLevel { Stop(__func__); }
- (void)generateCubemapFromLight:(NSUInteger)textureSize { Stop(__func__); }
- (nonnull MDLTexture *)generateTexture:(NSUInteger)textureSize { Stop(__func__); }
- (MDLTexture *)lightCubeMap { Stop(__func__); }
- (NSUInteger)sphericalHarmonicsLevel { Stop(__func__); }
- (NSData *)sphericalHarmonicsCoefficients { Stop(__func__); }
@end

@implementation MDLPhysicallyPlausibleLight
- (void)setColorByTemperature:(float)temperature { Stop(__func__); }
- (CGColorRef)color { Stop(__func__); }
- (void)setColor:(CGColorRef)value { Stop(__func__); }
- (float)lumens { Stop(__func__); }
- (void)setLumens:(float)value { Stop(__func__); }
- (float)innerConeAngle { Stop(__func__); }
- (void)setInnerConeAngle:(float)value { Stop(__func__); }
- (float)outerConeAngle { Stop(__func__); }
- (void)setOuterConeAngle:(float)value { Stop(__func__); }
- (float)attenuationStartDistance { Stop(__func__); }
- (void)setAttenuationStartDistance:(float)value { Stop(__func__); }
- (float)attenuationEndDistance { Stop(__func__); }
- (void)setAttenuationEndDistance:(float)value { Stop(__func__); }
@end

@implementation MDLPhysicallyPlausibleScatteringFunction
- (NSInteger)version { Stop(__func__); }
- (MDLMaterialProperty *)subsurface { Stop(__func__); }
- (MDLMaterialProperty *)metallic { Stop(__func__); }
- (MDLMaterialProperty *)specularAmount { Stop(__func__); }
- (MDLMaterialProperty *)specularTint { Stop(__func__); }
- (MDLMaterialProperty *)roughness { Stop(__func__); }
- (MDLMaterialProperty *)anisotropic { Stop(__func__); }
- (MDLMaterialProperty *)anisotropicRotation { Stop(__func__); }
- (MDLMaterialProperty *)sheen { Stop(__func__); }
- (MDLMaterialProperty *)sheenTint { Stop(__func__); }
- (MDLMaterialProperty *)clearcoat { Stop(__func__); }
- (MDLMaterialProperty *)clearcoatGloss { Stop(__func__); }
@end

@implementation MDLRelativeAssetResolver
- (nonnull instancetype)initWithAsset:(nonnull MDLAsset *)asset { Stop(__func__); }
- (MDLAsset *)asset { Stop(__func__); }
- (void)setAsset:(MDLAsset *)value { Stop(__func__); }
- (BOOL)canResolveAssetNamed:(nonnull NSString *)name { Stop(__func__); }
- (nonnull NSURL *)resolveAssetNamed:(nonnull NSString *)name { Stop(__func__); }
@end

@implementation MDLScatteringFunction
- (NSString *)name { Stop(__func__); }
- (void)setName:(NSString *)value { Stop(__func__); }
- (MDLMaterialProperty *)baseColor { Stop(__func__); }
- (MDLMaterialProperty *)emission { Stop(__func__); }
- (MDLMaterialProperty *)specular { Stop(__func__); }
- (MDLMaterialProperty *)materialIndexOfRefraction { Stop(__func__); }
- (MDLMaterialProperty *)interfaceIndexOfRefraction { Stop(__func__); }
- (MDLMaterialProperty *)normal { Stop(__func__); }
- (MDLMaterialProperty *)ambientOcclusion { Stop(__func__); }
- (MDLMaterialProperty *)ambientOcclusionScale { Stop(__func__); }
@end

@implementation MDLSkeleton
- (NSArray<NSString *> *)jointPaths { Stop(__func__); }
- (MDLMatrix4x4Array *)jointBindTransforms { Stop(__func__); }
- (MDLMatrix4x4Array *)jointRestTransforms { Stop(__func__); }
- (nonnull instancetype)initWithName:(nonnull NSString *)name jointPaths:(nonnull NSArray<NSString *> *)jointPaths { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MDLSkyCubeTexture
- (nonnull instancetype)initWithName:(nullable NSString *)name channelEncoding:(MDLTextureChannelEncoding)channelEncoding textureDimensions:(vector_int2)textureDimensions turbidity:(float)turbidity sunElevation:(float)sunElevation upperAtmosphereScattering:(float)upperAtmosphereScattering groundAlbedo:(float)groundAlbedo { Stop(__func__); }
- (nonnull instancetype)initWithName:(nullable NSString *)name channelEncoding:(MDLTextureChannelEncoding)channelEncoding textureDimensions:(vector_int2)textureDimensions turbidity:(float)turbidity sunElevation:(float)sunElevation sunAzimuth:(float)sunAzimuth upperAtmosphereScattering:(float)upperAtmosphereScattering groundAlbedo:(float)groundAlbedo { Stop(__func__); }
- (void)updateTexture { Stop(__func__); }
- (float)turbidity { Stop(__func__); }
- (void)setTurbidity:(float)value { Stop(__func__); }
- (float)sunElevation { Stop(__func__); }
- (void)setSunElevation:(float)value { Stop(__func__); }
- (float)sunAzimuth { Stop(__func__); }
- (void)setSunAzimuth:(float)value { Stop(__func__); }
- (float)upperAtmosphereScattering { Stop(__func__); }
- (void)setUpperAtmosphereScattering:(float)value { Stop(__func__); }
- (float)groundAlbedo { Stop(__func__); }
- (void)setGroundAlbedo:(float)value { Stop(__func__); }
- (float)horizonElevation { Stop(__func__); }
- (void)setHorizonElevation:(float)value { Stop(__func__); }
- (CGColorRef)groundColor { Stop(__func__); }
- (void)setGroundColor:(CGColorRef)value { Stop(__func__); }
- (float)gamma { Stop(__func__); }
- (void)setGamma:(float)value { Stop(__func__); }
- (float)exposure { Stop(__func__); }
- (void)setExposure:(float)value { Stop(__func__); }
- (float)brightness { Stop(__func__); }
- (void)setBrightness:(float)value { Stop(__func__); }
- (float)contrast { Stop(__func__); }
- (void)setContrast:(float)value { Stop(__func__); }
- (float)saturation { Stop(__func__); }
- (void)setSaturation:(float)value { Stop(__func__); }
- (vector_float2)highDynamicRangeCompression { Stop(__func__); }
- (void)setHighDynamicRangeCompression:(vector_float2)value { Stop(__func__); }
@end

@implementation MDLStereoscopicCamera
- (float)interPupillaryDistance { Stop(__func__); }
- (void)setInterPupillaryDistance:(float)value { Stop(__func__); }
- (float)leftVergence { Stop(__func__); }
- (void)setLeftVergence:(float)value { Stop(__func__); }
- (float)rightVergence { Stop(__func__); }
- (void)setRightVergence:(float)value { Stop(__func__); }
- (float)overlap { Stop(__func__); }
- (void)setOverlap:(float)value { Stop(__func__); }
- (matrix_float4x4)leftViewMatrix { Stop(__func__); }
- (matrix_float4x4)rightViewMatrix { Stop(__func__); }
- (matrix_float4x4)leftProjectionMatrix { Stop(__func__); }
- (matrix_float4x4)rightProjectionMatrix { Stop(__func__); }
@end

@implementation MDLSubmesh
- (nonnull instancetype)initWithName:(nonnull NSString *)name indexBuffer:(nonnull id<MDLMeshBuffer>)indexBuffer indexCount:(NSUInteger)indexCount indexType:(MDLIndexBitDepth)indexType geometryType:(MDLGeometryType)geometryType material:(nullable MDLMaterial *)material { Stop(__func__); }
- (nonnull instancetype)initWithIndexBuffer:(nonnull id<MDLMeshBuffer>)indexBuffer indexCount:(NSUInteger)indexCount indexType:(MDLIndexBitDepth)indexType geometryType:(MDLGeometryType)geometryType material:(nullable MDLMaterial *)material { Stop(__func__); }
- (nonnull instancetype)initWithName:(nonnull NSString *)name indexBuffer:(nonnull id<MDLMeshBuffer>)indexBuffer indexCount:(NSUInteger)indexCount indexType:(MDLIndexBitDepth)indexType geometryType:(MDLGeometryType)geometryType material:(nullable MDLMaterial *)material topology:(nullable MDLSubmeshTopology *)topology { Stop(__func__); }
- (nullable instancetype)initWithMDLSubmesh:(nonnull MDLSubmesh *)submesh indexType:(MDLIndexBitDepth)indexType geometryType:(MDLGeometryType)geometryType { Stop(__func__); }
- (id<MDLMeshBuffer>)indexBuffer { Stop(__func__); }
- (nonnull id<MDLMeshBuffer>)indexBufferAsIndexType:(MDLIndexBitDepth)indexType { Stop(__func__); }
- (NSUInteger)indexCount { Stop(__func__); }
- (MDLIndexBitDepth)indexType { Stop(__func__); }
- (MDLGeometryType)geometryType { Stop(__func__); }
- (MDLMaterial *)material { Stop(__func__); }
- (void)setMaterial:(MDLMaterial *)value { Stop(__func__); }
- (MDLSubmeshTopology *)topology { Stop(__func__); }
- (void)setTopology:(MDLSubmeshTopology *)value { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (void)setName:(NSString *)value { Stop(__func__); }
@end

@implementation MDLSubmeshTopology
- (nonnull instancetype)initWithSubmesh:(nonnull MDLSubmesh *)submesh { Stop(__func__); }
- (id<MDLMeshBuffer>)faceTopology { Stop(__func__); }
- (void)setFaceTopology:(id<MDLMeshBuffer>)value { Stop(__func__); }
- (NSUInteger)faceCount { Stop(__func__); }
- (void)setFaceCount:(NSUInteger)value { Stop(__func__); }
- (id<MDLMeshBuffer>)vertexCreaseIndices { Stop(__func__); }
- (void)setVertexCreaseIndices:(id<MDLMeshBuffer>)value { Stop(__func__); }
- (id<MDLMeshBuffer>)vertexCreases { Stop(__func__); }
- (void)setVertexCreases:(id<MDLMeshBuffer>)value { Stop(__func__); }
- (NSUInteger)vertexCreaseCount { Stop(__func__); }
- (void)setVertexCreaseCount:(NSUInteger)value { Stop(__func__); }
- (id<MDLMeshBuffer>)edgeCreaseIndices { Stop(__func__); }
- (void)setEdgeCreaseIndices:(id<MDLMeshBuffer>)value { Stop(__func__); }
- (id<MDLMeshBuffer>)edgeCreases { Stop(__func__); }
- (void)setEdgeCreases:(id<MDLMeshBuffer>)value { Stop(__func__); }
- (NSUInteger)edgeCreaseCount { Stop(__func__); }
- (void)setEdgeCreaseCount:(NSUInteger)value { Stop(__func__); }
- (id<MDLMeshBuffer>)holes { Stop(__func__); }
- (void)setHoles:(id<MDLMeshBuffer>)value { Stop(__func__); }
- (NSUInteger)holeCount { Stop(__func__); }
- (void)setHoleCount:(NSUInteger)value { Stop(__func__); }
@end

@implementation MDLTexture
- (nonnull instancetype)init { Stop(__func__); }
+ (nullable instancetype)textureNamed:(nonnull NSString *)name { Stop(__func__); }
+ (nullable instancetype)textureNamed:(nonnull NSString *)name bundle:(nullable NSBundle *)bundleOrNil { Stop(__func__); }
+ (nullable instancetype)textureNamed:(nonnull NSString *)name assetResolver:(nonnull id<MDLAssetResolver>)resolver { Stop(__func__); }
+ (nullable instancetype)textureCubeWithImagesNamed:(nonnull NSArray<NSString *> *)names { Stop(__func__); }
+ (nullable instancetype)textureCubeWithImagesNamed:(nonnull NSArray<NSString *> *)names bundle:(nullable NSBundle *)bundleOrNil { Stop(__func__); }
+ (nonnull instancetype)irradianceTextureCubeWithTexture:(nonnull MDLTexture *)texture name:(nullable NSString *)name dimensions:(vector_int2)dimensions { Stop(__func__); }
+ (nonnull instancetype)irradianceTextureCubeWithTexture:(nonnull MDLTexture *)texture name:(nullable NSString *)name dimensions:(vector_int2)dimensions roughness:(float)roughness { Stop(__func__); }
- (nonnull instancetype)initWithData:(nullable NSData *)pixelData topLeftOrigin:(BOOL)topLeftOrigin name:(nullable NSString *)name dimensions:(vector_int2)dimensions rowStride:(NSInteger)rowStride channelCount:(NSUInteger)channelCount channelEncoding:(MDLTextureChannelEncoding)channelEncoding isCube:(BOOL)isCube { Stop(__func__); }
- (BOOL)writeToURL:(nonnull NSURL *)URL { Stop(__func__); }
- (BOOL)writeToURL:(nonnull NSURL *)URL level:(NSUInteger)level { Stop(__func__); }
- (BOOL)writeToURL:(nonnull NSURL *)nsurl type:(nonnull CFStringRef)type { Stop(__func__); }
- (BOOL)writeToURL:(nonnull NSURL *)nsurl type:(nonnull CFStringRef)type level:(NSUInteger)level { Stop(__func__); }
- (nullable CGImageRef)imageFromTexture { Stop(__func__); }
- (nullable CGImageRef)imageFromTextureAtLevel:(NSUInteger)level { Stop(__func__); }
- (nullable NSData *)texelDataWithTopLeftOrigin { Stop(__func__); }
- (nullable NSData *)texelDataWithBottomLeftOrigin { Stop(__func__); }
- (nullable NSData *)texelDataWithTopLeftOriginAtMipLevel:(NSInteger)level create:(BOOL)create { Stop(__func__); }
- (nullable NSData *)texelDataWithBottomLeftOriginAtMipLevel:(NSInteger)level create:(BOOL)create { Stop(__func__); }
- (vector_int2)dimensions { Stop(__func__); }
- (NSInteger)rowStride { Stop(__func__); }
- (NSUInteger)channelCount { Stop(__func__); }
- (NSUInteger)mipLevelCount { Stop(__func__); }
- (MDLTextureChannelEncoding)channelEncoding { Stop(__func__); }
- (BOOL)isCube { Stop(__func__); }
- (void)setIsCube:(BOOL)value { Stop(__func__); }
- (BOOL)hasAlphaValues { Stop(__func__); }
- (void)setHasAlphaValues:(BOOL)value { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (void)setName:(NSString *)value { Stop(__func__); }
@end

@implementation MDLTextureFilter
- (MDLMaterialTextureWrapMode)sWrapMode { Stop(__func__); }
- (void)setSWrapMode:(MDLMaterialTextureWrapMode)value { Stop(__func__); }
- (MDLMaterialTextureWrapMode)tWrapMode { Stop(__func__); }
- (void)setTWrapMode:(MDLMaterialTextureWrapMode)value { Stop(__func__); }
- (MDLMaterialTextureWrapMode)rWrapMode { Stop(__func__); }
- (void)setRWrapMode:(MDLMaterialTextureWrapMode)value { Stop(__func__); }
- (MDLMaterialTextureFilterMode)minFilter { Stop(__func__); }
- (void)setMinFilter:(MDLMaterialTextureFilterMode)value { Stop(__func__); }
- (MDLMaterialTextureFilterMode)magFilter { Stop(__func__); }
- (void)setMagFilter:(MDLMaterialTextureFilterMode)value { Stop(__func__); }
- (MDLMaterialMipMapFilterMode)mipFilter { Stop(__func__); }
- (void)setMipFilter:(MDLMaterialMipMapFilterMode)value { Stop(__func__); }
@end

@implementation MDLTextureSampler
- (MDLTexture *)texture { Stop(__func__); }
- (void)setTexture:(MDLTexture *)value { Stop(__func__); }
- (MDLTextureFilter *)hardwareFilter { Stop(__func__); }
- (void)setHardwareFilter:(MDLTextureFilter *)value { Stop(__func__); }
- (MDLTransform *)transform { Stop(__func__); }
- (void)setTransform:(MDLTransform *)value { Stop(__func__); }
@end

@implementation MDLTransform
- (nonnull instancetype)init { Stop(__func__); }
- (nonnull instancetype)initWithIdentity { Stop(__func__); }
- (nonnull instancetype)initWithTransformComponent:(nonnull id<MDLTransformComponent>)component { Stop(__func__); }
- (nonnull instancetype)initWithTransformComponent:(nonnull id<MDLTransformComponent>)component resetsTransform:(BOOL)resetsTransform { Stop(__func__); }
- (nonnull instancetype)initWithMatrix:(matrix_float4x4)matrix { Stop(__func__); }
- (nonnull instancetype)initWithMatrix:(matrix_float4x4)matrix resetsTransform:(BOOL)resetsTransform { Stop(__func__); }
- (void)setIdentity { Stop(__func__); }
- (vector_float3)translationAtTime:(NSTimeInterval)time { Stop(__func__); }
- (vector_float3)rotationAtTime:(NSTimeInterval)time { Stop(__func__); }
- (vector_float3)shearAtTime:(NSTimeInterval)time { Stop(__func__); }
- (vector_float3)scaleAtTime:(NSTimeInterval)time { Stop(__func__); }
- (void)setMatrix:(matrix_float4x4)matrix forTime:(NSTimeInterval)time { Stop(__func__); }
- (void)setTranslation:(vector_float3)translation forTime:(NSTimeInterval)time { Stop(__func__); }
- (void)setRotation:(vector_float3)rotation forTime:(NSTimeInterval)time { Stop(__func__); }
- (void)setShear:(vector_float3)shear forTime:(NSTimeInterval)time { Stop(__func__); }
- (void)setScale:(vector_float3)scale forTime:(NSTimeInterval)time { Stop(__func__); }
- (matrix_float4x4)rotationMatrixAtTime:(NSTimeInterval)time { Stop(__func__); }
- (vector_float3)translation { Stop(__func__); }
- (void)setTranslation:(vector_float3)value { Stop(__func__); }
- (vector_float3)rotation { Stop(__func__); }
- (void)setRotation:(vector_float3)value { Stop(__func__); }
- (vector_float3)shear { Stop(__func__); }
- (void)setShear:(vector_float3)value { Stop(__func__); }
- (vector_float3)scale { Stop(__func__); }
- (void)setScale:(vector_float3)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (matrix_float4x4)matrix { Stop(__func__); }
- (void)setMatrix:(matrix_float4x4)value { Stop(__func__); }
- (BOOL)resetsTransform { Stop(__func__); }
- (void)setResetsTransform:(BOOL)value { Stop(__func__); }
- (NSTimeInterval)minimumTime { Stop(__func__); }
- (NSTimeInterval)maximumTime { Stop(__func__); }
- (NSArray<NSNumber *> *)keyTimes { Stop(__func__); }
@end

@implementation MDLTransformMatrixOp
- (NSString *)name { Stop(__func__); }
- (MDLAnimatedMatrix4x4 *)animatedValue { Stop(__func__); }
- (matrix_float4x4)float4x4AtTime:(NSTimeInterval)time { Stop(__func__); }
- (matrix_double4x4)double4x4AtTime:(NSTimeInterval)time { Stop(__func__); }
- (bool)IsInverseOp { Stop(__func__); }
@end

@implementation MDLTransformOrientOp
- (NSString *)name { Stop(__func__); }
- (MDLAnimatedQuaternion *)animatedValue { Stop(__func__); }
- (matrix_float4x4)float4x4AtTime:(NSTimeInterval)time { Stop(__func__); }
- (matrix_double4x4)double4x4AtTime:(NSTimeInterval)time { Stop(__func__); }
- (bool)IsInverseOp { Stop(__func__); }
@end

@implementation MDLTransformRotateOp
- (NSString *)name { Stop(__func__); }
- (MDLAnimatedVector3 *)animatedValue { Stop(__func__); }
- (matrix_float4x4)float4x4AtTime:(NSTimeInterval)time { Stop(__func__); }
- (matrix_double4x4)double4x4AtTime:(NSTimeInterval)time { Stop(__func__); }
- (bool)IsInverseOp { Stop(__func__); }
@end

@implementation MDLTransformRotateXOp
- (NSString *)name { Stop(__func__); }
- (MDLAnimatedScalar *)animatedValue { Stop(__func__); }
- (matrix_float4x4)float4x4AtTime:(NSTimeInterval)time { Stop(__func__); }
- (matrix_double4x4)double4x4AtTime:(NSTimeInterval)time { Stop(__func__); }
- (bool)IsInverseOp { Stop(__func__); }
@end

@implementation MDLTransformRotateYOp
- (NSString *)name { Stop(__func__); }
- (MDLAnimatedScalar *)animatedValue { Stop(__func__); }
- (matrix_float4x4)float4x4AtTime:(NSTimeInterval)time { Stop(__func__); }
- (matrix_double4x4)double4x4AtTime:(NSTimeInterval)time { Stop(__func__); }
- (bool)IsInverseOp { Stop(__func__); }
@end

@implementation MDLTransformRotateZOp
- (NSString *)name { Stop(__func__); }
- (MDLAnimatedScalar *)animatedValue { Stop(__func__); }
- (matrix_float4x4)float4x4AtTime:(NSTimeInterval)time { Stop(__func__); }
- (matrix_double4x4)double4x4AtTime:(NSTimeInterval)time { Stop(__func__); }
- (bool)IsInverseOp { Stop(__func__); }
@end

@implementation MDLTransformScaleOp
- (NSString *)name { Stop(__func__); }
- (MDLAnimatedVector3 *)animatedValue { Stop(__func__); }
- (matrix_float4x4)float4x4AtTime:(NSTimeInterval)time { Stop(__func__); }
- (matrix_double4x4)double4x4AtTime:(NSTimeInterval)time { Stop(__func__); }
- (bool)IsInverseOp { Stop(__func__); }
@end

@implementation MDLTransformStack
- (nonnull id)init { Stop(__func__); }
- (nonnull MDLTransformTranslateOp *)addTranslateOp:(nonnull NSString *)animatedValueName inverse:(bool)inverse { Stop(__func__); }
- (nonnull MDLTransformRotateXOp *)addRotateXOp:(nonnull NSString *)animatedValueName inverse:(bool)inverse { Stop(__func__); }
- (nonnull MDLTransformRotateYOp *)addRotateYOp:(nonnull NSString *)animatedValueName inverse:(bool)inverse { Stop(__func__); }
- (nonnull MDLTransformRotateZOp *)addRotateZOp:(nonnull NSString *)animatedValueName inverse:(bool)inverse { Stop(__func__); }
- (nonnull MDLTransformRotateOp *)addRotateOp:(nonnull NSString *)animatedValueName order:(MDLTransformOpRotationOrder)order inverse:(bool)inverse { Stop(__func__); }
- (nonnull MDLTransformScaleOp *)addScaleOp:(nonnull NSString *)animatedValueName inverse:(bool)inverse { Stop(__func__); }
- (nonnull MDLTransformMatrixOp *)addMatrixOp:(nonnull NSString *)animatedValueName inverse:(bool)inverse { Stop(__func__); }
- (nonnull MDLTransformOrientOp *)addOrientOp:(nonnull NSString *)animatedValueName inverse:(bool)inverse { Stop(__func__); }
- (nonnull MDLAnimatedValue *)animatedValueWithName:(nonnull NSString *)name { Stop(__func__); }
- (matrix_float4x4)float4x4AtTime:(NSTimeInterval)time { Stop(__func__); }
- (matrix_double4x4)double4x4AtTime:(NSTimeInterval)time { Stop(__func__); }
- (NSUInteger)count { Stop(__func__); }
- (NSArray<NSNumber *> *)keyTimes { Stop(__func__); }
- (NSArray<id<MDLTransformOp>> *)transformOps { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (matrix_float4x4)matrix { Stop(__func__); }
- (void)setMatrix:(matrix_float4x4)value { Stop(__func__); }
- (BOOL)resetsTransform { Stop(__func__); }
- (void)setResetsTransform:(BOOL)value { Stop(__func__); }
- (NSTimeInterval)minimumTime { Stop(__func__); }
- (NSTimeInterval)maximumTime { Stop(__func__); }
@end

@implementation MDLTransformTranslateOp
- (NSString *)name { Stop(__func__); }
- (MDLAnimatedVector3 *)animatedValue { Stop(__func__); }
- (matrix_float4x4)float4x4AtTime:(NSTimeInterval)time { Stop(__func__); }
- (matrix_double4x4)double4x4AtTime:(NSTimeInterval)time { Stop(__func__); }
- (bool)IsInverseOp { Stop(__func__); }
@end

@implementation MDLURLTexture
- (nonnull instancetype)initWithURL:(nonnull NSURL *)URL name:(nullable NSString *)name { Stop(__func__); }
- (NSURL *)URL { Stop(__func__); }
- (void)setURL:(NSURL *)value { Stop(__func__); }
@end

@implementation MDLUtility
+ (void)convertToUSDZ:(nonnull NSURL *)inputURL writeToURL:(nonnull NSURL *)outputURL { Stop(__func__); }
@end

@implementation MDLVertexAttribute
- (nonnull instancetype)initWithName:(nonnull NSString *)name format:(MDLVertexFormat)format offset:(NSUInteger)offset bufferIndex:(NSUInteger)bufferIndex { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (void)setName:(NSString *)value { Stop(__func__); }
- (MDLVertexFormat)format { Stop(__func__); }
- (void)setFormat:(MDLVertexFormat)value { Stop(__func__); }
- (NSUInteger)offset { Stop(__func__); }
- (void)setOffset:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)bufferIndex { Stop(__func__); }
- (void)setBufferIndex:(NSUInteger)value { Stop(__func__); }
- (NSTimeInterval)time { Stop(__func__); }
- (void)setTime:(NSTimeInterval)value { Stop(__func__); }
- (vector_float4)initializationValue { Stop(__func__); }
- (void)setInitializationValue:(vector_float4)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MDLVertexAttributeData
- (MDLMeshBufferMap *)map { Stop(__func__); }
- (void)setMap:(MDLMeshBufferMap *)value { Stop(__func__); }
- (void *)dataStart { Stop(__func__); }
- (void)setDataStart:(void *)value { Stop(__func__); }
- (NSUInteger)stride { Stop(__func__); }
- (void)setStride:(NSUInteger)value { Stop(__func__); }
- (MDLVertexFormat)format { Stop(__func__); }
- (void)setFormat:(MDLVertexFormat)value { Stop(__func__); }
- (NSUInteger)bufferSize { Stop(__func__); }
- (void)setBufferSize:(NSUInteger)value { Stop(__func__); }
@end

@implementation MDLVertexBufferLayout
- (nonnull instancetype)initWithStride:(NSUInteger)stride { Stop(__func__); }
- (NSUInteger)stride { Stop(__func__); }
- (void)setStride:(NSUInteger)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MDLVertexDescriptor
- (nonnull instancetype)initWithVertexDescriptor:(nonnull MDLVertexDescriptor *)vertexDescriptor { Stop(__func__); }
- (nullable MDLVertexAttribute *)attributeNamed:(nonnull NSString *)name { Stop(__func__); }
- (void)addOrReplaceAttribute:(nonnull MDLVertexAttribute *)attribute { Stop(__func__); }
- (void)removeAttributeNamed:(nonnull NSString *)name { Stop(__func__); }
- (NSMutableArray<MDLVertexAttribute *> *)attributes { Stop(__func__); }
- (void)setAttributes:(NSMutableArray<MDLVertexAttribute *> *)value { Stop(__func__); }
- (NSMutableArray<MDLVertexBufferLayout *> *)layouts { Stop(__func__); }
- (void)setLayouts:(NSMutableArray<MDLVertexBufferLayout *> *)value { Stop(__func__); }
- (void)reset { Stop(__func__); }
- (void)setPackedStrides { Stop(__func__); }
- (void)setPackedOffsets { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MDLVoxelArray
- (nonnull instancetype)initWithAsset:(nonnull MDLAsset *)asset divisions:(int)divisions patchRadius:(float)patchRadius { Stop(__func__); }
- (nonnull instancetype)initWithData:(nonnull NSData *)voxelData boundingBox:(MDLAxisAlignedBoundingBox)boundingBox voxelExtent:(float)voxelExtent { Stop(__func__); }
- (nonnull instancetype)initWithAsset:(nonnull MDLAsset *)asset divisions:(int)divisions interiorShells:(int)interiorShells exteriorShells:(int)exteriorShells patchRadius:(float)patchRadius { Stop(__func__); }
- (nonnull instancetype)initWithAsset:(nonnull MDLAsset *)asset divisions:(int)divisions interiorNBWidth:(float)interiorNBWidth exteriorNBWidth:(float)exteriorNBWidth patchRadius:(float)patchRadius { Stop(__func__); }
- (NSUInteger)count { Stop(__func__); }
- (MDLVoxelIndexExtent)voxelIndexExtent { Stop(__func__); }
- (BOOL)voxelExistsAtIndex:(MDLVoxelIndex)index allowAnyX:(BOOL)allowAnyX allowAnyY:(BOOL)allowAnyY allowAnyZ:(BOOL)allowAnyZ allowAnyShell:(BOOL)allowAnyShell { Stop(__func__); }
- (nullable NSData *)voxelsWithinExtent:(MDLVoxelIndexExtent)extent { Stop(__func__); }
- (nullable NSData *)voxelIndices { Stop(__func__); }
- (void)setVoxelAtIndex:(MDLVoxelIndex)index { Stop(__func__); }
- (void)setVoxelsForMesh:(nonnull MDLMesh *)mesh divisions:(int)divisions patchRadius:(float)patchRadius { Stop(__func__); }
- (void)setVoxelsForMesh:(nonnull MDLMesh *)mesh divisions:(int)divisions interiorShells:(int)interiorShells exteriorShells:(int)exteriorShells patchRadius:(float)patchRadius { Stop(__func__); }
- (void)setVoxelsForMesh:(nonnull MDLMesh *)mesh divisions:(int)divisions interiorNBWidth:(float)interiorNBWidth exteriorNBWidth:(float)exteriorNBWidth patchRadius:(float)patchRadius { Stop(__func__); }
- (void)unionWithVoxels:(nonnull MDLVoxelArray *)voxels { Stop(__func__); }
- (void)intersectWithVoxels:(nonnull MDLVoxelArray *)voxels { Stop(__func__); }
- (void)differenceWithVoxels:(nonnull MDLVoxelArray *)voxels { Stop(__func__); }
- (MDLAxisAlignedBoundingBox)boundingBox { Stop(__func__); }
- (MDLVoxelIndex)indexOfSpatialLocation:(vector_float3)location { Stop(__func__); }
- (vector_float3)spatialLocationOfIndex:(MDLVoxelIndex)index { Stop(__func__); }
- (MDLAxisAlignedBoundingBox)voxelBoundingBoxAtIndex:(MDLVoxelIndex)index { Stop(__func__); }
- (void)convertToSignedShellField { Stop(__func__); }
- (BOOL)isValidSignedShellField { Stop(__func__); }
- (float)shellFieldInteriorThickness { Stop(__func__); }
- (void)setShellFieldInteriorThickness:(float)value { Stop(__func__); }
- (float)shellFieldExteriorThickness { Stop(__func__); }
- (void)setShellFieldExteriorThickness:(float)value { Stop(__func__); }
- (nullable MDLMesh *)coarseMesh { Stop(__func__); }
- (nullable MDLMesh *)coarseMeshUsingAllocator:(nullable id<MDLMeshBufferAllocator>)allocator { Stop(__func__); }
- (nullable MDLMesh *)meshUsingAllocator:(nullable id<MDLMeshBufferAllocator>)allocator { Stop(__func__); }
@end
