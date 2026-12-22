#pragma once
#import <SpriteKit/SpriteKitBase.h>
#import <SpriteKit/SKTexture.h>
/// A texture the program draws into by writing its pixel bytes directly.
/// Its pixels are four bytes each (red, green, blue, alpha), rows from the top, and start transparent.
SK_EXPORT API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10)) @interface SKMutableTexture : SKTexture
/// Makes a transparent texture of the size, in pixels, rounded up; nil when the size is empty.
- (instancetype)initWithSize:(CGSize)size;
/// Class form of `initWithSize:`.
+ (instancetype)mutableTextureWithSize:(CGSize)size;
/// Makes a transparent texture of the size, in pixels. The format code is accepted but not used: pixels are always four 8-bit channels.
- (instancetype)initWithSize:(CGSize)size pixelFormat:(int)format;
/// Runs the block with the texture's pixel bytes and their count; what the block writes is shown the next time the texture is drawn.
- (void)modifyPixelDataWithBlock:(void (^)(void *pixelData, size_t lengthInBytes))block;
@end
