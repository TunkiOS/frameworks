#pragma once
#import <SpriteKit/SKTileDefinition.h>
NS_ASSUME_NONNULL_BEGIN
/// The shape of the cells a tile set is drawn for, which decides how a tile map lays out its grid.
typedef NS_ENUM(NSUInteger, SKTileSetType) {
    /// Rectangular cells in plain rows and columns.
    SKTileSetTypeGrid,
    /// Diamond-shaped cells, as in an isometric view, with rows running diagonally across the screen.
    SKTileSetTypeIsometric,
    /// Hexagonal cells with a flat edge at the top; columns are offset by half a cell.
    SKTileSetTypeHexagonalFlat,
    /// Hexagonal cells with a corner at the top; rows are offset by half a cell.
    SKTileSetTypeHexagonalPointy,
} NS_ENUM_AVAILABLE(10_12, 10_0);
/// A set of a cell's neighbours that hold the same tile group. A tile group rule is chosen when a cell's filled neighbours match its mask exactly.
/// The grid and isometric bits name eight neighbours; the hexagonal bits reuse the low bits for six. The edge and corner masks are ready-made patterns for the border of a filled area.
typedef NS_OPTIONS(NSUInteger, SKTileAdjacencyMask) {
    /// The neighbour above.
    SKTileAdjacencyUp         = 1 << 0,
    /// The neighbour above and to the right.
    SKTileAdjacencyUpperRight = 1 << 1,
    /// The neighbour to the right.
    SKTileAdjacencyRight      = 1 << 2,
    /// The neighbour below and to the right.
    SKTileAdjacencyLowerRight = 1 << 3,
    /// The neighbour below.
    SKTileAdjacencyDown       = 1 << 4,
    /// The neighbour below and to the left.
    SKTileAdjacencyLowerLeft  = 1 << 5,
    /// The neighbour to the left.
    SKTileAdjacencyLeft       = 1 << 6,
    /// The neighbour above and to the left.
    SKTileAdjacencyUpperLeft  = 1 << 7,
    /// Every one of the eight neighbours: a cell in the middle of a filled area.
    SKTileAdjacencyAll = SKTileAdjacencyUp | SKTileAdjacencyUpperRight | SKTileAdjacencyRight | SKTileAdjacencyLowerRight | SKTileAdjacencyDown | SKTileAdjacencyLowerLeft | SKTileAdjacencyLeft | SKTileAdjacencyUpperLeft,
    /// Flat-topped hexagons: the neighbour above.
    SKTileHexFlatAdjacencyUp         = 1 << 0,
    /// Flat-topped hexagons: the neighbour above and to the right.
    SKTileHexFlatAdjacencyUpperRight = 1 << 1,
    /// Flat-topped hexagons: the neighbour below and to the right.
    SKTileHexFlatAdjacencyLowerRight = 1 << 2,
    /// Flat-topped hexagons: the neighbour below.
    SKTileHexFlatAdjacencyDown       = 1 << 3,
    /// Flat-topped hexagons: the neighbour below and to the left.
    SKTileHexFlatAdjacencyLowerLeft  = 1 << 4,
    /// Flat-topped hexagons: the neighbour above and to the left.
    SKTileHexFlatAdjacencyUpperLeft  = 1 << 5,
    /// Flat-topped hexagons: all six neighbours.
    SKTileHexFlatAdjacencyAll = SKTileHexFlatAdjacencyUp | SKTileHexFlatAdjacencyUpperRight | SKTileHexFlatAdjacencyLowerRight | SKTileHexFlatAdjacencyDown | SKTileHexFlatAdjacencyLowerLeft | SKTileHexFlatAdjacencyUpperLeft,
    /// Pointy-topped hexagons: the neighbour above and to the left.
    SKTileHexPointyAdjacencyUpperLeft  = 1 << 0,
    /// Pointy-topped hexagons: the neighbour above and to the right.
    SKTileHexPointyAdjacencyUpperRight = 1 << 1,
    /// Pointy-topped hexagons: the neighbour to the right.
    SKTileHexPointyAdjacencyRight      = 1 << 2,
    /// Pointy-topped hexagons: the neighbour below and to the right.
    SKTileHexPointyAdjacencyLowerRight = 1 << 3,
    /// Pointy-topped hexagons: the neighbour below and to the left.
    SKTileHexPointyAdjacencyLowerLeft  = 1 << 4,
    /// Pointy-topped hexagons: the neighbour to the left.
    SKTileHexPointyAdjacencyLeft       = 1 << 5,
    /// Pointy-topped hexagons: all six neighbours. The SDK spells the name with "Add".
    SKTileHexPointyAdjacencyAdd = SKTileHexPointyAdjacencyUpperLeft | SKTileHexPointyAdjacencyUpperRight | SKTileHexPointyAdjacencyRight | SKTileHexPointyAdjacencyLowerRight | SKTileHexPointyAdjacencyLowerLeft | SKTileHexPointyAdjacencyLeft,
    /// A cell on the top edge of an area: filled on every side except the three above.
    SKTileAdjacencyUpEdge = SKTileAdjacencyRight | SKTileAdjacencyLowerRight | SKTileAdjacencyDown | SKTileAdjacencyLowerLeft | SKTileAdjacencyLeft,
    /// The top right corner of an area: filled only below, to the left, and between them.
    SKTileAdjacencyUpperRightEdge = SKTileAdjacencyDown | SKTileAdjacencyLowerLeft | SKTileAdjacencyLeft,
    /// A cell on the right edge of an area: filled on every side except the three to the right.
    SKTileAdjacencyRightEdge = SKTileAdjacencyDown | SKTileAdjacencyLowerLeft | SKTileAdjacencyLeft | SKTileAdjacencyUpperLeft | SKTileAdjacencyUp,
    /// The bottom right corner of an area: filled only above, to the left, and between them.
    SKTileAdjacencyLowerRightEdge = SKTileAdjacencyLeft | SKTileAdjacencyUpperLeft | SKTileAdjacencyUp,
    /// A cell on the bottom edge of an area: filled on every side except the three below.
    SKTileAdjacencyDownEdge = SKTileAdjacencyUp | SKTileAdjacencyUpperRight | SKTileAdjacencyRight | SKTileAdjacencyLeft | SKTileAdjacencyUpperLeft,
    /// The bottom left corner of an area: filled only above, to the right, and between them.
    SKTileAdjacencyLowerLeftEdge = SKTileAdjacencyUp | SKTileAdjacencyUpperRight | SKTileAdjacencyRight,
    /// A cell on the left edge of an area: filled on every side except the three to the left.
    SKTileAdjacencyLeftEdge = SKTileAdjacencyUp | SKTileAdjacencyUpperRight | SKTileAdjacencyRight | SKTileAdjacencyLowerRight | SKTileAdjacencyDown,
    /// The top left corner of an area: filled only below, to the right, and between them.
    SKTileAdjacencyUpperLeftEdge = SKTileAdjacencyRight | SKTileAdjacencyLowerRight | SKTileAdjacencyDown,
    /// An inside corner where the area turns: every neighbour filled except the one below and to the left.
    SKTileAdjacencyUpperRightCorner = SKTileAdjacencyUp | SKTileAdjacencyUpperRight | SKTileAdjacencyRight | SKTileAdjacencyLowerRight | SKTileAdjacencyDown | SKTileAdjacencyLeft | SKTileAdjacencyUpperLeft,
    /// An inside corner: every neighbour filled except the one above and to the left.
    SKTileAdjacencyLowerRightCorner = SKTileAdjacencyUp | SKTileAdjacencyUpperRight | SKTileAdjacencyRight | SKTileAdjacencyLowerRight | SKTileAdjacencyDown | SKTileAdjacencyLowerLeft | SKTileAdjacencyLeft,
    /// An inside corner: every neighbour filled except the one above and to the right.
    SKTileAdjacencyLowerLeftCorner = SKTileAdjacencyUp | SKTileAdjacencyRight | SKTileAdjacencyLowerRight | SKTileAdjacencyDown | SKTileAdjacencyLowerLeft | SKTileAdjacencyLeft | SKTileAdjacencyUpperLeft,
    /// An inside corner: every neighbour filled except the one below and to the right.
    SKTileAdjacencyUpperLeftCorner = SKTileAdjacencyUp | SKTileAdjacencyUpperRight | SKTileAdjacencyRight | SKTileAdjacencyDown | SKTileAdjacencyLowerLeft | SKTileAdjacencyLeft | SKTileAdjacencyUpperLeft,
} NS_ENUM_AVAILABLE(10_12, 10_0);
@class SKTileGroup, SKTileGroupRule;
/// The palette a tile map draws from: a list of tile groups and the cell shape they were made for.
/// See https://developer.apple.com/documentation/spritekit/sktileset
SK_EXPORT API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12)) @interface SKTileSet : NSObject <NSCopying, NSSecureCoding>
/// Class form of `initWithTileGroups:`.
+ (instancetype)tileSetWithTileGroups:(NSArray<SKTileGroup *> *)tileGroups;
/// Class form of `initWithTileGroups:tileSetType:`.
+ (instancetype)tileSetWithTileGroups:(NSArray<SKTileGroup *> *)tileGroups tileSetType:(SKTileSetType)tileSetType;
/// Makes a tile set of rectangular cells from the groups.
- (instancetype)initWithTileGroups:(NSArray<SKTileGroup *> *)tileGroups;
/// Makes a tile set of the given cell shape from the groups.
- (instancetype)initWithTileGroups:(NSArray<SKTileGroup *> *)tileGroups tileSetType:(SKTileSetType)tileSetType;
/// Reads the tile set with this name from the app's resources, or nil if there is none. Ours restores only its name and cell shape; its groups stay empty.
+ (nullable instancetype)tileSetNamed:(NSString *)name;
/// Reads the tile set stored in the file at the URL, or nil if it cannot be read. Ours restores only its name and cell shape.
+ (nullable instancetype)tileSetFromURL:(NSURL *)url;
/// The groups the set offers.
@property (nonatomic, copy) NSArray<SKTileGroup *> *tileGroups;
/// A name for the set.
@property (nonatomic, copy, nullable) NSString *name;
/// The cell shape the set was made for.
@property (nonatomic) SKTileSetType type;
/// The group the set names as its usual fill. Ours stores it only.
@property (nonatomic, nullable) SKTileGroup *defaultTileGroup;
/// The cell size the set's tiles were made for, in points.
@property (nonatomic) CGSize defaultTileSize;
@end
/// One kind of terrain or object a tile map can place, such as grass or water: a list of rules that pick the right tile for a cell from its neighbours.
/// See https://developer.apple.com/documentation/spritekit/sktilegroup
SK_EXPORT API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12)) @interface SKTileGroup : NSObject <NSCopying, NSSecureCoding>
/// Class form of `initWithTileDefinition:`.
+ (instancetype)tileGroupWithTileDefinition:(SKTileDefinition *)tileDefinition;
/// Class form of `initWithRules:`.
+ (instancetype)tileGroupWithRules:(NSArray<SKTileGroupRule *> *)rules;
/// A group with no rules, which leaves a cell empty.
+ (instancetype)emptyTileGroup;
/// Makes a group whose one rule always places the tile, whatever the neighbours.
- (instancetype)initWithTileDefinition:(SKTileDefinition *)tileDefinition;
/// Makes a group that picks among the rules by the cell's neighbours.
- (instancetype)initWithRules:(NSArray<SKTileGroupRule *> *)rules;
/// The rules, each a neighbour pattern with the tiles to place when it matches.
@property (nonatomic, copy) NSArray<SKTileGroupRule *> *rules;
/// A name for the group.
@property (nonatomic, copy, nullable) NSString *name;
@end
/// Part of a tile group: the tiles to place in a cell whose neighbours holding the same group match a pattern.
SK_EXPORT API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12)) @interface SKTileGroupRule : NSObject <NSCopying, NSSecureCoding>
/// Class form of `initWithAdjacency:tileDefinitions:`.
+ (instancetype)tileGroupRuleWithAdjacency:(SKTileAdjacencyMask)adjacency tileDefinitions:(NSArray<SKTileDefinition*>*)tileDefinitions;
/// Makes a rule for the neighbour pattern; when it matches, one of the tiles is placed, picked at random by placement weight.
- (instancetype)initWithAdjacency:(SKTileAdjacencyMask)adjacency tileDefinitions:(NSArray<SKTileDefinition *> *)tileDefinitions;
/// The neighbour pattern the rule matches.
@property (nonatomic) SKTileAdjacencyMask adjacency;
/// The tiles the rule chooses from.
@property (nonatomic, copy) NSArray<SKTileDefinition *> *tileDefinitions;
/// A name for the rule.
@property (nonatomic, copy, nullable) NSString *name;
@end
NS_ASSUME_NONNULL_END
