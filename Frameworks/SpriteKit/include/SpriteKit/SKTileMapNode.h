#pragma once
#import <SpriteKit/SKNode.h>
#import <SpriteKit/SKShader.h>
#import <SpriteKit/SpriteKitBase.h>
#import <SpriteKit/SKTileSet.h>
NS_ASSUME_NONNULL_BEGIN
/// A node that draws a grid of cells, each showing a tile from a tile set. The tile set's type decides whether the grid is square, isometric or hexagonal. Rows count up from the bottom.
/// See https://developer.apple.com/documentation/spritekit/sktilemapnode
SK_EXPORT API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12)) @interface SKTileMapNode : SKNode <NSCopying, NSSecureCoding>
/// Class form of `initWithTileSet:columns:rows:tileSize:`.
+ (instancetype)tileMapNodeWithTileSet:(SKTileSet *)tileSet columns:(NSUInteger)columns rows:(NSUInteger)rows tileSize:(CGSize)tileSize;
/// Class form of `initWithTileSet:columns:rows:tileSize:fillWithTileGroup:`.
+ (instancetype)tileMapNodeWithTileSet:(SKTileSet *)tileSet columns:(NSUInteger)columns rows:(NSUInteger)rows tileSize:(CGSize)tileSize fillWithTileGroup:(SKTileGroup *)tileGroup;
/// Class form of `initWithTileSet:columns:rows:tileSize:tileGroupLayout:`.
+ (instancetype)tileMapNodeWithTileSet:(SKTileSet *)tileSet columns:(NSUInteger)columns rows:(NSUInteger)rows tileSize:(CGSize)tileSize tileGroupLayout:(NSArray<SKTileGroup *> *)tileGroupLayout;
/// Makes a map of empty cells, with the cell size in points.
- (instancetype)initWithTileSet:(SKTileSet *)tileSet columns:(NSUInteger)columns rows:(NSUInteger)rows tileSize:(CGSize)tileSize;
/// Makes a map with every cell set to the tile group.
- (instancetype)initWithTileSet:(SKTileSet *)tileSet columns:(NSUInteger)columns rows:(NSUInteger)rows tileSize:(CGSize)tileSize fillWithTileGroup:(SKTileGroup *)tileGroup;
/// Makes a map whose cells take their groups from the list, one per cell, row by row starting with the top row.
- (instancetype)initWithTileSet:(SKTileSet *)tileSet columns:(NSUInteger)columns rows:(NSUInteger)rows tileSize:(CGSize)tileSize tileGroupLayout:(NSArray<SKTileGroup *> *)tileGroupLayout;
/// The number of cells across. Changing it keeps the cells that still fit.
@property (nonatomic) NSUInteger numberOfColumns;
/// The number of cells up. Changing it keeps the cells that still fit.
@property (nonatomic) NSUInteger numberOfRows;
/// The size of one cell, in points.
@property (nonatomic) CGSize tileSize;
/// The size of the whole grid, in points; zero when it has no columns or rows.
@property (nonatomic, readonly) CGSize mapSize;
/// The tile set the map's groups come from; its type picks the cell layout.
@property (nonatomic) SKTileSet *tileSet;
/// How far the tiles' colors are mixed toward `color`, from 0 (not at all) to 1 (fully).
@property (nonatomic) CGFloat colorBlendFactor;
/// The color the tiles are mixed toward by `colorBlendFactor`.
@property (nonatomic, retain) SKColor *color;
/// How the tiles' pixels are combined with what is already drawn behind them.
@property (nonatomic) SKBlendMode blendMode;
/// The point of the map placed at the node's position, as a fraction of its size; (0.5, 0.5), the center, by default.
@property (nonatomic) CGPoint anchorPoint;
/// A fragment shader for the tiles' pixels. Ours keeps it but does not draw with it yet.
@property (nonatomic, retain, nullable) SKShader *shader;
/// The values the map gives its shader's attributes, by attribute name.
@property (nonatomic, nonnull, copy) NSDictionary<NSString *, SKAttributeValue *> *attributeValues API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// The value the map gives the shader attribute of that name, or nil if none was set.
- (nullable SKAttributeValue*)valueForAttributeNamed:(nonnull NSString *)key API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Sets the value the map gives the shader attribute of that name.
- (void)setValue:(SKAttributeValue*)value forAttributeNamed:(nonnull NSString *)key NS_SWIFT_NAME(setValue(_:forAttribute:)) API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// The lights that shine on the tiles, by category mask. Ours keeps it but does not light tiles yet.
@property (nonatomic) uint32_t lightingBitMask;
/// Whether setting a cell's group picks the tile from the group's rules by which neighbouring cells hold the same group, so edges and corners join up. NO for a map made in code.
@property (nonatomic) BOOL enableAutomapping;
/// Sets every cell to the group, or empties every cell when it is nil.
- (void)fillWithTileGroup:(nullable SKTileGroup *)tileGroup;
/// The tile a cell shows, or nil for an empty cell.
- (nullable SKTileDefinition *)tileDefinitionAtColumn:(NSUInteger)column row:(NSUInteger)row;
/// The group set in a cell, or nil for an empty cell. Nil for every cell of a map loaded from a scene file, whose groups are not available.
- (nullable SKTileGroup *)tileGroupAtColumn:(NSUInteger)column row:(NSUInteger)row;
/// Sets a cell's group and lets the map choose the tile it shows; nil empties the cell.
- (void)setTileGroup:(nullable SKTileGroup *)tileGroup forColumn:(NSUInteger)column row:(NSUInteger)row;
/// Sets a cell's group and the exact tile it shows; automapping leaves that cell alone afterwards.
- (void)setTileGroup:(SKTileGroup *)tileGroup andTileDefinition:(SKTileDefinition *)tileDefinition forColumn:(NSUInteger)column row:(NSUInteger)row;
/// The column of the cell under a point in the node's coordinates; the nearest edge column for a point outside the map.
- (NSUInteger)tileColumnIndexFromPosition:(CGPoint)position;
/// The row of the cell under a point in the node's coordinates; the nearest edge row for a point outside the map.
- (NSUInteger)tileRowIndexFromPosition:(CGPoint)position;
/// The middle of a cell, in the node's coordinates.
- (CGPoint)centerOfTileAtColumn:(NSUInteger)column row:(NSUInteger)row;
@end
NS_ASSUME_NONNULL_END
