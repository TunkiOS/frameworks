#pragma once
#import <SpriteKit/SKNode.h>
#import <SpriteKit/SpriteKitBase.h>
NS_ASSUME_NONNULL_BEGIN
/// Rotations that can be applied to a tile, in 90 degree steps.
typedef NS_ENUM(NSUInteger, SKTileDefinitionRotation) {
    /// No rotation.
    SKTileDefinitionRotation0 = 0,
    /// Rotated 90 degrees.
    SKTileDefinitionRotation90,
    /// Rotated 180 degrees.
    SKTileDefinitionRotation180,
    /// Rotated 270 degrees.
    SKTileDefinitionRotation270
} NS_ENUM_AVAILABLE(10_12, 10_0);
/// Describes one appearance of a tile: its textures, size and orientation.
SK_EXPORT API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12)) @interface SKTileDefinition : NSObject <NSCopying, NSSecureCoding>
/// Creates a tile definition from one texture, sized to match the texture.
+ (instancetype)tileDefinitionWithTexture:(SKTexture *)texture;
/// Creates a tile definition from one texture with an explicit size in points.
+ (instancetype)tileDefinitionWithTexture:(SKTexture *)texture size:(CGSize)size;
/// Creates a tile definition from a texture and a matching normal-map texture, with an explicit size.
+ (instancetype)tileDefinitionWithTexture:(SKTexture *)texture normalTexture:(SKTexture *)normalTexture size:(CGSize)size;
/// Creates an animated tile definition that cycles through the textures, spending the given number of seconds on each.
+ (instancetype)tileDefinitionWithTextures:(NSArray<SKTexture *> *)textures size:(CGSize)size timePerFrame:(CGFloat)timePerFrame;
/// Creates an animated tile definition from parallel arrays of textures and normal-map textures.
+ (instancetype)tileDefinitionWithTextures:(NSArray<SKTexture *> *)textures normalTextures:(NSArray<SKTexture *> *)normalTextures size:(CGSize)size timePerFrame:(CGFloat)timePerFrame;
/// Initializes a tile definition from one texture, sized to match the texture.
- (instancetype)initWithTexture:(SKTexture *)texture;
/// Initializes a tile definition from one texture with an explicit size in points.
- (instancetype)initWithTexture:(SKTexture *)texture size:(CGSize)size;
/// Initializes a tile definition from a texture and a matching normal-map texture, with an explicit size.
- (instancetype)initWithTexture:(SKTexture *)texture normalTexture:(SKTexture *)normalTexture size:(CGSize)size;
/// Initializes an animated tile definition that cycles through the textures, spending the given number of seconds on each.
- (instancetype)initWithTextures:(NSArray<SKTexture *>*)textures size:(CGSize)size timePerFrame:(CGFloat)timePerFrame;
/// Initializes an animated tile definition from parallel arrays of textures and normal-map textures.
- (instancetype)initWithTextures:(NSArray<SKTexture *>*)textures normalTextures:(NSArray<SKTexture *> *)normalTextures size:(CGSize)size timePerFrame:(CGFloat)timePerFrame;
/// The frames drawn for this tile; more than one makes the tile animated.
@property (nonatomic, copy) NSArray<SKTexture *> *textures;
/// Normal-map textures used for lighting, matching the frames in the texture array.
@property (nonatomic, copy) NSArray<SKTexture *> *normalTextures;
/// A dictionary for arbitrary data that you attach to the definition.
@property (nonatomic, retain, nullable) NSMutableDictionary *userData;
/// An optional name for identifying the definition.
@property (nonatomic, copy, nullable) NSString *name;
/// The size of the tile, in points.
@property (nonatomic) CGSize size;
/// How long each frame of an animated tile is shown, in seconds.
@property (nonatomic) CGFloat timePerFrame;
/// A relative weight used when a tile group picks randomly among several definitions; a higher value makes this one more likely.
@property (nonatomic) NSUInteger placementWeight;
/// The rotation applied to the tile when drawn.
@property (nonatomic) SKTileDefinitionRotation rotation;
/// Whether the tile is mirrored top to bottom.
@property (nonatomic) BOOL flipVertically;
/// Whether the tile is mirrored left to right.
@property (nonatomic) BOOL flipHorizontally;
@end
NS_ASSUME_NONNULL_END
