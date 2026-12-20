#pragma once
#import <SpriteKit/SpriteKitBase.h>
#import <SpriteKit/SKTexture.h>
/// The mutable texture class.
SK_EXPORT API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10)) @interface SKMutableTexture : SKTexture
/// Instance method: init with size.
- (instancetype)initWithSize:(CGSize)size;
/// Class method: mutable texture with size.
+ (instancetype)mutableTextureWithSize:(CGSize)size;
/// Instance method: init with size pixel format.
- (instancetype)initWithSize:(CGSize)size pixelFormat:(int)format;
/// Instance method: modify pixel data with block.
- (void)modifyPixelDataWithBlock:(void (^)(void *pixelData, size_t lengthInBytes))block;
@end
