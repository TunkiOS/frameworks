#pragma once
#import <Foundation/Foundation.h>
#import <SpriteKit/SKTexture.h>
NS_ASSUME_NONNULL_BEGIN
/// The texture atlas class.
SK_EXPORT @interface SKTextureAtlas : NSObject <NSSecureCoding>
/// Class method: atlas named.
+ (instancetype)atlasNamed:(NSString *)name;
/// Class method: atlas with dictionary.
+ (instancetype)atlasWithDictionary:(NSDictionary<NSString*, id> *)properties API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Instance method: texture named.
- (SKTexture *)textureNamed:(NSString *)name;
/// Class method: preload texture atlases with completion handler.
+ (void)preloadTextureAtlases:(NSArray<SKTextureAtlas*> *)textureAtlases withCompletionHandler:(void(^)(void))completionHandler;
/// Class method: preload texture atlases named with completion handler.
+ (void)preloadTextureAtlasesNamed:(NSArray<NSString *> *)atlasNames withCompletionHandler:(void (^)(NSError * __nullable error, NSArray<SKTextureAtlas *> *foundAtlases))completionHandler API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Instance method: preload with completion handler.
- (void)preloadWithCompletionHandler:(void(^)(void))completionHandler;
/// The texture names (read only).
@property (nonatomic, readonly) NSArray<NSString*> *textureNames;
@end
NS_ASSUME_NONNULL_END
