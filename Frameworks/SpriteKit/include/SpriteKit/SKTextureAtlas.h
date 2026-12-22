#pragma once
#import <Foundation/Foundation.h>
#import <SpriteKit/SKTexture.h>
NS_ASSUME_NONNULL_BEGIN
/// A set of images packed onto one sheet, each one available as its own texture by name.
/// See https://developer.apple.com/documentation/spritekit/sktextureatlas
SK_EXPORT @interface SKTextureAtlas : NSObject <NSSecureCoding>
/// Opens the atlas folder of this name in the app's resources: a compiled `.atlasc` if there is one, otherwise a `.atlas` folder of loose images. A name that matches nothing gives an empty atlas.
+ (instancetype)atlasNamed:(NSString *)name;
/// Makes an atlas from a dictionary whose keys are texture names and whose values are images, image file names or image URLs.
+ (instancetype)atlasWithDictionary:(NSDictionary<NSString*, id> *)properties API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// The texture with this name, which is the image's file name without extension or scale suffix. A name the atlas lacks gives a placeholder texture.
- (SKTexture *)textureNamed:(NSString *)name;
/// Calls the handler once the atlases are ready to draw. Ours are packed when they are made, so the handler runs before this method returns.
+ (void)preloadTextureAtlases:(NSArray<SKTextureAtlas*> *)textureAtlases withCompletionHandler:(void(^)(void))completionHandler;
/// Opens the atlases with these names and passes the ones found to the handler, with an error if any name was missing. Runs the handler before returning.
+ (void)preloadTextureAtlasesNamed:(NSArray<NSString *> *)atlasNames withCompletionHandler:(void (^)(NSError * __nullable error, NSArray<SKTextureAtlas *> *foundAtlases))completionHandler API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Calls the handler once this atlas is ready to draw; as it is already packed, the handler runs before this method returns.
- (void)preloadWithCompletionHandler:(void(^)(void))completionHandler;
/// The names of every texture in the atlas, in sorted order.
@property (nonatomic, readonly) NSArray<NSString*> *textureNames;
@end
NS_ASSUME_NONNULL_END
