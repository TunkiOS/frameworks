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
typedef NSString *MTKTextureLoaderError __attribute__((swift_wrapper(enum))) __attribute__((swift_name("MTKTextureLoader.Error")));

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern MTKTextureLoaderError MTKTextureLoaderErrorDomain API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern MTKTextureLoaderError MTKTextureLoaderErrorKey API_AVAILABLE(macos(10.11));
typedef NSString *MTKTextureLoaderOption __attribute__((swift_wrapper(enum))) __attribute__((swift_name("MTKTextureLoader.Option")));
__attribute__((visibility("default"))) extern MTKTextureLoaderOption MTKTextureLoaderOptionAllocateMipmaps API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern MTKTextureLoaderOption MTKTextureLoaderOptionGenerateMipmaps API_AVAILABLE(macos(10.12));
__attribute__((visibility("default"))) extern MTKTextureLoaderOption MTKTextureLoaderOptionSRGB API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern MTKTextureLoaderOption MTKTextureLoaderOptionTextureUsage API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern MTKTextureLoaderOption MTKTextureLoaderOptionTextureCPUCacheMode API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern MTKTextureLoaderOption MTKTextureLoaderOptionTextureStorageMode API_AVAILABLE(macos(10.12));
typedef NSString *MTKTextureLoaderCubeLayout __attribute__((swift_wrapper(enum))) __attribute__((swift_name("MTKTextureLoader.CubeLayout")));
__attribute__((visibility("default"))) extern MTKTextureLoaderOption MTKTextureLoaderOptionCubeLayout API_AVAILABLE(macos(10.12));
__attribute__((visibility("default"))) extern MTKTextureLoaderCubeLayout MTKTextureLoaderCubeLayoutVertical API_AVAILABLE(macos(10.12));
typedef NSString *MTKTextureLoaderOrigin __attribute__((swift_wrapper(enum))) __attribute__((swift_name("MTKTextureLoader.Origin")));
__attribute__((visibility("default"))) extern MTKTextureLoaderOption MTKTextureLoaderOptionOrigin API_AVAILABLE(macos(10.12));
__attribute__((visibility("default"))) extern MTKTextureLoaderOrigin MTKTextureLoaderOriginTopLeft API_AVAILABLE(macos(10.12));
__attribute__((visibility("default"))) extern MTKTextureLoaderOrigin MTKTextureLoaderOriginBottomLeft API_AVAILABLE(macos(10.12));
__attribute__((visibility("default"))) extern MTKTextureLoaderOrigin MTKTextureLoaderOriginFlippedVertically API_AVAILABLE(macos(10.12));
__attribute__((visibility("default"))) extern MTKTextureLoaderOption MTKTextureLoaderOptionLoadAsArray API_AVAILABLE(macos(14.0));
typedef void (^MTKTextureLoaderCallback)(id<MTLTexture> _Nullable __strong, NSError * _Nullable) __attribute__((swift_name("MTKTextureLoader.Callback")));
typedef void (^MTKTextureLoaderArrayCallback)(NSArray<id<MTLTexture>> * _Nonnull __strong, NSError * _Nullable) __attribute__((swift_name("MTKTextureLoader.ArrayCallback"))) API_AVAILABLE(macos(10.12));

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface MTKTextureLoader : NSObject
@property (readonly, nonatomic, nonnull) id<MTLDevice> device;
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device;
- (void)newTextureWithContentsOfURL:(nonnull NSURL *)URL options:(nullable NSDictionary<MTKTextureLoaderOption,id> *)options completionHandler:(nonnull MTKTextureLoaderCallback)completionHandler;
- (void)newTextureWithName:(nonnull NSString *)name scaleFactor:(CGFloat)scaleFactor bundle:(nullable NSBundle *)bundle options:(nullable NSDictionary<MTKTextureLoaderOption,id> *)options completionHandler:(nonnull MTKTextureLoaderCallback)completionHandler API_AVAILABLE(macos(10.12));
- (void)newTextureWithName:(nonnull NSString *)name scaleFactor:(CGFloat)scaleFactor displayGamut:(NSDisplayGamut)displayGamut bundle:(nullable NSBundle *)bundle options:(nullable NSDictionary<MTKTextureLoaderOption,id> *)options completionHandler:(nonnull MTKTextureLoaderCallback)completionHandler API_AVAILABLE(macos(10.12));
- (void)newTexturesWithContentsOfURLs:(nonnull NSArray<NSURL *> *)URLs options:(nullable NSDictionary<MTKTextureLoaderOption,id> *)options completionHandler:(nonnull MTKTextureLoaderArrayCallback)completionHandler API_AVAILABLE(macos(10.12));
- (void)newTexturesWithNames:(nonnull NSArray<NSString *> *)names scaleFactor:(CGFloat)scaleFactor bundle:(nullable NSBundle *)bundle options:(nullable NSDictionary<MTKTextureLoaderOption,id> *)options completionHandler:(nonnull MTKTextureLoaderArrayCallback)completionHandler API_AVAILABLE(macos(10.12));
- (void)newTexturesWithNames:(nonnull NSArray<NSString *> *)names scaleFactor:(CGFloat)scaleFactor displayGamut:(NSDisplayGamut)displayGamut bundle:(nullable NSBundle *)bundle options:(nullable NSDictionary<MTKTextureLoaderOption,id> *)options completionHandler:(nonnull MTKTextureLoaderArrayCallback)completionHandler API_AVAILABLE(macos(10.12));
- (void)newTextureWithData:(nonnull NSData *)data options:(nullable NSDictionary<MTKTextureLoaderOption,id> *)options completionHandler:(nonnull MTKTextureLoaderCallback)completionHandler;
- (void)newTextureWithCGImage:(nonnull CGImageRef)cgImage options:(nullable NSDictionary<MTKTextureLoaderOption,id> *)options completionHandler:(nonnull MTKTextureLoaderCallback)completionHandler;
- (void)newTextureWithMDLTexture:(nonnull MDLTexture *)texture options:(nullable NSDictionary<MTKTextureLoaderOption,id> *)options completionHandler:(nonnull MTKTextureLoaderCallback)completionHandler API_AVAILABLE(macos(10.12));
- (nullable id<MTLTexture>)newTextureWithContentsOfURL:(nonnull NSURL *)URL options:(nullable NSDictionary<MTKTextureLoaderOption,id> *)options error:(NSError * _Nullable * _Nullable)error;
- (NSArray<id<MTLTexture>> * _Nonnull)newTexturesWithContentsOfURLs:(nonnull NSArray<NSURL *> *)URLs options:(nullable NSDictionary<MTKTextureLoaderOption,id> *)options error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.12));
- (nullable id<MTLTexture>)newTextureWithData:(nonnull NSData *)data options:(nullable NSDictionary<MTKTextureLoaderOption,id> *)options error:(NSError * _Nullable * _Nullable)error;
- (nullable id<MTLTexture>)newTextureWithCGImage:(nonnull CGImageRef)cgImage options:(nullable NSDictionary<MTKTextureLoaderOption,id> *)options error:(NSError * _Nullable * _Nullable)error;
- (nullable id<MTLTexture>)newTextureWithMDLTexture:(nonnull MDLTexture *)texture options:(nullable NSDictionary<MTKTextureLoaderOption,id> *)options error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.12));
- (nullable id<MTLTexture>)newTextureWithName:(nonnull NSString *)name scaleFactor:(CGFloat)scaleFactor bundle:(nullable NSBundle *)bundle options:(nullable NSDictionary<MTKTextureLoaderOption,id> *)options error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.12));
- (nullable id<MTLTexture>)newTextureWithName:(nonnull NSString *)name scaleFactor:(CGFloat)scaleFactor displayGamut:(NSDisplayGamut)displayGamut bundle:(nullable NSBundle *)bundle options:(nullable NSDictionary<MTKTextureLoaderOption,id> *)options error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.12));
@end

#ifdef __cplusplus
}
#endif
