#pragma once
#include <os/availability.h>
#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>
#import <GLKit/GLKitBase.h>
#if TARGET_OS_IPHONE
#import <OpenGLES/EAGL.h>
#else
#import <AppKit/AppKit.h>
#endif

#ifdef __cplusplus
extern "C" {
#endif

/// A Boolean: whether colors are multiplied by alpha.
extern NSString *const GLKTextureLoaderApplyPremultiplication API_AVAILABLE(macos(10.8));
/// A Boolean: whether the texture has smaller levels, made by OpenGL.
extern NSString *const GLKTextureLoaderGenerateMipmaps API_AVAILABLE(macos(10.8));
/// A Boolean: whether the last row of the picture comes first.
extern NSString *const GLKTextureLoaderOriginBottomLeft API_AVAILABLE(macos(10.8));
/// A Boolean: whether a gray picture becomes alpha. It has no effect on macOS.
extern NSString *const _Nonnull GLKTextureLoaderGrayscaleAsAlpha;
/// A Boolean: whether the colors are sRGB, which needs color with 8 bits.
extern NSString *const GLKTextureLoaderSRGB API_DEPRECATED("No longer supported.", macos(10.9, 10.14));
/// The domain of errors from loading textures.
extern NSString *const GLKTextureLoaderErrorDomain API_DEPRECATED("No longer supported.", macos(10.8, 10.14));
/// What went wrong, as a string in the error's user info.
extern NSString *const GLKTextureLoaderErrorKey API_DEPRECATED("No longer supported.", macos(10.8, 10.14));
/// The number of the OpenGL error, when there was one.
extern NSString *const GLKTextureLoaderGLErrorKey API_DEPRECATED("No longer supported.", macos(10.8, 10.14));
enum __attribute__((enum_extensibility(open))) GLKTextureLoaderError : GLuint;
/// Why a texture wasn't made.
typedef enum GLKTextureLoaderError GLKTextureLoaderError;

enum API_AVAILABLE(macos(10.8)) GLKTextureLoaderError : GLuint {
    GLKTextureLoaderErrorFileOrURLNotFound = 0,
    GLKTextureLoaderErrorInvalidNSData = 1,
    GLKTextureLoaderErrorInvalidCGImage = 2,
    GLKTextureLoaderErrorUnknownPathType = 3,
    GLKTextureLoaderErrorUnknownFileType = 4,
    GLKTextureLoaderErrorPVRAtlasUnsupported = 5,
    GLKTextureLoaderErrorCubeMapInvalidNumFiles = 6,
    GLKTextureLoaderErrorCompressedTextureUpload = 7,
    GLKTextureLoaderErrorUncompressedTextureUpload = 8,
    GLKTextureLoaderErrorUnsupportedCubeMapDimensions = 9,
    GLKTextureLoaderErrorUnsupportedBitDepth = 10,
    GLKTextureLoaderErrorUnsupportedPVRFormat = 11,
    GLKTextureLoaderErrorDataPreprocessingFailure = 12,
    GLKTextureLoaderErrorMipmapUnsupported = 13,
    GLKTextureLoaderErrorUnsupportedOrientation = 14,
    GLKTextureLoaderErrorReorientationFailure = 15,
    GLKTextureLoaderErrorAlphaPremultiplicationFailure = 16,
    GLKTextureLoaderErrorInvalidEAGLContext = 17,
    GLKTextureLoaderErrorIncompatibleFormatSRGB = 18,
    GLKTextureLoaderErrorUnsupportedTextureTarget = 19
};
enum __attribute__((enum_extensibility(open))) GLKTextureInfoAlphaState : GLint;
/// Whether a texture has alpha, and whether its colors are multiplied by it.
typedef enum GLKTextureInfoAlphaState GLKTextureInfoAlphaState;

enum API_AVAILABLE(macos(10.8)) GLKTextureInfoAlphaState : GLint {
    GLKTextureInfoAlphaStateNone = 0,
    GLKTextureInfoAlphaStateNonPremultiplied,
    GLKTextureInfoAlphaStatePremultiplied
};
enum __attribute__((enum_extensibility(open))) GLKTextureInfoOrigin : GLint;
/// Which corner a texture starts with.
typedef enum GLKTextureInfoOrigin GLKTextureInfoOrigin;

enum API_AVAILABLE(macos(10.8)) GLKTextureInfoOrigin : GLint {
    GLKTextureInfoOriginUnknown = 0,
    GLKTextureInfoOriginTopLeft,
    GLKTextureInfoOriginBottomLeft
};

/// What there is to know of a loaded texture. The program deletes the texture itself.
API_DEPRECATED("No longer supported.", macos(10.8, 10.14))
@interface GLKTextureInfo : NSObject <NSCopying> {
@private
    /// The OpenGL name.
    GLuint name;
    /// GL_TEXTURE_2D or GL_TEXTURE_CUBE_MAP.
    GLenum target;
    /// The width in pixels, of a face for a cube.
    GLuint width;
    /// The height in pixels.
    GLuint height;
    /// Always 1.
    GLuint depth;
    /// Whether colors are multiplied by alpha.
    GLKTextureInfoAlphaState alphaState;
    /// Always the top left.
    GLKTextureInfoOrigin textureOrigin;
    /// Whether there are smaller levels.
    BOOL containsMipmaps;
    /// How many smaller levels there are, or 1 when there are none.
    GLuint mimapLevelCount;
    /// Always 1.
    GLuint arrayLength;
}
/// The OpenGL name.
@property (readonly) GLuint name;
/// GL_TEXTURE_2D or GL_TEXTURE_CUBE_MAP.
@property (readonly) GLenum target;
/// The width in pixels, of a face for a cube.
@property (readonly) GLuint width;
/// The height in pixels.
@property (readonly) GLuint height;
/// Always 1.
@property (readonly) GLuint depth;
/// Whether colors are multiplied by alpha.
@property (readonly) GLKTextureInfoAlphaState alphaState;
/// Always the top left.
@property (readonly) GLKTextureInfoOrigin textureOrigin;
/// Whether there are smaller levels.
@property (readonly) BOOL containsMipmaps;
/// How many smaller levels there are, or 1 when there are none.
@property (readonly) GLuint mimapLevelCount;
/// Always 1.
@property (readonly) GLuint arrayLength;
@end

/// What is called with a texture, or with the error.
typedef void (^GLKTextureLoaderCallback)(GLKTextureInfo * _Nullable __strong, NSError * _Nullable);

/// Makes OpenGL textures from pictures: with the class methods in the current context, which keeps the texture bound, and with a loader
/// on another thread.
API_DEPRECATED("No longer supported.", macos(10.8, 10.14))
@interface GLKTextureLoader : NSObject
/// A texture from a picture file.
+ (nullable GLKTextureInfo *)textureWithContentsOfFile:(nonnull NSString *)path options:(nullable NSDictionary<NSString *,NSNumber *> *)options error:(NSError * _Nullable * _Nullable)outError;
/// A texture from a picture file at a URL.
+ (nullable GLKTextureInfo *)textureWithContentsOfURL:(nonnull NSURL *)url options:(nullable NSDictionary<NSString *,NSNumber *> *)options error:(NSError * _Nullable * _Nullable)outError;
/// A texture from an image of a bundle, the main one without any.
+ (nullable GLKTextureInfo *)textureWithName:(nonnull NSString *)name scaleFactor:(CGFloat)scaleFactor bundle:(nullable NSBundle *)bundle options:(nullable NSDictionary<NSString *,NSNumber *> *)options error:(NSError * _Nullable * _Nullable)outError;
/// A texture from a picture file that is in memory.
+ (nullable GLKTextureInfo *)textureWithContentsOfData:(nonnull NSData *)data options:(nullable NSDictionary<NSString *,NSNumber *> *)options error:(NSError * _Nullable * _Nullable)outError;
/// A texture from an image.
+ (nullable GLKTextureInfo *)textureWithCGImage:(nonnull CGImageRef)cgImage options:(nullable NSDictionary<NSString *,NSNumber *> *)options error:(NSError * _Nullable * _Nullable)outError;
/// A cube from six files, paths or URLs, in the order of OpenGL's faces.
+ (nullable GLKTextureInfo *)cubeMapWithContentsOfFiles:(nonnull NSArray<id> *)paths options:(nullable NSDictionary<NSString *,NSNumber *> *)options error:(NSError * _Nullable * _Nullable)outError;
/// A cube from a file with six squares in a row or a column.
+ (nullable GLKTextureInfo *)cubeMapWithContentsOfFile:(nonnull NSString *)path options:(nullable NSDictionary<NSString *,NSNumber *> *)options error:(NSError * _Nullable * _Nullable)outError;
/// A cube from a file at a URL.
+ (nullable GLKTextureInfo *)cubeMapWithContentsOfURL:(nonnull NSURL *)url options:(nullable NSDictionary<NSString *,NSNumber *> *)options error:(NSError * _Nullable * _Nullable)outError;
#if TARGET_OS_IPHONE
/// A loader whose textures the contexts of the group can use.
- (nonnull instancetype)initWithSharegroup:(nonnull EAGLSharegroup *)sharegroup;
#else
/// A loader whose textures the given context can use.
- (nonnull instancetype)initWithShareContext:(nonnull NSOpenGLContext *)context;
#endif
/// Loads a picture file and calls the block on the queue, which is the main one without any.
- (void)textureWithContentsOfFile:(nonnull NSString *)path options:(nullable NSDictionary<NSString *,NSNumber *> *)options queue:(nullable dispatch_queue_t)queue completionHandler:(nonnull GLKTextureLoaderCallback)block;
/// Loads a picture file at a URL without waiting.
- (void)textureWithContentsOfURL:(nonnull NSURL *)url options:(nullable NSDictionary<NSString *,NSNumber *> *)options queue:(nullable dispatch_queue_t)queue completionHandler:(nonnull GLKTextureLoaderCallback)block;
/// Loads an image of a bundle without waiting.
- (void)textureWithName:(nonnull NSString *)name scaleFactor:(CGFloat)scaleFactor bundle:(nullable NSBundle *)bundle options:(nullable NSDictionary<NSString *,NSNumber *> *)options queue:(nullable dispatch_queue_t)queue completionHandler:(nonnull GLKTextureLoaderCallback)block;
/// Loads a picture file that is in memory without waiting.
- (void)textureWithContentsOfData:(nonnull NSData *)data options:(nullable NSDictionary<NSString *,NSNumber *> *)options queue:(nullable dispatch_queue_t)queue completionHandler:(nonnull GLKTextureLoaderCallback)block;
/// Loads an image without waiting.
- (void)textureWithCGImage:(nonnull CGImageRef)cgImage options:(nullable NSDictionary<NSString *,NSNumber *> *)options queue:(nullable dispatch_queue_t)queue completionHandler:(nonnull GLKTextureLoaderCallback)block;
/// Loads a cube from six files without waiting.
- (void)cubeMapWithContentsOfFiles:(nonnull NSArray<id> *)paths options:(nullable NSDictionary<NSString *,NSNumber *> *)options queue:(nullable dispatch_queue_t)queue completionHandler:(nonnull GLKTextureLoaderCallback)block;
/// Loads a cube from a file without waiting.
- (void)cubeMapWithContentsOfFile:(nonnull NSString *)path options:(nullable NSDictionary<NSString *,NSNumber *> *)options queue:(nullable dispatch_queue_t)queue completionHandler:(nonnull GLKTextureLoaderCallback)block;
/// Loads a cube from a file at a URL without waiting.
- (void)cubeMapWithContentsOfURL:(nonnull NSURL *)url options:(nullable NSDictionary<NSString *,NSNumber *> *)options queue:(nullable dispatch_queue_t)queue completionHandler:(nonnull GLKTextureLoaderCallback)block;
@end

#ifdef __cplusplus
}
#endif
