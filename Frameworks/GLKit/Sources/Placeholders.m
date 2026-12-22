// Placeholder bodies for what GLKit declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <GLKit/GLKit.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"ModelIO\"");
__asm__(".linker_option \"-framework\", \"OpenGL\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "GLKit: %s is not implemented\n", name);
    abort();
}

GLKVector3 GLKMathProject(GLKVector3 object, GLKMatrix4 model, GLKMatrix4 projection, int * _Nonnull viewport) { Stop(__func__); }
GLKVector3 GLKMathUnproject(GLKVector3 window, GLKMatrix4 model, GLKMatrix4 projection, int * _Nonnull viewport, bool * _Nullable success) { Stop(__func__); }
GLKMatrix3 GLKMatrix3Invert(GLKMatrix3 matrix, bool *isInvertible) { Stop(__func__); }
GLKMatrix3 GLKMatrix3InvertAndTranspose(GLKMatrix3 matrix, bool *isInvertible) { Stop(__func__); }
GLKMatrix4 GLKMatrix4Invert(GLKMatrix4 matrix, bool * _Nullable isInvertible) { Stop(__func__); }
GLKMatrix4 GLKMatrix4InvertAndTranspose(GLKMatrix4 matrix, bool * _Nullable isInvertible) { Stop(__func__); }
GLKMatrixStackRef _Nullable GLKMatrixStackCreate(CFAllocatorRef _Nullable alloc) { Stop(__func__); }
GLKMatrix2 GLKMatrixStackGetMatrix2(GLKMatrixStackRef _Nonnull stack) { Stop(__func__); }
GLKMatrix3 GLKMatrixStackGetMatrix3(GLKMatrixStackRef _Nonnull stack) { Stop(__func__); }
GLKMatrix3 GLKMatrixStackGetMatrix3Inverse(GLKMatrixStackRef _Nonnull stack) { Stop(__func__); }
GLKMatrix3 GLKMatrixStackGetMatrix3InverseTranspose(GLKMatrixStackRef _Nonnull stack) { Stop(__func__); }
GLKMatrix4 GLKMatrixStackGetMatrix4(GLKMatrixStackRef _Nonnull stack) { Stop(__func__); }
GLKMatrix4 GLKMatrixStackGetMatrix4Inverse(GLKMatrixStackRef _Nonnull stack) { Stop(__func__); }
GLKMatrix4 GLKMatrixStackGetMatrix4InverseTranspose(GLKMatrixStackRef _Nonnull stack) { Stop(__func__); }
CFTypeID GLKMatrixStackGetTypeID(void) { Stop(__func__); }
void GLKMatrixStackLoadMatrix4(GLKMatrixStackRef _Nonnull stack, GLKMatrix4 matrix) { Stop(__func__); }
void GLKMatrixStackMultiplyMatrix4(GLKMatrixStackRef _Nonnull stack, GLKMatrix4 matrix) { Stop(__func__); }
void GLKMatrixStackMultiplyMatrixStack(GLKMatrixStackRef _Nonnull stackLeft, GLKMatrixStackRef _Nonnull stackRight) { Stop(__func__); }
void GLKMatrixStackPop(GLKMatrixStackRef _Nonnull stack) { Stop(__func__); }
void GLKMatrixStackPush(GLKMatrixStackRef _Nonnull stack) { Stop(__func__); }
void GLKMatrixStackRotate(GLKMatrixStackRef _Nonnull stack, float radians, float x, float y, float z) { Stop(__func__); }
void GLKMatrixStackRotateWithVector3(GLKMatrixStackRef _Nonnull stack, float radians, GLKVector3 axisVector) { Stop(__func__); }
void GLKMatrixStackRotateWithVector4(GLKMatrixStackRef _Nonnull stack, float radians, GLKVector4 axisVector) { Stop(__func__); }
void GLKMatrixStackRotateX(GLKMatrixStackRef _Nonnull stack, float radians) { Stop(__func__); }
void GLKMatrixStackRotateY(GLKMatrixStackRef _Nonnull stack, float radians) { Stop(__func__); }
void GLKMatrixStackRotateZ(GLKMatrixStackRef _Nonnull stack, float radians) { Stop(__func__); }
void GLKMatrixStackScale(GLKMatrixStackRef _Nonnull stack, float sx, float sy, float sz) { Stop(__func__); }
void GLKMatrixStackScaleWithVector3(GLKMatrixStackRef _Nonnull stack, GLKVector3 scaleVector) { Stop(__func__); }
void GLKMatrixStackScaleWithVector4(GLKMatrixStackRef _Nonnull stack, GLKVector4 scaleVector) { Stop(__func__); }
int GLKMatrixStackSize(GLKMatrixStackRef _Nonnull stack) { Stop(__func__); }
void GLKMatrixStackTranslate(GLKMatrixStackRef _Nonnull stack, float tx, float ty, float tz) { Stop(__func__); }
void GLKMatrixStackTranslateWithVector3(GLKMatrixStackRef _Nonnull stack, GLKVector3 translationVector) { Stop(__func__); }
void GLKMatrixStackTranslateWithVector4(GLKMatrixStackRef _Nonnull stack, GLKVector4 translationVector) { Stop(__func__); }
float GLKQuaternionAngle(GLKQuaternion quaternion) { Stop(__func__); }
GLKVector3 GLKQuaternionAxis(GLKQuaternion quaternion) { Stop(__func__); }
GLKQuaternion GLKQuaternionMakeWithMatrix3(GLKMatrix3 matrix) { Stop(__func__); }
GLKQuaternion GLKQuaternionMakeWithMatrix4(GLKMatrix4 matrix) { Stop(__func__); }
void GLKQuaternionRotateVector3Array(GLKQuaternion quaternion, GLKVector3 * _Nonnull vectors, size_t vectorCount) { Stop(__func__); }
void GLKQuaternionRotateVector4Array(GLKQuaternion quaternion, GLKVector4 * _Nonnull vectors, size_t vectorCount) { Stop(__func__); }
GLKQuaternion GLKQuaternionSlerp(GLKQuaternion quaternionStart, GLKQuaternion quaternionEnd, float t) { Stop(__func__); }
GLKVertexAttributeParameters GLKVertexAttributeParametersFromModelIO(MDLVertexFormat vertexFormat) { Stop(__func__); }
NSString * _Nonnull NSStringFromGLKMatrix2(GLKMatrix2 matrix) { Stop(__func__); }
NSString * _Nonnull NSStringFromGLKMatrix3(GLKMatrix3 matrix) { Stop(__func__); }
NSString * _Nonnull NSStringFromGLKMatrix4(GLKMatrix4 matrix) { Stop(__func__); }
NSString * _Nonnull NSStringFromGLKQuaternion(GLKQuaternion quaternion) { Stop(__func__); }
NSString * _Nonnull NSStringFromGLKVector2(GLKVector2 vector) { Stop(__func__); }
NSString * _Nonnull NSStringFromGLKVector3(GLKVector3 vector) { Stop(__func__); }
NSString * _Nonnull NSStringFromGLKVector4(GLKVector4 vector) { Stop(__func__); }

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

@implementation GLKTextureInfo
- (GLuint)name { Stop(__func__); }
- (GLenum)target { Stop(__func__); }
- (GLuint)width { Stop(__func__); }
- (GLuint)height { Stop(__func__); }
- (GLuint)depth { Stop(__func__); }
- (GLKTextureInfoAlphaState)alphaState { Stop(__func__); }
- (GLKTextureInfoOrigin)textureOrigin { Stop(__func__); }
- (BOOL)containsMipmaps { Stop(__func__); }
- (GLuint)mimapLevelCount { Stop(__func__); }
- (GLuint)arrayLength { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation GLKTextureLoader
+ (nullable GLKTextureInfo *)textureWithContentsOfFile:(nonnull NSString *)path options:(nullable NSDictionary<NSString *,NSNumber *> *)options error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
+ (nullable GLKTextureInfo *)textureWithContentsOfURL:(nonnull NSURL *)url options:(nullable NSDictionary<NSString *,NSNumber *> *)options error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
+ (nullable GLKTextureInfo *)textureWithName:(nonnull NSString *)name scaleFactor:(CGFloat)scaleFactor bundle:(nullable NSBundle *)bundle options:(nullable NSDictionary<NSString *,NSNumber *> *)options error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
+ (nullable GLKTextureInfo *)textureWithContentsOfData:(nonnull NSData *)data options:(nullable NSDictionary<NSString *,NSNumber *> *)options error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
+ (nullable GLKTextureInfo *)textureWithCGImage:(nonnull CGImageRef)cgImage options:(nullable NSDictionary<NSString *,NSNumber *> *)options error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
+ (nullable GLKTextureInfo *)cubeMapWithContentsOfFiles:(nonnull NSArray<id> *)paths options:(nullable NSDictionary<NSString *,NSNumber *> *)options error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
+ (nullable GLKTextureInfo *)cubeMapWithContentsOfFile:(nonnull NSString *)path options:(nullable NSDictionary<NSString *,NSNumber *> *)options error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
+ (nullable GLKTextureInfo *)cubeMapWithContentsOfURL:(nonnull NSURL *)url options:(nullable NSDictionary<NSString *,NSNumber *> *)options error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (nonnull instancetype)initWithShareContext:(nonnull NSOpenGLContext *)context { Stop(__func__); }
- (void)textureWithContentsOfFile:(nonnull NSString *)path options:(nullable NSDictionary<NSString *,NSNumber *> *)options queue:(nullable dispatch_queue_t)queue completionHandler:(nonnull GLKTextureLoaderCallback)block { Stop(__func__); }
- (void)textureWithContentsOfURL:(nonnull NSURL *)url options:(nullable NSDictionary<NSString *,NSNumber *> *)options queue:(nullable dispatch_queue_t)queue completionHandler:(nonnull GLKTextureLoaderCallback)block { Stop(__func__); }
- (void)textureWithName:(nonnull NSString *)name scaleFactor:(CGFloat)scaleFactor bundle:(nullable NSBundle *)bundle options:(nullable NSDictionary<NSString *,NSNumber *> *)options queue:(nullable dispatch_queue_t)queue completionHandler:(nonnull GLKTextureLoaderCallback)block { Stop(__func__); }
- (void)textureWithContentsOfData:(nonnull NSData *)data options:(nullable NSDictionary<NSString *,NSNumber *> *)options queue:(nullable dispatch_queue_t)queue completionHandler:(nonnull GLKTextureLoaderCallback)block { Stop(__func__); }
- (void)textureWithCGImage:(nonnull CGImageRef)cgImage options:(nullable NSDictionary<NSString *,NSNumber *> *)options queue:(nullable dispatch_queue_t)queue completionHandler:(nonnull GLKTextureLoaderCallback)block { Stop(__func__); }
- (void)cubeMapWithContentsOfFiles:(nonnull NSArray<id> *)paths options:(nullable NSDictionary<NSString *,NSNumber *> *)options queue:(nullable dispatch_queue_t)queue completionHandler:(nonnull GLKTextureLoaderCallback)block { Stop(__func__); }
- (void)cubeMapWithContentsOfFile:(nonnull NSString *)path options:(nullable NSDictionary<NSString *,NSNumber *> *)options queue:(nullable dispatch_queue_t)queue completionHandler:(nonnull GLKTextureLoaderCallback)block { Stop(__func__); }
- (void)cubeMapWithContentsOfURL:(nonnull NSURL *)url options:(nullable NSDictionary<NSString *,NSNumber *> *)options queue:(nullable dispatch_queue_t)queue completionHandler:(nonnull GLKTextureLoaderCallback)block { Stop(__func__); }
@end
