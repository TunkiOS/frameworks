// Placeholder bodies for what GLKit declares and this repository has not written yet.
#import <GLKit/GLKit.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"ModelIO\"");
#if TARGET_OS_IPHONE
__asm__(".linker_option \"-framework\", \"OpenGLES\"");
__asm__(".linker_option \"-framework\", \"UIKit\"");
#else
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"OpenGL\"");
#endif

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "GLKit: %s is not implemented\n", name);
    abort();
}

@implementation GLKBaseEffect
- (void)prepareToDraw { Stop(__func__); }
- (GLboolean)colorMaterialEnabled { Stop(__func__); }
- (void)setColorMaterialEnabled:(GLboolean)value { Stop(__func__); }
- (GLboolean)lightModelTwoSided { Stop(__func__); }
- (void)setLightModelTwoSided:(GLboolean)value { Stop(__func__); }
- (GLboolean)useConstantColor { Stop(__func__); }
- (void)setUseConstantColor:(GLboolean)value { Stop(__func__); }
- (GLKEffectPropertyTransform *)transform { Stop(__func__); }
- (GLKEffectPropertyLight *)light0 { Stop(__func__); }
- (GLKEffectPropertyLight *)light1 { Stop(__func__); }
- (GLKEffectPropertyLight *)light2 { Stop(__func__); }
- (GLKLightingType)lightingType { Stop(__func__); }
- (void)setLightingType:(GLKLightingType)value { Stop(__func__); }
- (GLKVector4)lightModelAmbientColor { Stop(__func__); }
- (void)setLightModelAmbientColor:(GLKVector4)value { Stop(__func__); }
- (GLKEffectPropertyMaterial *)material { Stop(__func__); }
- (GLKEffectPropertyTexture *)texture2d0 { Stop(__func__); }
- (GLKEffectPropertyTexture *)texture2d1 { Stop(__func__); }
- (NSArray<GLKEffectPropertyTexture *> *)textureOrder { Stop(__func__); }
- (void)setTextureOrder:(NSArray<GLKEffectPropertyTexture *> *)value { Stop(__func__); }
- (GLKVector4)constantColor { Stop(__func__); }
- (void)setConstantColor:(GLKVector4)value { Stop(__func__); }
- (GLKEffectPropertyFog *)fog { Stop(__func__); }
- (NSString *)label { Stop(__func__); }
- (void)setLabel:(NSString *)value { Stop(__func__); }
@end

@implementation GLKEffectProperty
@end

@implementation GLKEffectPropertyFog
- (GLboolean)enabled { Stop(__func__); }
- (void)setEnabled:(GLboolean)value { Stop(__func__); }
- (GLint)mode { Stop(__func__); }
- (void)setMode:(GLint)value { Stop(__func__); }
- (GLKVector4)color { Stop(__func__); }
- (void)setColor:(GLKVector4)value { Stop(__func__); }
- (GLfloat)density { Stop(__func__); }
- (void)setDensity:(GLfloat)value { Stop(__func__); }
- (GLfloat)start { Stop(__func__); }
- (void)setStart:(GLfloat)value { Stop(__func__); }
- (GLfloat)end { Stop(__func__); }
- (void)setEnd:(GLfloat)value { Stop(__func__); }
@end

@implementation GLKEffectPropertyLight
- (GLboolean)enabled { Stop(__func__); }
- (void)setEnabled:(GLboolean)value { Stop(__func__); }
- (GLKVector4)position { Stop(__func__); }
- (void)setPosition:(GLKVector4)value { Stop(__func__); }
- (GLKVector4)ambientColor { Stop(__func__); }
- (void)setAmbientColor:(GLKVector4)value { Stop(__func__); }
- (GLKVector4)diffuseColor { Stop(__func__); }
- (void)setDiffuseColor:(GLKVector4)value { Stop(__func__); }
- (GLKVector4)specularColor { Stop(__func__); }
- (void)setSpecularColor:(GLKVector4)value { Stop(__func__); }
- (GLKVector3)spotDirection { Stop(__func__); }
- (void)setSpotDirection:(GLKVector3)value { Stop(__func__); }
- (GLfloat)spotExponent { Stop(__func__); }
- (void)setSpotExponent:(GLfloat)value { Stop(__func__); }
- (GLfloat)spotCutoff { Stop(__func__); }
- (void)setSpotCutoff:(GLfloat)value { Stop(__func__); }
- (GLfloat)constantAttenuation { Stop(__func__); }
- (void)setConstantAttenuation:(GLfloat)value { Stop(__func__); }
- (GLfloat)linearAttenuation { Stop(__func__); }
- (void)setLinearAttenuation:(GLfloat)value { Stop(__func__); }
- (GLfloat)quadraticAttenuation { Stop(__func__); }
- (void)setQuadraticAttenuation:(GLfloat)value { Stop(__func__); }
- (GLKEffectPropertyTransform *)transform { Stop(__func__); }
- (void)setTransform:(GLKEffectPropertyTransform *)value { Stop(__func__); }
@end

@implementation GLKEffectPropertyMaterial
- (GLKVector4)ambientColor { Stop(__func__); }
- (void)setAmbientColor:(GLKVector4)value { Stop(__func__); }
- (GLKVector4)diffuseColor { Stop(__func__); }
- (void)setDiffuseColor:(GLKVector4)value { Stop(__func__); }
- (GLKVector4)specularColor { Stop(__func__); }
- (void)setSpecularColor:(GLKVector4)value { Stop(__func__); }
- (GLKVector4)emissiveColor { Stop(__func__); }
- (void)setEmissiveColor:(GLKVector4)value { Stop(__func__); }
- (GLfloat)shininess { Stop(__func__); }
- (void)setShininess:(GLfloat)value { Stop(__func__); }
@end

@implementation GLKEffectPropertyTexture
- (GLboolean)enabled { Stop(__func__); }
- (void)setEnabled:(GLboolean)value { Stop(__func__); }
- (GLuint)name { Stop(__func__); }
- (void)setName:(GLuint)value { Stop(__func__); }
- (GLKTextureTarget)target { Stop(__func__); }
- (void)setTarget:(GLKTextureTarget)value { Stop(__func__); }
- (GLKTextureEnvMode)envMode { Stop(__func__); }
- (void)setEnvMode:(GLKTextureEnvMode)value { Stop(__func__); }
@end

@implementation GLKEffectPropertyTransform
- (GLKMatrix4)modelviewMatrix { Stop(__func__); }
- (void)setModelviewMatrix:(GLKMatrix4)value { Stop(__func__); }
- (GLKMatrix4)projectionMatrix { Stop(__func__); }
- (void)setProjectionMatrix:(GLKMatrix4)value { Stop(__func__); }
- (GLKMatrix3)normalMatrix { Stop(__func__); }
@end

@implementation GLKMesh
- (nullable instancetype)initWithMesh:(nonnull MDLMesh *)mesh error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
+ (nullable NSArray<GLKMesh *> *)newMeshesFromAsset:(nonnull MDLAsset *)asset sourceMeshes:(NSArray<MDLMesh *> * _Nullable * _Nullable)sourceMeshes error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (NSUInteger)vertexCount { Stop(__func__); }
- (NSArray<GLKMeshBuffer *> *)vertexBuffers { Stop(__func__); }
- (MDLVertexDescriptor *)vertexDescriptor { Stop(__func__); }
- (NSArray<GLKSubmesh *> *)submeshes { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
@end

@implementation GLKMeshBuffer
- (NSUInteger)length { Stop(__func__); }
- (GLKMeshBufferAllocator *)allocator { Stop(__func__); }
- (GLuint)glBufferName { Stop(__func__); }
- (NSUInteger)offset { Stop(__func__); }
- (id<MDLMeshBufferZone>)zone { Stop(__func__); }
- (MDLMeshBufferType)type { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)fillData:(nonnull NSData *)data offset:(NSUInteger)offset { Stop(__func__); }
- (nonnull MDLMeshBufferMap *)map { Stop(__func__); }
@end

@implementation GLKMeshBufferAllocator
- (nonnull id<MDLMeshBufferZone>)newZone:(NSUInteger)capacity { Stop(__func__); }
- (nonnull id<MDLMeshBufferZone>)newZoneForBuffersWithSize:(nonnull NSArray<NSNumber *> *)sizes andType:(nonnull NSArray<NSNumber *> *)types { Stop(__func__); }
- (nonnull id<MDLMeshBuffer>)newBuffer:(NSUInteger)length type:(MDLMeshBufferType)type { Stop(__func__); }
- (nonnull id<MDLMeshBuffer>)newBufferWithData:(nonnull NSData *)data type:(MDLMeshBufferType)type { Stop(__func__); }
- (nullable id<MDLMeshBuffer>)newBufferFromZone:(nullable id<MDLMeshBufferZone>)zone length:(NSUInteger)length type:(MDLMeshBufferType)type { Stop(__func__); }
- (nullable id<MDLMeshBuffer>)newBufferFromZone:(nullable id<MDLMeshBufferZone>)zone data:(nonnull NSData *)data type:(MDLMeshBufferType)type { Stop(__func__); }
@end

@implementation GLKReflectionMapEffect
- (void)prepareToDraw { Stop(__func__); }
- (GLKEffectPropertyTexture *)textureCubeMap { Stop(__func__); }
- (GLKMatrix3)matrix { Stop(__func__); }
- (void)setMatrix:(GLKMatrix3)value { Stop(__func__); }
@end

@implementation GLKSkyboxEffect
- (void)prepareToDraw { Stop(__func__); }
- (void)draw { Stop(__func__); }
- (GLKVector3)center { Stop(__func__); }
- (void)setCenter:(GLKVector3)value { Stop(__func__); }
- (GLfloat)xSize { Stop(__func__); }
- (void)setXSize:(GLfloat)value { Stop(__func__); }
- (GLfloat)ySize { Stop(__func__); }
- (void)setYSize:(GLfloat)value { Stop(__func__); }
- (GLfloat)zSize { Stop(__func__); }
- (void)setZSize:(GLfloat)value { Stop(__func__); }
- (GLKEffectPropertyTexture *)textureCubeMap { Stop(__func__); }
- (GLKEffectPropertyTransform *)transform { Stop(__func__); }
- (NSString *)label { Stop(__func__); }
- (void)setLabel:(NSString *)value { Stop(__func__); }
@end

@implementation GLKSubmesh
- (GLenum)type { Stop(__func__); }
- (GLenum)mode { Stop(__func__); }
- (GLsizei)elementCount { Stop(__func__); }
- (GLKMeshBuffer *)elementBuffer { Stop(__func__); }
- (GLKMesh *)mesh { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
@end
