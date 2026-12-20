#pragma once
#import <Foundation/Foundation.h>
#import <SpriteKit/SKTexture.h>
NS_ASSUME_NONNULL_BEGIN
/// A collection of named textures packed together and loaded as a unit.
SK_EXPORT @interface SKTextureAtlas : NSObject <NSSecureCoding>
/// Returns the atlas with the given name from the app's resources.
+ (instancetype)atlasNamed:(NSString *)name;
/// Creates an atlas from a dictionary that maps texture names to image objects.
+ (instancetype)atlasWithDictionary:(NSDictionary<NSString*, id> *)properties API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Returns the texture in this atlas with the given name.
- (SKTexture *)textureNamed:(NSString *)name;
/// Loads the given atlases into memory in the background and calls the handler when done.
+ (void)preloadTextureAtlases:(NSArray<SKTextureAtlas*> *)textureAtlases withCompletionHandler:(void(^)(void))completionHandler;
/// Finds atlases by name and loads them in the background; the handler receives an error, if any, and the atlases that were found.
+ (void)preloadTextureAtlasesNamed:(NSArray<NSString *> *)atlasNames withCompletionHandler:(void (^)(NSError * __nullable error, NSArray<SKTextureAtlas *> *foundAtlases))completionHandler API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Loads this atlas into memory in the background and calls the handler when done.
- (void)preloadWithCompletionHandler:(void(^)(void))completionHandler;
/// The names of the textures contained in this atlas.
@property (nonatomic, readonly) NSArray<NSString*> *textureNames;
@end
NS_ASSUME_NONNULL_END
