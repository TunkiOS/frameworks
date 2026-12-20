#pragma once
#import <SpriteKit/SKNode.h>
#import <SpriteKit/SKShader.h>
#import <SpriteKit/SpriteKitBase.h>
#import <SpriteKit/SKTileSet.h>
NS_ASSUME_NONNULL_BEGIN
/// The tile map node class.
SK_EXPORT API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12)) @interface SKTileMapNode : SKNode <NSCopying, NSSecureCoding>
/// Class method: tile map node with tile set columns rows tile size.
+ (instancetype)tileMapNodeWithTileSet:(SKTileSet *)tileSet columns:(NSUInteger)columns rows:(NSUInteger)rows tileSize:(CGSize)tileSize;
/// Class method: tile map node with tile set columns rows tile size fill with tile group.
+ (instancetype)tileMapNodeWithTileSet:(SKTileSet *)tileSet columns:(NSUInteger)columns rows:(NSUInteger)rows tileSize:(CGSize)tileSize fillWithTileGroup:(SKTileGroup *)tileGroup;
/// Class method: tile map node with tile set columns rows tile size tile group layout.
+ (instancetype)tileMapNodeWithTileSet:(SKTileSet *)tileSet columns:(NSUInteger)columns rows:(NSUInteger)rows tileSize:(CGSize)tileSize tileGroupLayout:(NSArray<SKTileGroup *> *)tileGroupLayout;
/// Instance method: init with tile set columns rows tile size.
- (instancetype)initWithTileSet:(SKTileSet *)tileSet columns:(NSUInteger)columns rows:(NSUInteger)rows tileSize:(CGSize)tileSize;
/// Instance method: init with tile set columns rows tile size fill with tile group.
- (instancetype)initWithTileSet:(SKTileSet *)tileSet columns:(NSUInteger)columns rows:(NSUInteger)rows tileSize:(CGSize)tileSize fillWithTileGroup:(SKTileGroup *)tileGroup;
/// Instance method: init with tile set columns rows tile size tile group layout.
- (instancetype)initWithTileSet:(SKTileSet *)tileSet columns:(NSUInteger)columns rows:(NSUInteger)rows tileSize:(CGSize)tileSize tileGroupLayout:(NSArray<SKTileGroup *> *)tileGroupLayout;
/// The number of columns.
@property (nonatomic) NSUInteger numberOfColumns;
/// The number of rows.
@property (nonatomic) NSUInteger numberOfRows;
/// The tile size.
@property (nonatomic) CGSize tileSize;
/// The map size (read only).
@property (nonatomic, readonly) CGSize mapSize;
/// The tile set.
@property (nonatomic) SKTileSet *tileSet;
/// The color blend factor.
@property (nonatomic) CGFloat colorBlendFactor;
/// The color.
@property (nonatomic, retain) SKColor *color;
/// The blend mode.
@property (nonatomic) SKBlendMode blendMode;
/// The anchor point.
@property (nonatomic) CGPoint anchorPoint;
/// The shader.
@property (nonatomic, retain, nullable) SKShader *shader;
/// The attribute values.
@property (nonatomic, nonnull, copy) NSDictionary<NSString *, SKAttributeValue *> *attributeValues API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Instance method: value for attribute named.
- (nullable SKAttributeValue*)valueForAttributeNamed:(nonnull NSString *)key API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Instance method: set value for attribute named for attribute.
- (void)setValue:(SKAttributeValue*)value forAttributeNamed:(nonnull NSString *)key NS_SWIFT_NAME(setValue(_:forAttribute:)) API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// The lighting bit mask.
@property (nonatomic) uint32_t lightingBitMask;
/// Whether enable automapping.
@property (nonatomic) BOOL enableAutomapping;
/// Instance method: fill with tile group.
- (void)fillWithTileGroup:(nullable SKTileGroup *)tileGroup;
/// Instance method: tile definition at column row.
- (nullable SKTileDefinition *)tileDefinitionAtColumn:(NSUInteger)column row:(NSUInteger)row;
/// Instance method: tile group at column row.
- (nullable SKTileGroup *)tileGroupAtColumn:(NSUInteger)column row:(NSUInteger)row;
/// Instance method: set tile group for column row.
- (void)setTileGroup:(nullable SKTileGroup *)tileGroup forColumn:(NSUInteger)column row:(NSUInteger)row;
/// Instance method: set tile group and tile definition for column row.
- (void)setTileGroup:(SKTileGroup *)tileGroup andTileDefinition:(SKTileDefinition *)tileDefinition forColumn:(NSUInteger)column row:(NSUInteger)row;
/// Instance method: tile column index from position.
- (NSUInteger)tileColumnIndexFromPosition:(CGPoint)position;
/// Instance method: tile row index from position.
- (NSUInteger)tileRowIndexFromPosition:(CGPoint)position;
/// Instance method: center of tile at column row.
- (CGPoint)centerOfTileAtColumn:(NSUInteger)column row:(NSUInteger)row;
@end
NS_ASSUME_NONNULL_END
