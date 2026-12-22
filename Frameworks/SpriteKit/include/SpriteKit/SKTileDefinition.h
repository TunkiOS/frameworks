#pragma once
#import <SpriteKit/SKNode.h>
#import <SpriteKit/SpriteKitBase.h>
NS_ASSUME_NONNULL_BEGIN
/// How far a tile's picture is turned when drawn, in quarter turns.
typedef NS_ENUM(NSUInteger, SKTileDefinitionRotation) {
    /// Not turned.
    SKTileDefinitionRotation0 = 0,
    /// Turned a quarter turn.
    SKTileDefinitionRotation90,
    /// Turned a half turn.
    SKTileDefinitionRotation180,
    /// Turned three quarter turns.
    SKTileDefinitionRotation270
} NS_ENUM_AVAILABLE(10_12, 10_0);
/// One picture a tile map can place in a cell: its texture or animation frames, size, orientation and weight.
/// See https://developer.apple.com/documentation/spritekit/sktiledefinition
SK_EXPORT API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12)) @interface SKTileDefinition : NSObject <NSCopying, NSSecureCoding>
/// Class form of `initWithTexture:`.
+ (instancetype)tileDefinitionWithTexture:(SKTexture *)texture;
/// Class form of `initWithTexture:size:`.
+ (instancetype)tileDefinitionWithTexture:(SKTexture *)texture size:(CGSize)size;
/// Class form of `initWithTexture:normalTexture:size:`.
+ (instancetype)tileDefinitionWithTexture:(SKTexture *)texture normalTexture:(SKTexture *)normalTexture size:(CGSize)size;
/// Class form of `initWithTextures:size:timePerFrame:`.
+ (instancetype)tileDefinitionWithTextures:(NSArray<SKTexture *> *)textures size:(CGSize)size timePerFrame:(CGFloat)timePerFrame;
/// Class form of `initWithTextures:normalTextures:size:timePerFrame:`.
+ (instancetype)tileDefinitionWithTextures:(NSArray<SKTexture *> *)textures normalTextures:(NSArray<SKTexture *> *)normalTextures size:(CGSize)size timePerFrame:(CGFloat)timePerFrame;
/// Makes a still tile from one texture, at the texture's size.
- (instancetype)initWithTexture:(SKTexture *)texture;
/// Makes a still tile from one texture, drawn at the size in points.
- (instancetype)initWithTexture:(SKTexture *)texture size:(CGSize)size;
/// Makes a still tile from a texture and its normal map, drawn at the size in points.
- (instancetype)initWithTexture:(SKTexture *)texture normalTexture:(SKTexture *)normalTexture size:(CGSize)size;
/// Makes an animated tile that shows the textures in turn, each for `timePerFrame` seconds, drawn at the size in points.
- (instancetype)initWithTextures:(NSArray<SKTexture *>*)textures size:(CGSize)size timePerFrame:(CGFloat)timePerFrame;
/// Makes an animated tile from frames and their normal maps, each frame shown for `timePerFrame` seconds.
- (instancetype)initWithTextures:(NSArray<SKTexture *>*)textures normalTextures:(NSArray<SKTexture *> *)normalTextures size:(CGSize)size timePerFrame:(CGFloat)timePerFrame;
/// The tile's frames; with more than one the tile animates through them.
@property (nonatomic, copy) NSArray<SKTexture *> *textures;
/// Normal maps for lighting, one for each frame.
@property (nonatomic, copy) NSArray<SKTexture *> *normalTextures;
/// A dictionary the program can use to keep its own data with the definition.
@property (nonatomic, retain, nullable) NSMutableDictionary *userData;
/// A name for the program's use.
@property (nonatomic, copy, nullable) NSString *name;
/// The size the tile is drawn at, in points.
@property (nonatomic) CGSize size;
/// How long each frame of an animated tile stays up, in seconds.
@property (nonatomic) CGFloat timePerFrame;
/// How often this definition is picked compared with the others of its rule when a tile group fills a cell; 1 by default.
@property (nonatomic) NSUInteger placementWeight;
/// How far the picture is turned when drawn.
@property (nonatomic) SKTileDefinitionRotation rotation;
/// Whether the picture is drawn upside down.
@property (nonatomic) BOOL flipVertically;
/// Whether the picture is drawn mirrored left to right.
@property (nonatomic) BOOL flipHorizontally;
@end
NS_ASSUME_NONNULL_END
