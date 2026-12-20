#pragma once
#import <SpriteKit/SKNode.h>
#import <SpriteKit/SpriteKitBase.h>
NS_ASSUME_NONNULL_BEGIN
/// A set of related constants.
typedef NS_ENUM(NSUInteger, SKTileDefinitionRotation) {
    /// Tile definition rotation0.
    SKTileDefinitionRotation0 = 0,
    /// Tile definition rotation90.
    SKTileDefinitionRotation90,
    /// Tile definition rotation180.
    SKTileDefinitionRotation180,
    /// Tile definition rotation270.
    SKTileDefinitionRotation270
} NS_ENUM_AVAILABLE(10_12, 10_0);
/// The tile definition class.
SK_EXPORT API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12)) @interface SKTileDefinition : NSObject <NSCopying, NSSecureCoding>
/// Class method: tile definition with texture.
+ (instancetype)tileDefinitionWithTexture:(SKTexture *)texture;
/// Class method: tile definition with texture size.
+ (instancetype)tileDefinitionWithTexture:(SKTexture *)texture size:(CGSize)size;
/// Class method: tile definition with texture normal texture size.
+ (instancetype)tileDefinitionWithTexture:(SKTexture *)texture normalTexture:(SKTexture *)normalTexture size:(CGSize)size;
/// Class method: tile definition with textures size time per frame.
+ (instancetype)tileDefinitionWithTextures:(NSArray<SKTexture *> *)textures size:(CGSize)size timePerFrame:(CGFloat)timePerFrame;
/// Class method: tile definition with textures normal textures size time per frame.
+ (instancetype)tileDefinitionWithTextures:(NSArray<SKTexture *> *)textures normalTextures:(NSArray<SKTexture *> *)normalTextures size:(CGSize)size timePerFrame:(CGFloat)timePerFrame;
/// Instance method: init with texture.
- (instancetype)initWithTexture:(SKTexture *)texture;
/// Instance method: init with texture size.
- (instancetype)initWithTexture:(SKTexture *)texture size:(CGSize)size;
/// Instance method: init with texture normal texture size.
- (instancetype)initWithTexture:(SKTexture *)texture normalTexture:(SKTexture *)normalTexture size:(CGSize)size;
/// Instance method: init with textures size time per frame.
- (instancetype)initWithTextures:(NSArray<SKTexture *>*)textures size:(CGSize)size timePerFrame:(CGFloat)timePerFrame;
/// Instance method: init with textures normal textures size time per frame.
- (instancetype)initWithTextures:(NSArray<SKTexture *>*)textures normalTextures:(NSArray<SKTexture *> *)normalTextures size:(CGSize)size timePerFrame:(CGFloat)timePerFrame;
/// The textures.
@property (nonatomic, copy) NSArray<SKTexture *> *textures;
/// The normal textures.
@property (nonatomic, copy) NSArray<SKTexture *> *normalTextures;
/// The user data.
@property (nonatomic, retain, nullable) NSMutableDictionary *userData;
/// The name.
@property (nonatomic, copy, nullable) NSString *name;
/// The size.
@property (nonatomic) CGSize size;
/// The time per frame.
@property (nonatomic) CGFloat timePerFrame;
/// The placement weight.
@property (nonatomic) NSUInteger placementWeight;
/// The rotation.
@property (nonatomic) SKTileDefinitionRotation rotation;
/// Whether flip vertically.
@property (nonatomic) BOOL flipVertically;
/// Whether flip horizontally.
@property (nonatomic) BOOL flipHorizontally;
@end
NS_ASSUME_NONNULL_END
