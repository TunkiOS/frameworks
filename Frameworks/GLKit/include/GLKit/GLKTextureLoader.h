#pragma once
#include <os/availability.h>
#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>
#import <GLKit/GLKitBase.h>
#import <AppKit/AppKit.h>

#ifdef __cplusplus
extern "C" {
#endif

extern NSString *const GLKTextureLoaderApplyPremultiplication API_AVAILABLE(macos(10.8));
extern NSString *const GLKTextureLoaderGenerateMipmaps API_AVAILABLE(macos(10.8));
extern NSString *const GLKTextureLoaderOriginBottomLeft API_AVAILABLE(macos(10.8));
extern NSString *const _Nonnull GLKTextureLoaderGrayscaleAsAlpha;
extern NSString *const GLKTextureLoaderSRGB API_DEPRECATED("No longer supported.", macos(10.9, 10.14));
extern NSString *const GLKTextureLoaderErrorDomain API_DEPRECATED("No longer supported.", macos(10.8, 10.14));
extern NSString *const GLKTextureLoaderErrorKey API_DEPRECATED("No longer supported.", macos(10.8, 10.14));
extern NSString *const GLKTextureLoaderGLErrorKey API_DEPRECATED("No longer supported.", macos(10.8, 10.14));
enum __attribute__((enum_extensibility(open))) GLKTextureLoaderError : GLuint;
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
typedef enum GLKTextureInfoAlphaState GLKTextureInfoAlphaState;

enum API_AVAILABLE(macos(10.8)) GLKTextureInfoAlphaState : GLint {
    GLKTextureInfoAlphaStateNone = 0,
    GLKTextureInfoAlphaStateNonPremultiplied,
    GLKTextureInfoAlphaStatePremultiplied
};
enum __attribute__((enum_extensibility(open))) GLKTextureInfoOrigin : GLint;
typedef enum GLKTextureInfoOrigin GLKTextureInfoOrigin;

enum API_AVAILABLE(macos(10.8)) GLKTextureInfoOrigin : GLint {
    GLKTextureInfoOriginUnknown = 0,
    GLKTextureInfoOriginTopLeft,
    GLKTextureInfoOriginBottomLeft
};

API_DEPRECATED("No longer supported.", macos(10.8, 10.14))
@interface GLKTextureInfo : NSObject <NSCopying> {
@private
    GLuint name;
    GLenum target;
    GLuint width;
    GLuint height;
    GLuint depth;
    GLKTextureInfoAlphaState alphaState;
    GLKTextureInfoOrigin textureOrigin;
    BOOL containsMipmaps;
    GLuint mimapLevelCount;
    GLuint arrayLength;
}
@property (readonly) GLuint name;
@property (readonly) GLenum target;
@property (readonly) GLuint width;
@property (readonly) GLuint height;
@property (readonly) GLuint depth;
@property (readonly) GLKTextureInfoAlphaState alphaState;
@property (readonly) GLKTextureInfoOrigin textureOrigin;
@property (readonly) BOOL containsMipmaps;
@property (readonly) GLuint mimapLevelCount;
@property (readonly) GLuint arrayLength;
@end

typedef void (^GLKTextureLoaderCallback)(GLKTextureInfo * _Nullable __strong, NSError * _Nullable);

API_DEPRECATED("No longer supported.", macos(10.8, 10.14))
@interface GLKTextureLoader : NSObject
+ (nullable GLKTextureInfo *)textureWithContentsOfFile:(nonnull NSString *)path options:(nullable NSDictionary<NSString *,NSNumber *> *)options error:(NSError * _Nullable * _Nullable)outError;
+ (nullable GLKTextureInfo *)textureWithContentsOfURL:(nonnull NSURL *)url options:(nullable NSDictionary<NSString *,NSNumber *> *)options error:(NSError * _Nullable * _Nullable)outError;
+ (nullable GLKTextureInfo *)textureWithName:(nonnull NSString *)name scaleFactor:(CGFloat)scaleFactor bundle:(nullable NSBundle *)bundle options:(nullable NSDictionary<NSString *,NSNumber *> *)options error:(NSError * _Nullable * _Nullable)outError;
+ (nullable GLKTextureInfo *)textureWithContentsOfData:(nonnull NSData *)data options:(nullable NSDictionary<NSString *,NSNumber *> *)options error:(NSError * _Nullable * _Nullable)outError;
+ (nullable GLKTextureInfo *)textureWithCGImage:(nonnull CGImageRef)cgImage options:(nullable NSDictionary<NSString *,NSNumber *> *)options error:(NSError * _Nullable * _Nullable)outError;
+ (nullable GLKTextureInfo *)cubeMapWithContentsOfFiles:(nonnull NSArray<id> *)paths options:(nullable NSDictionary<NSString *,NSNumber *> *)options error:(NSError * _Nullable * _Nullable)outError;
+ (nullable GLKTextureInfo *)cubeMapWithContentsOfFile:(nonnull NSString *)path options:(nullable NSDictionary<NSString *,NSNumber *> *)options error:(NSError * _Nullable * _Nullable)outError;
+ (nullable GLKTextureInfo *)cubeMapWithContentsOfURL:(nonnull NSURL *)url options:(nullable NSDictionary<NSString *,NSNumber *> *)options error:(NSError * _Nullable * _Nullable)outError;
- (nonnull instancetype)initWithShareContext:(nonnull NSOpenGLContext *)context;
- (void)textureWithContentsOfFile:(nonnull NSString *)path options:(nullable NSDictionary<NSString *,NSNumber *> *)options queue:(nullable dispatch_queue_t)queue completionHandler:(nonnull GLKTextureLoaderCallback)block;
- (void)textureWithContentsOfURL:(nonnull NSURL *)url options:(nullable NSDictionary<NSString *,NSNumber *> *)options queue:(nullable dispatch_queue_t)queue completionHandler:(nonnull GLKTextureLoaderCallback)block;
- (void)textureWithName:(nonnull NSString *)name scaleFactor:(CGFloat)scaleFactor bundle:(nullable NSBundle *)bundle options:(nullable NSDictionary<NSString *,NSNumber *> *)options queue:(nullable dispatch_queue_t)queue completionHandler:(nonnull GLKTextureLoaderCallback)block;
- (void)textureWithContentsOfData:(nonnull NSData *)data options:(nullable NSDictionary<NSString *,NSNumber *> *)options queue:(nullable dispatch_queue_t)queue completionHandler:(nonnull GLKTextureLoaderCallback)block;
- (void)textureWithCGImage:(nonnull CGImageRef)cgImage options:(nullable NSDictionary<NSString *,NSNumber *> *)options queue:(nullable dispatch_queue_t)queue completionHandler:(nonnull GLKTextureLoaderCallback)block;
- (void)cubeMapWithContentsOfFiles:(nonnull NSArray<id> *)paths options:(nullable NSDictionary<NSString *,NSNumber *> *)options queue:(nullable dispatch_queue_t)queue completionHandler:(nonnull GLKTextureLoaderCallback)block;
- (void)cubeMapWithContentsOfFile:(nonnull NSString *)path options:(nullable NSDictionary<NSString *,NSNumber *> *)options queue:(nullable dispatch_queue_t)queue completionHandler:(nonnull GLKTextureLoaderCallback)block;
- (void)cubeMapWithContentsOfURL:(nonnull NSURL *)url options:(nullable NSDictionary<NSString *,NSNumber *> *)options queue:(nullable dispatch_queue_t)queue completionHandler:(nonnull GLKTextureLoaderCallback)block;
@end

#ifdef __cplusplus
}
#endif
