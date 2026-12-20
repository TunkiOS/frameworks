#pragma once
#import <SpriteKit/SpriteKitBase.h>
#import <SpriteKit/SKTexture.h>
/// A texture whose pixel data can be rewritten by the app at runtime.
SK_EXPORT API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10)) @interface SKMutableTexture : SKTexture
/// Initializes a mutable texture with the given size in pixels.
- (instancetype)initWithSize:(CGSize)size;
/// Creates a mutable texture with the given size in pixels.
+ (instancetype)mutableTextureWithSize:(CGSize)size;
/// Initializes a mutable texture with the given size in pixels and a pixel format code.
- (instancetype)initWithSize:(CGSize)size pixelFormat:(int)format;
/// Calls the block with a writable pixel buffer and its length in bytes so the contents can be changed.
- (void)modifyPixelDataWithBlock:(void (^)(void *pixelData, size_t lengthInBytes))block;
@end
