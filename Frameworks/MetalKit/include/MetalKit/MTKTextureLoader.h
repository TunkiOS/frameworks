#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <MetalKit/MTKDefines.h>
#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <AppKit/NSGraphics.h>

@protocol MTLDevice;
@protocol MTLTexture;
@class MDLTexture;
/// The domain of the errors of loading textures, and the key of what they say.
typedef NSString *MTKTextureLoaderError __attribute__((swift_wrapper(enum))) __attribute__((swift_name("MTKTextureLoader.Error")));

#ifdef __cplusplus
extern "C" {
#endif

/// The domain of errors from loading textures.
__attribute__((visibility("default"))) extern MTKTextureLoaderError MTKTextureLoaderErrorDomain API_AVAILABLE(macos(10.11));
/// What went wrong, as a string in the error's user info.
__attribute__((visibility("default"))) extern MTKTextureLoaderError MTKTextureLoaderErrorKey API_AVAILABLE(macos(10.11));
/// A key of the options that textures are loaded with.
typedef NSString *MTKTextureLoaderOption __attribute__((swift_wrapper(enum))) __attribute__((swift_name("MTKTextureLoader.Option")));
/// A Boolean: whether the texture has room for smaller levels, which the program fills.
__attribute__((visibility("default"))) extern MTKTextureLoaderOption MTKTextureLoaderOptionAllocateMipmaps API_AVAILABLE(macos(10.11));
/// A Boolean: whether the texture has smaller levels, made from the picture.
__attribute__((visibility("default"))) extern MTKTextureLoaderOption MTKTextureLoaderOptionGenerateMipmaps API_AVAILABLE(macos(10.12));
/// A Boolean: whether a picture from a file is read as sRGB. Without it the file says so.
__attribute__((visibility("default"))) extern MTKTextureLoaderOption MTKTextureLoaderOptionSRGB API_AVAILABLE(macos(10.11));
/// A number: the MTLTextureUsage of the texture, which is reading in shaders otherwise.
__attribute__((visibility("default"))) extern MTKTextureLoaderOption MTKTextureLoaderOptionTextureUsage API_AVAILABLE(macos(10.11));
/// A number: the MTLCPUCacheMode of the texture.
__attribute__((visibility("default"))) extern MTKTextureLoaderOption MTKTextureLoaderOptionTextureCPUCacheMode API_AVAILABLE(macos(10.11));
/// A number: the MTLStorageMode of the texture.
__attribute__((visibility("default"))) extern MTKTextureLoaderOption MTKTextureLoaderOptionTextureStorageMode API_AVAILABLE(macos(10.12));
/// How the faces of a cube lie in one picture.
typedef NSString *MTKTextureLoaderCubeLayout __attribute__((swift_wrapper(enum))) __attribute__((swift_name("MTKTextureLoader.CubeLayout")));
/// An MTKTextureLoaderCubeLayout: the picture has the faces of a cube, and becomes a cube texture.
__attribute__((visibility("default"))) extern MTKTextureLoaderOption MTKTextureLoaderOptionCubeLayout API_AVAILABLE(macos(10.12));
/// The six faces lie above each other.
__attribute__((visibility("default"))) extern MTKTextureLoaderCubeLayout MTKTextureLoaderCubeLayoutVertical API_AVAILABLE(macos(10.12));
/// Which corner of the picture the texture starts with.
typedef NSString *MTKTextureLoaderOrigin __attribute__((swift_wrapper(enum))) __attribute__((swift_name("MTKTextureLoader.Origin")));
/// An MTKTextureLoaderOrigin. Without it the texture starts with the picture's first row.
__attribute__((visibility("default"))) extern MTKTextureLoaderOption MTKTextureLoaderOptionOrigin API_AVAILABLE(macos(10.12));
/// The first row of the texture is the top one.
__attribute__((visibility("default"))) extern MTKTextureLoaderOrigin MTKTextureLoaderOriginTopLeft API_AVAILABLE(macos(10.12));
/// The first row of the texture is the bottom one.
__attribute__((visibility("default"))) extern MTKTextureLoaderOrigin MTKTextureLoaderOriginBottomLeft API_AVAILABLE(macos(10.12));
/// The rows are in the opposite order.
__attribute__((visibility("default"))) extern MTKTextureLoaderOrigin MTKTextureLoaderOriginFlippedVertically API_AVAILABLE(macos(10.12));
/// A Boolean: whether the texture is an array with the picture as its only slice.
__attribute__((visibility("default"))) extern MTKTextureLoaderOption MTKTextureLoaderOptionLoadAsArray API_AVAILABLE(macos(14.0));
/// What is called with a texture, or with the error.
typedef void (^MTKTextureLoaderCallback)(id<MTLTexture> _Nullable __strong, NSError * _Nullable) __attribute__((swift_name("MTKTextureLoader.Callback")));
/// What is called with several textures, NSNull in place of those that failed, and the last error.
typedef void (^MTKTextureLoaderArrayCallback)(NSArray<id<MTLTexture>> * _Nonnull __strong, NSError * _Nullable) __attribute__((swift_name("MTKTextureLoader.ArrayCallback"))) API_AVAILABLE(macos(10.12));

/// Makes Metal textures from picture files, images and the textures of Model I/O.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface MTKTextureLoader : NSObject
/// The device that the textures belong to.
@property (readonly, nonatomic, nonnull) id<MTLDevice> device;
- (nonnull instancetype)init __attribute__((unavailable));
/// A loader of textures of a device.
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device;
/// Loads a picture file without waiting. The handler is called on another thread.
- (void)newTextureWithContentsOfURL:(nonnull NSURL *)URL options:(nullable NSDictionary<MTKTextureLoaderOption,id> *)options completionHandler:(nonnull MTKTextureLoaderCallback)completionHandler;
/// Loads an image of a bundle, the main one without any, without waiting.
- (void)newTextureWithName:(nonnull NSString *)name scaleFactor:(CGFloat)scaleFactor bundle:(nullable NSBundle *)bundle options:(nullable NSDictionary<MTKTextureLoaderOption,id> *)options completionHandler:(nonnull MTKTextureLoaderCallback)completionHandler API_AVAILABLE(macos(10.12));
/// Loads an image of a bundle for a display's colors without waiting.
- (void)newTextureWithName:(nonnull NSString *)name scaleFactor:(CGFloat)scaleFactor displayGamut:(NSDisplayGamut)displayGamut bundle:(nullable NSBundle *)bundle options:(nullable NSDictionary<MTKTextureLoaderOption,id> *)options completionHandler:(nonnull MTKTextureLoaderCallback)completionHandler API_AVAILABLE(macos(10.12));
/// Loads several picture files without waiting.
- (void)newTexturesWithContentsOfURLs:(nonnull NSArray<NSURL *> *)URLs options:(nullable NSDictionary<MTKTextureLoaderOption,id> *)options completionHandler:(nonnull MTKTextureLoaderArrayCallback)completionHandler API_AVAILABLE(macos(10.12));
/// Loads several images of a bundle without waiting.
- (void)newTexturesWithNames:(nonnull NSArray<NSString *> *)names scaleFactor:(CGFloat)scaleFactor bundle:(nullable NSBundle *)bundle options:(nullable NSDictionary<MTKTextureLoaderOption,id> *)options completionHandler:(nonnull MTKTextureLoaderArrayCallback)completionHandler API_AVAILABLE(macos(10.12));
/// Loads several images of a bundle for a display's colors without waiting.
- (void)newTexturesWithNames:(nonnull NSArray<NSString *> *)names scaleFactor:(CGFloat)scaleFactor displayGamut:(NSDisplayGamut)displayGamut bundle:(nullable NSBundle *)bundle options:(nullable NSDictionary<MTKTextureLoaderOption,id> *)options completionHandler:(nonnull MTKTextureLoaderArrayCallback)completionHandler API_AVAILABLE(macos(10.12));
/// Loads a picture file that is in memory without waiting.
- (void)newTextureWithData:(nonnull NSData *)data options:(nullable NSDictionary<MTKTextureLoaderOption,id> *)options completionHandler:(nonnull MTKTextureLoaderCallback)completionHandler;
/// Loads an image without waiting.
- (void)newTextureWithCGImage:(nonnull CGImageRef)cgImage options:(nullable NSDictionary<MTKTextureLoaderOption,id> *)options completionHandler:(nonnull MTKTextureLoaderCallback)completionHandler;
/// Loads a texture of Model I/O without waiting.
- (void)newTextureWithMDLTexture:(nonnull MDLTexture *)texture options:(nullable NSDictionary<MTKTextureLoaderOption,id> *)options completionHandler:(nonnull MTKTextureLoaderCallback)completionHandler API_AVAILABLE(macos(10.12));
/// A texture from a picture file, labeled with the file's name.
- (nullable id<MTLTexture>)newTextureWithContentsOfURL:(nonnull NSURL *)URL options:(nullable NSDictionary<MTKTextureLoaderOption,id> *)options error:(NSError * _Nullable * _Nullable)error;
/// Textures from picture files, NSNull in place of those that failed, and the last error.
- (NSArray<id<MTLTexture>> * _Nonnull)newTexturesWithContentsOfURLs:(nonnull NSArray<NSURL *> *)URLs options:(nullable NSDictionary<MTKTextureLoaderOption,id> *)options error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.12));
/// A texture from a picture file that is in memory.
- (nullable id<MTLTexture>)newTextureWithData:(nonnull NSData *)data options:(nullable NSDictionary<MTKTextureLoaderOption,id> *)options error:(NSError * _Nullable * _Nullable)error;
/// A texture from an image, whose bytes are used as they are.
- (nullable id<MTLTexture>)newTextureWithCGImage:(nonnull CGImageRef)cgImage options:(nullable NSDictionary<MTKTextureLoaderOption,id> *)options error:(NSError * _Nullable * _Nullable)error;
/// A texture from one of Model I/O with 1, 2 or 4 channels.
- (nullable id<MTLTexture>)newTextureWithMDLTexture:(nonnull MDLTexture *)texture options:(nullable NSDictionary<MTKTextureLoaderOption,id> *)options error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.12));
/// A texture from an image of a bundle, the main one without any.
- (nullable id<MTLTexture>)newTextureWithName:(nonnull NSString *)name scaleFactor:(CGFloat)scaleFactor bundle:(nullable NSBundle *)bundle options:(nullable NSDictionary<MTKTextureLoaderOption,id> *)options error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.12));
/// A texture from an image of a bundle, for a display's colors.
- (nullable id<MTLTexture>)newTextureWithName:(nonnull NSString *)name scaleFactor:(CGFloat)scaleFactor displayGamut:(NSDisplayGamut)displayGamut bundle:(nullable NSBundle *)bundle options:(nullable NSDictionary<MTKTextureLoaderOption,id> *)options error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.12));
@end

#ifdef __cplusplus
}
#endif
