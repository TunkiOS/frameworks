#pragma once
#import <SpriteKit/SpriteKitBase.h>
#import <SpriteKit/SKAction.h>
#import <simd/simd.h>
NS_ASSUME_NONNULL_BEGIN
@class SKTexture, SKShader, SKWarpGeometry, SKWarpGeometryGrid;
/// Adopted by nodes whose drawing can be bent by a warp geometry: sprites and effect nodes.
SK_EXPORT API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12)) @protocol SKWarpable <NSObject>
/// The warp the node is drawn with; nil draws it unbent.
@property (nonatomic, nullable) SKWarpGeometry *warpGeometry;
/// How many times each grid cell is split before drawing, which makes the bending smoother; 0 or less draws the grid's own cells.
@property (nonatomic) NSInteger subdivisionLevels;
@end
/// The common base of warps: descriptions of how to bend a node's picture. The grid subclass is the one that does anything.
/// See https://developer.apple.com/documentation/spritekit/skwarpgeometry
SK_EXPORT API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12)) @interface SKWarpGeometry : NSObject <NSCopying, NSSecureCoding>
@end
/// A warp given by a grid of points over the node's picture. Each point has a source position, the spot of the picture it holds, and a destination position, where that spot is drawn; positions are in unit coordinates with (0, 0) at the bottom left. Between the points the picture is stretched smoothly.
SK_EXPORT API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12)) @interface SKWarpGeometryGrid : SKWarpGeometry <NSSecureCoding>
/// Restores a grid from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)aDecoder NS_DESIGNATED_INITIALIZER;
/// A grid of one cell whose corners stay where they are, so nothing is bent.
+ (instancetype)grid;
/// A grid of the given number of cells across and up, with every point evenly spaced and left in place. Counts below 1 are taken as 1.
+ (instancetype)gridWithColumns:(NSInteger)cols
                           rows:(NSInteger)rows;
/// Class form of `initWithColumns:rows:sourcePositions:destPositions:`.
+ (instancetype)gridWithColumns:(NSInteger)cols
                           rows:(NSInteger)rows
                sourcePositions:(nullable const vector_float2 *)sourcePositions
                  destPositions:(nullable const vector_float2 *)destPositions NS_REFINED_FOR_SWIFT;
/// Makes a grid of the given number of cells, with `(cols + 1) * (rows + 1)` source and destination positions listed row by row from the bottom. A NULL list leaves those positions evenly spaced.
- (instancetype)initWithColumns:(NSInteger)cols
                           rows:(NSInteger)rows
                sourcePositions:(nullable const vector_float2 *)sourcePositions
                  destPositions:(nullable const vector_float2 *)destPositions NS_DESIGNATED_INITIALIZER NS_REFINED_FOR_SWIFT;
/// The number of cells across.
@property (nonatomic, readonly) NSInteger numberOfColumns;
/// The number of cells up.
@property (nonatomic, readonly) NSInteger numberOfRows;
/// The number of grid points: one more than the columns times one more than the rows.
@property (nonatomic, readonly) NSInteger vertexCount;
/// The spot of the picture the point at the index holds.
- (vector_float2)sourcePositionAtIndex:(NSInteger)index;
/// Where the point at the index is drawn.
- (vector_float2)destPositionAtIndex:(NSInteger)index;
/// A new grid of the same size with every source position taken from the list.
- (instancetype)gridByReplacingSourcePositions:(const vector_float2 *)sourcePositions NS_REFINED_FOR_SWIFT;
/// A new grid of the same size with every destination position taken from the list.
- (instancetype)gridByReplacingDestPositions:(const vector_float2 *)destPositions NS_REFINED_FOR_SWIFT;
@end
/// Actions that change the warp of a sprite or effect node over time.
@interface SKAction (SKWarpable)
/// Blends the node's warp into the given grid over the duration. Nil when the warp is not a grid.
+ (nullable SKAction *)warpTo:(SKWarpGeometry *)warp
                     duration:(NSTimeInterval)duration API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Blends the node's warp through each grid in turn, reaching each at its time in seconds. Nil unless every warp is a grid and there is one time for each, in increasing order.
+ (nullable SKAction *)animateWithWarps:(NSArray<SKWarpGeometry *> *)warps
                                  times:(NSArray<NSNumber *> *)times API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Like `animateWithWarps:times:`; with `restore` YES the node gets back the warp it had before once the action ends.
+ (nullable SKAction *)animateWithWarps:(NSArray<SKWarpGeometry *> *)warps
                                  times:(NSArray<NSNumber *> *)times
                                restore:(BOOL)restore API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
@end
NS_ASSUME_NONNULL_END
