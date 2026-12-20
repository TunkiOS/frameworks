#pragma once
#import <SpriteKit/SKTileDefinition.h>
NS_ASSUME_NONNULL_BEGIN
/// The tile layout geometry that a tile set is designed for.
typedef NS_ENUM(NSUInteger, SKTileSetType) {
    /// Square tiles arranged in a regular grid.
    SKTileSetTypeGrid,
    /// Diamond-shaped tiles arranged for an isometric view.
    SKTileSetTypeIsometric,
    /// Hexagonal tiles with flat tops.
    SKTileSetTypeHexagonalFlat,
    /// Hexagonal tiles with pointed tops.
    SKTileSetTypeHexagonalPointy,
} NS_ENUM_AVAILABLE(10_12, 10_0);
/// Flags naming which neighboring cells are filled, used to match tile group rules.
typedef NS_OPTIONS(NSUInteger, SKTileAdjacencyMask) {
    /// The cell above is filled.
    SKTileAdjacencyUp         = 1 << 0,
    /// The cell to the upper right is filled.
    SKTileAdjacencyUpperRight = 1 << 1,
    /// The cell to the right is filled.
    SKTileAdjacencyRight      = 1 << 2,
    /// The cell to the lower right is filled.
    SKTileAdjacencyLowerRight = 1 << 3,
    /// The cell below is filled.
    SKTileAdjacencyDown       = 1 << 4,
    /// The cell to the lower left is filled.
    SKTileAdjacencyLowerLeft  = 1 << 5,
    /// The cell to the left is filled.
    SKTileAdjacencyLeft       = 1 << 6,
    /// The cell to the upper left is filled.
    SKTileAdjacencyUpperLeft  = 1 << 7,
    /// All eight neighboring cells are filled.
    SKTileAdjacencyAll = SKTileAdjacencyUp | SKTileAdjacencyUpperRight | SKTileAdjacencyRight | SKTileAdjacencyLowerRight | SKTileAdjacencyDown | SKTileAdjacencyLowerLeft | SKTileAdjacencyLeft | SKTileAdjacencyUpperLeft,
    /// For flat-top hexagons, the neighbor above is filled.
    SKTileHexFlatAdjacencyUp         = 1 << 0,
    /// For flat-top hexagons, the upper right neighbor is filled.
    SKTileHexFlatAdjacencyUpperRight = 1 << 1,
    /// For flat-top hexagons, the lower right neighbor is filled.
    SKTileHexFlatAdjacencyLowerRight = 1 << 2,
    /// For flat-top hexagons, the neighbor below is filled.
    SKTileHexFlatAdjacencyDown       = 1 << 3,
    /// For flat-top hexagons, the lower left neighbor is filled.
    SKTileHexFlatAdjacencyLowerLeft  = 1 << 4,
    /// For flat-top hexagons, the upper left neighbor is filled.
    SKTileHexFlatAdjacencyUpperLeft  = 1 << 5,
    /// All six neighbors of a flat-top hexagon are filled.
    SKTileHexFlatAdjacencyAll = SKTileHexFlatAdjacencyUp | SKTileHexFlatAdjacencyUpperRight | SKTileHexFlatAdjacencyLowerRight | SKTileHexFlatAdjacencyDown | SKTileHexFlatAdjacencyLowerLeft | SKTileHexFlatAdjacencyUpperLeft,
    /// For pointy-top hexagons, the upper left neighbor is filled.
    SKTileHexPointyAdjacencyUpperLeft  = 1 << 0,
    /// For pointy-top hexagons, the upper right neighbor is filled.
    SKTileHexPointyAdjacencyUpperRight = 1 << 1,
    /// For pointy-top hexagons, the neighbor to the right is filled.
    SKTileHexPointyAdjacencyRight      = 1 << 2,
    /// For pointy-top hexagons, the lower right neighbor is filled.
    SKTileHexPointyAdjacencyLowerRight = 1 << 3,
    /// For pointy-top hexagons, the lower left neighbor is filled.
    SKTileHexPointyAdjacencyLowerLeft  = 1 << 4,
    /// For pointy-top hexagons, the neighbor to the left is filled.
    SKTileHexPointyAdjacencyLeft       = 1 << 5,
    /// All six neighbors of a pointy-top hexagon are filled.
    SKTileHexPointyAdjacencyAdd = SKTileHexPointyAdjacencyUpperLeft | SKTileHexPointyAdjacencyUpperRight | SKTileHexPointyAdjacencyRight | SKTileHexPointyAdjacencyLowerRight | SKTileHexPointyAdjacencyLowerLeft | SKTileHexPointyAdjacencyLeft,
    /// Top edge of a region: the cell above and its neighbors are empty.
    SKTileAdjacencyUpEdge = SKTileAdjacencyRight | SKTileAdjacencyLowerRight | SKTileAdjacencyDown | SKTileAdjacencyLowerLeft | SKTileAdjacencyLeft,
    /// Upper right outer corner of a region.
    SKTileAdjacencyUpperRightEdge = SKTileAdjacencyDown | SKTileAdjacencyLowerLeft | SKTileAdjacencyLeft,
    /// Right edge of a region: the cells to the right are empty.
    SKTileAdjacencyRightEdge = SKTileAdjacencyDown | SKTileAdjacencyLowerLeft | SKTileAdjacencyLeft | SKTileAdjacencyUpperLeft | SKTileAdjacencyUp,
    /// Lower right outer corner of a region.
    SKTileAdjacencyLowerRightEdge = SKTileAdjacencyLeft | SKTileAdjacencyUpperLeft | SKTileAdjacencyUp,
    /// Bottom edge of a region: the cells below are empty.
    SKTileAdjacencyDownEdge = SKTileAdjacencyUp | SKTileAdjacencyUpperRight | SKTileAdjacencyRight | SKTileAdjacencyLeft | SKTileAdjacencyUpperLeft,
    /// Lower left outer corner of a region.
    SKTileAdjacencyLowerLeftEdge = SKTileAdjacencyUp | SKTileAdjacencyUpperRight | SKTileAdjacencyRight,
    /// Left edge of a region: the cells to the left are empty.
    SKTileAdjacencyLeftEdge = SKTileAdjacencyUp | SKTileAdjacencyUpperRight | SKTileAdjacencyRight | SKTileAdjacencyLowerRight | SKTileAdjacencyDown,
    /// Upper left outer corner of a region.
    SKTileAdjacencyUpperLeftEdge = SKTileAdjacencyRight | SKTileAdjacencyLowerRight | SKTileAdjacencyDown,
    /// Inner corner: only the upper right neighbor is empty.
    SKTileAdjacencyUpperRightCorner = SKTileAdjacencyUp | SKTileAdjacencyUpperRight | SKTileAdjacencyRight | SKTileAdjacencyLowerRight | SKTileAdjacencyDown | SKTileAdjacencyLeft | SKTileAdjacencyUpperLeft,
    /// Inner corner: only the lower right neighbor is empty.
    SKTileAdjacencyLowerRightCorner = SKTileAdjacencyUp | SKTileAdjacencyUpperRight | SKTileAdjacencyRight | SKTileAdjacencyLowerRight | SKTileAdjacencyDown | SKTileAdjacencyLowerLeft | SKTileAdjacencyLeft,
    /// Inner corner: only the lower left neighbor is empty.
    SKTileAdjacencyLowerLeftCorner = SKTileAdjacencyUp | SKTileAdjacencyRight | SKTileAdjacencyLowerRight | SKTileAdjacencyDown | SKTileAdjacencyLowerLeft | SKTileAdjacencyLeft | SKTileAdjacencyUpperLeft,
    /// Inner corner: only the upper left neighbor is empty.
    SKTileAdjacencyUpperLeftCorner = SKTileAdjacencyUp | SKTileAdjacencyUpperRight | SKTileAdjacencyRight | SKTileAdjacencyDown | SKTileAdjacencyLowerLeft | SKTileAdjacencyLeft | SKTileAdjacencyUpperLeft,
} NS_ENUM_AVAILABLE(10_12, 10_0);
@class SKTileGroup, SKTileGroupRule;
/// A collection of tile groups, with a layout type, that a tile map node draws from.
SK_EXPORT API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12)) @interface SKTileSet : NSObject <NSCopying, NSSecureCoding>
/// Creates a tile set from tile groups, using the grid layout.
+ (instancetype)tileSetWithTileGroups:(NSArray<SKTileGroup *> *)tileGroups;
/// Creates a tile set from tile groups with the given layout type.
+ (instancetype)tileSetWithTileGroups:(NSArray<SKTileGroup *> *)tileGroups tileSetType:(SKTileSetType)tileSetType;
/// Initializes a tile set from tile groups, using the grid layout.
- (instancetype)initWithTileGroups:(NSArray<SKTileGroup *> *)tileGroups;
/// Initializes a tile set from tile groups with the given layout type.
- (instancetype)initWithTileGroups:(NSArray<SKTileGroup *> *)tileGroups tileSetType:(SKTileSetType)tileSetType;
/// Loads a tile set by name from the app's resources, or returns nil if it is not found.
+ (nullable instancetype)tileSetNamed:(NSString *)name;
/// Loads a tile set from the file at the URL, or returns nil if it cannot be read.
+ (nullable instancetype)tileSetFromURL:(NSURL *)url;
/// The tile groups in the set.
@property (nonatomic, copy) NSArray<SKTileGroup *> *tileGroups;
/// An optional name for this object.
@property (nonatomic, copy, nullable) NSString *name;
/// The layout type of the tile set.
@property (nonatomic) SKTileSetType type;
/// The tile group used when no group is specified for a cell.
@property (nonatomic, nullable) SKTileGroup *defaultTileGroup;
/// The size of a tile, in points.
@property (nonatomic) CGSize defaultTileSize;
@end
/// A named set of tiles, or rules choosing among tiles, that represents one kind of terrain or object.
SK_EXPORT API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12)) @interface SKTileGroup : NSObject <NSCopying, NSSecureCoding>
/// Creates a group that always uses a single tile.
+ (instancetype)tileGroupWithTileDefinition:(SKTileDefinition *)tileDefinition;
/// Creates a group that picks a tile using adjacency rules.
+ (instancetype)tileGroupWithRules:(NSArray<SKTileGroupRule *> *)rules;
/// Creates a group that places no tile.
+ (instancetype)emptyTileGroup;
/// Initializes a group that always uses a single tile.
- (instancetype)initWithTileDefinition:(SKTileDefinition *)tileDefinition;
/// Initializes a group that picks a tile using adjacency rules.
- (instancetype)initWithRules:(NSArray<SKTileGroupRule *> *)rules;
/// The adjacency rules for the group.
@property (nonatomic, copy) NSArray<SKTileGroupRule *> *rules;
/// An optional name for this object.
@property (nonatomic, copy, nullable) NSString *name;
@end
/// A rule that selects tiles for a cell based on which neighboring cells are filled.
SK_EXPORT API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12)) @interface SKTileGroupRule : NSObject <NSCopying, NSSecureCoding>
/// Creates a rule that applies for the given adjacency pattern and uses the given tiles.
+ (instancetype)tileGroupRuleWithAdjacency:(SKTileAdjacencyMask)adjacency tileDefinitions:(NSArray<SKTileDefinition*>*)tileDefinitions;
/// Initializes a rule that applies for the given adjacency pattern and uses the given tiles.
- (instancetype)initWithAdjacency:(SKTileAdjacencyMask)adjacency tileDefinitions:(NSArray<SKTileDefinition *> *)tileDefinitions;
/// The neighbor pattern this rule matches.
@property (nonatomic) SKTileAdjacencyMask adjacency;
/// The tiles this rule can place when it matches.
@property (nonatomic, copy) NSArray<SKTileDefinition *> *tileDefinitions;
/// An optional name for this object.
@property (nonatomic, copy, nullable) NSString *name;
@end
NS_ASSUME_NONNULL_END
