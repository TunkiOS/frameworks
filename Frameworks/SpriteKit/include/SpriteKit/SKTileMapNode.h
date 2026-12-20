#pragma once
#import <SpriteKit/SKNode.h>
#import <SpriteKit/SKShader.h>
#import <SpriteKit/SpriteKitBase.h>
#import <SpriteKit/SKTileSet.h>
NS_ASSUME_NONNULL_BEGIN
/// A node that draws a rectangular grid of tiles taken from a tile set.
SK_EXPORT API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12)) @interface SKTileMapNode : SKNode <NSCopying, NSSecureCoding>
/// Creates an empty tile map with the given tile set, grid dimensions and tile size in points.
+ (instancetype)tileMapNodeWithTileSet:(SKTileSet *)tileSet columns:(NSUInteger)columns rows:(NSUInteger)rows tileSize:(CGSize)tileSize;
/// Creates a tile map of the given dimensions with every cell filled using one tile group.
+ (instancetype)tileMapNodeWithTileSet:(SKTileSet *)tileSet columns:(NSUInteger)columns rows:(NSUInteger)rows tileSize:(CGSize)tileSize fillWithTileGroup:(SKTileGroup *)tileGroup;
/// Creates a tile map whose cells are filled from a flat array of tile groups, one per cell.
+ (instancetype)tileMapNodeWithTileSet:(SKTileSet *)tileSet columns:(NSUInteger)columns rows:(NSUInteger)rows tileSize:(CGSize)tileSize tileGroupLayout:(NSArray<SKTileGroup *> *)tileGroupLayout;
/// Initializes an empty tile map with the given tile set, grid dimensions and tile size in points.
- (instancetype)initWithTileSet:(SKTileSet *)tileSet columns:(NSUInteger)columns rows:(NSUInteger)rows tileSize:(CGSize)tileSize;
/// Initializes a tile map of the given dimensions with every cell filled using one tile group.
- (instancetype)initWithTileSet:(SKTileSet *)tileSet columns:(NSUInteger)columns rows:(NSUInteger)rows tileSize:(CGSize)tileSize fillWithTileGroup:(SKTileGroup *)tileGroup;
/// Initializes a tile map whose cells are filled from a flat array of tile groups, one per cell.
- (instancetype)initWithTileSet:(SKTileSet *)tileSet columns:(NSUInteger)columns rows:(NSUInteger)rows tileSize:(CGSize)tileSize tileGroupLayout:(NSArray<SKTileGroup *> *)tileGroupLayout;
/// The number of tile columns in the grid.
@property (nonatomic) NSUInteger numberOfColumns;
/// The number of tile rows in the grid.
@property (nonatomic) NSUInteger numberOfRows;
/// The size of one tile cell, in points.
@property (nonatomic) CGSize tileSize;
/// The total size of the map in points, derived from the tile size and the grid dimensions.
@property (nonatomic, readonly) CGSize mapSize;
/// The tile set that supplies the tile groups and definitions used by this map.
@property (nonatomic) SKTileSet *tileSet;
/// How strongly the map's color is mixed into the tile textures, from 0.0 (not at all) to 1.0 (fully).
@property (nonatomic) CGFloat colorBlendFactor;
/// The color blended with the tile textures according to the color blend factor.
@property (nonatomic, retain) SKColor *color;
/// How the map's rendered output is composited with what is already drawn.
@property (nonatomic) SKBlendMode blendMode;
/// The point of the map, in unit coordinates, that sits at the node's position.
@property (nonatomic) CGPoint anchorPoint;
/// A custom shader applied when drawing the tiles, or nil for the default rendering.
@property (nonatomic, retain, nullable) SKShader *shader;
/// The per-node values supplied to the custom shader, keyed by attribute name.
@property (nonatomic, nonnull, copy) NSDictionary<NSString *, SKAttributeValue *> *attributeValues API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Returns the shader attribute value stored under the given name, or nil if none is set.
- (nullable SKAttributeValue*)valueForAttributeNamed:(nonnull NSString *)key API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Stores a shader attribute value under the given name.
- (void)setValue:(SKAttributeValue*)value forAttributeNamed:(nonnull NSString *)key NS_SWIFT_NAME(setValue(_:forAttribute:)) API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// A mask that selects which light nodes illuminate this map.
@property (nonatomic) uint32_t lightingBitMask;
/// Whether placing a tile group automatically picks the matching edge and corner tiles from adjacent cells.
@property (nonatomic) BOOL enableAutomapping;
/// Fills every cell with the given tile group, or clears all cells when nil.
- (void)fillWithTileGroup:(nullable SKTileGroup *)tileGroup;
/// Returns the tile definition shown at a cell, or nil if the cell is empty.
- (nullable SKTileDefinition *)tileDefinitionAtColumn:(NSUInteger)column row:(NSUInteger)row;
/// Returns the tile group assigned to a cell, or nil if the cell is empty.
- (nullable SKTileGroup *)tileGroupAtColumn:(NSUInteger)column row:(NSUInteger)row;
/// Assigns a tile group to a cell, or clears the cell when nil.
- (void)setTileGroup:(nullable SKTileGroup *)tileGroup forColumn:(NSUInteger)column row:(NSUInteger)row;
/// Assigns a tile group to a cell and chooses which of its tile definitions is displayed there.
- (void)setTileGroup:(SKTileGroup *)tileGroup andTileDefinition:(SKTileDefinition *)tileDefinition forColumn:(NSUInteger)column row:(NSUInteger)row;
/// Returns the column index of the cell that contains a point in the map's coordinate space.
- (NSUInteger)tileColumnIndexFromPosition:(CGPoint)position;
/// Returns the row index of the cell that contains a point in the map's coordinate space.
- (NSUInteger)tileRowIndexFromPosition:(CGPoint)position;
/// Returns the center of a cell in the map's coordinate space.
- (CGPoint)centerOfTileAtColumn:(NSUInteger)column row:(NSUInteger)row;
@end
NS_ASSUME_NONNULL_END
