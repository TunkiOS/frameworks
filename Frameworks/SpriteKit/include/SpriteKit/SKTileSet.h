#pragma once
#import <SpriteKit/SKTileDefinition.h>
NS_ASSUME_NONNULL_BEGIN
/// A set of related constants.
typedef NS_ENUM(NSUInteger, SKTileSetType) {
    /// Tile set type grid.
    SKTileSetTypeGrid,
    /// Tile set type isometric.
    SKTileSetTypeIsometric,
    /// Tile set type hexagonal flat.
    SKTileSetTypeHexagonalFlat,
    /// Tile set type hexagonal pointy.
    SKTileSetTypeHexagonalPointy,
} NS_ENUM_AVAILABLE(10_12, 10_0);
/// A set of option flags.
typedef NS_OPTIONS(NSUInteger, SKTileAdjacencyMask) {
    /// Tile adjacency up.
    SKTileAdjacencyUp         = 1 << 0,
    /// Tile adjacency upper right.
    SKTileAdjacencyUpperRight = 1 << 1,
    /// Tile adjacency right.
    SKTileAdjacencyRight      = 1 << 2,
    /// Tile adjacency lower right.
    SKTileAdjacencyLowerRight = 1 << 3,
    /// Tile adjacency down.
    SKTileAdjacencyDown       = 1 << 4,
    /// Tile adjacency lower left.
    SKTileAdjacencyLowerLeft  = 1 << 5,
    /// Tile adjacency left.
    SKTileAdjacencyLeft       = 1 << 6,
    /// Tile adjacency upper left.
    SKTileAdjacencyUpperLeft  = 1 << 7,
    /// Tile adjacency all.
    SKTileAdjacencyAll = SKTileAdjacencyUp | SKTileAdjacencyUpperRight | SKTileAdjacencyRight | SKTileAdjacencyLowerRight | SKTileAdjacencyDown | SKTileAdjacencyLowerLeft | SKTileAdjacencyLeft | SKTileAdjacencyUpperLeft,
    /// Tile hex flat adjacency up.
    SKTileHexFlatAdjacencyUp         = 1 << 0,
    /// Tile hex flat adjacency upper right.
    SKTileHexFlatAdjacencyUpperRight = 1 << 1,
    /// Tile hex flat adjacency lower right.
    SKTileHexFlatAdjacencyLowerRight = 1 << 2,
    /// Tile hex flat adjacency down.
    SKTileHexFlatAdjacencyDown       = 1 << 3,
    /// Tile hex flat adjacency lower left.
    SKTileHexFlatAdjacencyLowerLeft  = 1 << 4,
    /// Tile hex flat adjacency upper left.
    SKTileHexFlatAdjacencyUpperLeft  = 1 << 5,
    /// Tile hex flat adjacency all.
    SKTileHexFlatAdjacencyAll = SKTileHexFlatAdjacencyUp | SKTileHexFlatAdjacencyUpperRight | SKTileHexFlatAdjacencyLowerRight | SKTileHexFlatAdjacencyDown | SKTileHexFlatAdjacencyLowerLeft | SKTileHexFlatAdjacencyUpperLeft,
    /// Tile hex pointy adjacency upper left.
    SKTileHexPointyAdjacencyUpperLeft  = 1 << 0,
    /// Tile hex pointy adjacency upper right.
    SKTileHexPointyAdjacencyUpperRight = 1 << 1,
    /// Tile hex pointy adjacency right.
    SKTileHexPointyAdjacencyRight      = 1 << 2,
    /// Tile hex pointy adjacency lower right.
    SKTileHexPointyAdjacencyLowerRight = 1 << 3,
    /// Tile hex pointy adjacency lower left.
    SKTileHexPointyAdjacencyLowerLeft  = 1 << 4,
    /// Tile hex pointy adjacency left.
    SKTileHexPointyAdjacencyLeft       = 1 << 5,
    /// Tile hex pointy adjacency add.
    SKTileHexPointyAdjacencyAdd = SKTileHexPointyAdjacencyUpperLeft | SKTileHexPointyAdjacencyUpperRight | SKTileHexPointyAdjacencyRight | SKTileHexPointyAdjacencyLowerRight | SKTileHexPointyAdjacencyLowerLeft | SKTileHexPointyAdjacencyLeft,
    /// Tile adjacency up edge.
    SKTileAdjacencyUpEdge = SKTileAdjacencyRight | SKTileAdjacencyLowerRight | SKTileAdjacencyDown | SKTileAdjacencyLowerLeft | SKTileAdjacencyLeft,
    /// Tile adjacency upper right edge.
    SKTileAdjacencyUpperRightEdge = SKTileAdjacencyDown | SKTileAdjacencyLowerLeft | SKTileAdjacencyLeft,
    /// Tile adjacency right edge.
    SKTileAdjacencyRightEdge = SKTileAdjacencyDown | SKTileAdjacencyLowerLeft | SKTileAdjacencyLeft | SKTileAdjacencyUpperLeft | SKTileAdjacencyUp,
    /// Tile adjacency lower right edge.
    SKTileAdjacencyLowerRightEdge = SKTileAdjacencyLeft | SKTileAdjacencyUpperLeft | SKTileAdjacencyUp,
    /// Tile adjacency down edge.
    SKTileAdjacencyDownEdge = SKTileAdjacencyUp | SKTileAdjacencyUpperRight | SKTileAdjacencyRight | SKTileAdjacencyLeft | SKTileAdjacencyUpperLeft,
    /// Tile adjacency lower left edge.
    SKTileAdjacencyLowerLeftEdge = SKTileAdjacencyUp | SKTileAdjacencyUpperRight | SKTileAdjacencyRight,
    /// Tile adjacency left edge.
    SKTileAdjacencyLeftEdge = SKTileAdjacencyUp | SKTileAdjacencyUpperRight | SKTileAdjacencyRight | SKTileAdjacencyLowerRight | SKTileAdjacencyDown,
    /// Tile adjacency upper left edge.
    SKTileAdjacencyUpperLeftEdge = SKTileAdjacencyRight | SKTileAdjacencyLowerRight | SKTileAdjacencyDown,
    /// Tile adjacency upper right corner.
    SKTileAdjacencyUpperRightCorner = SKTileAdjacencyUp | SKTileAdjacencyUpperRight | SKTileAdjacencyRight | SKTileAdjacencyLowerRight | SKTileAdjacencyDown | SKTileAdjacencyLeft | SKTileAdjacencyUpperLeft,
    /// Tile adjacency lower right corner.
    SKTileAdjacencyLowerRightCorner = SKTileAdjacencyUp | SKTileAdjacencyUpperRight | SKTileAdjacencyRight | SKTileAdjacencyLowerRight | SKTileAdjacencyDown | SKTileAdjacencyLowerLeft | SKTileAdjacencyLeft,
    /// Tile adjacency lower left corner.
    SKTileAdjacencyLowerLeftCorner = SKTileAdjacencyUp | SKTileAdjacencyRight | SKTileAdjacencyLowerRight | SKTileAdjacencyDown | SKTileAdjacencyLowerLeft | SKTileAdjacencyLeft | SKTileAdjacencyUpperLeft,
    /// Tile adjacency upper left corner.
    SKTileAdjacencyUpperLeftCorner = SKTileAdjacencyUp | SKTileAdjacencyUpperRight | SKTileAdjacencyRight | SKTileAdjacencyDown | SKTileAdjacencyLowerLeft | SKTileAdjacencyLeft | SKTileAdjacencyUpperLeft,
} NS_ENUM_AVAILABLE(10_12, 10_0);
@class SKTileGroup, SKTileGroupRule;
/// The tile set class.
SK_EXPORT API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12)) @interface SKTileSet : NSObject <NSCopying, NSSecureCoding>
/// Class method: tile set with tile groups.
+ (instancetype)tileSetWithTileGroups:(NSArray<SKTileGroup *> *)tileGroups;
/// Class method: tile set with tile groups tile set type.
+ (instancetype)tileSetWithTileGroups:(NSArray<SKTileGroup *> *)tileGroups tileSetType:(SKTileSetType)tileSetType;
/// Instance method: init with tile groups.
- (instancetype)initWithTileGroups:(NSArray<SKTileGroup *> *)tileGroups;
/// Instance method: init with tile groups tile set type.
- (instancetype)initWithTileGroups:(NSArray<SKTileGroup *> *)tileGroups tileSetType:(SKTileSetType)tileSetType;
/// Class method: tile set named.
+ (nullable instancetype)tileSetNamed:(NSString *)name;
/// Class method: tile set from url.
+ (nullable instancetype)tileSetFromURL:(NSURL *)url;
/// The tile groups.
@property (nonatomic, copy) NSArray<SKTileGroup *> *tileGroups;
/// The name.
@property (nonatomic, copy, nullable) NSString *name;
/// The type.
@property (nonatomic) SKTileSetType type;
/// The default tile group.
@property (nonatomic, nullable) SKTileGroup *defaultTileGroup;
/// The default tile size.
@property (nonatomic) CGSize defaultTileSize;
@end
/// The tile group class.
SK_EXPORT API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12)) @interface SKTileGroup : NSObject <NSCopying, NSSecureCoding>
/// Class method: tile group with tile definition.
+ (instancetype)tileGroupWithTileDefinition:(SKTileDefinition *)tileDefinition;
/// Class method: tile group with rules.
+ (instancetype)tileGroupWithRules:(NSArray<SKTileGroupRule *> *)rules;
/// Class method: empty tile group.
+ (instancetype)emptyTileGroup;
/// Instance method: init with tile definition.
- (instancetype)initWithTileDefinition:(SKTileDefinition *)tileDefinition;
/// Instance method: init with rules.
- (instancetype)initWithRules:(NSArray<SKTileGroupRule *> *)rules;
/// The rules.
@property (nonatomic, copy) NSArray<SKTileGroupRule *> *rules;
/// The name.
@property (nonatomic, copy, nullable) NSString *name;
@end
/// The tile group rule class.
SK_EXPORT API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12)) @interface SKTileGroupRule : NSObject <NSCopying, NSSecureCoding>
/// Class method: tile group rule with adjacency tile definitions.
+ (instancetype)tileGroupRuleWithAdjacency:(SKTileAdjacencyMask)adjacency tileDefinitions:(NSArray<SKTileDefinition*>*)tileDefinitions;
/// Instance method: init with adjacency tile definitions.
- (instancetype)initWithAdjacency:(SKTileAdjacencyMask)adjacency tileDefinitions:(NSArray<SKTileDefinition *> *)tileDefinitions;
/// The adjacency.
@property (nonatomic) SKTileAdjacencyMask adjacency;
/// The tile definitions.
@property (nonatomic, copy) NSArray<SKTileDefinition *> *tileDefinitions;
/// The name.
@property (nonatomic, copy, nullable) NSString *name;
@end
NS_ASSUME_NONNULL_END
