#pragma once
#import <SpriteKit/SpriteKitBase.h>
#import <SpriteKit/SKAction.h>
#import <simd/simd.h>
NS_ASSUME_NONNULL_BEGIN
@class SKTexture, SKShader, SKWarpGeometry, SKWarpGeometryGrid;
/// Adopted by nodes that can be deformed by a warp geometry.
SK_EXPORT API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12)) @protocol SKWarpable <NSObject>
/// The mesh deformation applied when drawing this object, or nil for none.
@property (nonatomic, nullable) SKWarpGeometry *warpGeometry;
/// How many times the warp grid is subdivided to give a smoother deformation; 0 uses the grid as is.
@property (nonatomic) NSInteger subdivisionLevels;
@end
/// An abstract description of a deformation that can be applied to a warpable node.
SK_EXPORT API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12)) @interface SKWarpGeometry : NSObject <NSCopying, NSSecureCoding>
@end
/// A warp geometry defined by a regular grid of vertices, each with a source and a destination position.
SK_EXPORT API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12)) @interface SKWarpGeometryGrid : SKWarpGeometry <NSSecureCoding>
/// Initializes a grid by decoding it from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)aDecoder NS_DESIGNATED_INITIALIZER;
/// Creates the default grid, a single cell with no distortion.
+ (instancetype)grid;
/// Creates an undistorted grid with the given number of cell columns and rows.
+ (instancetype)gridWithColumns:(NSInteger)cols
                           rows:(NSInteger)rows;
/// Creates a grid from per-vertex source and destination positions in normalized texture coordinates.
+ (instancetype)gridWithColumns:(NSInteger)cols
                           rows:(NSInteger)rows
                sourcePositions:(nullable const vector_float2 *)sourcePositions
                  destPositions:(nullable const vector_float2 *)destPositions NS_REFINED_FOR_SWIFT;
/// Initializes a grid from per-vertex source and destination positions in normalized texture coordinates.
- (instancetype)initWithColumns:(NSInteger)cols
                           rows:(NSInteger)rows
                sourcePositions:(nullable const vector_float2 *)sourcePositions
                  destPositions:(nullable const vector_float2 *)destPositions NS_DESIGNATED_INITIALIZER NS_REFINED_FOR_SWIFT;
/// The number of cell columns in the grid.
@property (nonatomic, readonly) NSInteger numberOfColumns;
/// The number of cell rows in the grid.
@property (nonatomic, readonly) NSInteger numberOfRows;
/// The total number of grid vertices, which is one more than the cell count in each direction multiplied together.
@property (nonatomic, readonly) NSInteger vertexCount;
/// Returns the source (undeformed) position of the vertex at the given index.
- (vector_float2)sourcePositionAtIndex:(NSInteger)index;
/// Returns the destination (deformed) position of the vertex at the given index.
- (vector_float2)destPositionAtIndex:(NSInteger)index;
/// Returns a copy of the grid with all source positions replaced.
- (instancetype)gridByReplacingSourcePositions:(const vector_float2 *)sourcePositions NS_REFINED_FOR_SWIFT;
/// Returns a copy of the grid with all destination positions replaced.
- (instancetype)gridByReplacingDestPositions:(const vector_float2 *)destPositions NS_REFINED_FOR_SWIFT;
@end
/// Actions that animate the warp geometry of a warpable node.
@interface SKAction (SKWarpable)
/// Creates an action that morphs a node's warp geometry to the given one over the duration; returns nil if the grids are incompatible.
+ (nullable SKAction *)warpTo:(SKWarpGeometry *)warp
                     duration:(NSTimeInterval)duration API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Creates an action that steps through the warp geometries at the given times; returns nil if the inputs are incompatible.
+ (nullable SKAction *)animateWithWarps:(NSArray<SKWarpGeometry *> *)warps
                                  times:(NSArray<NSNumber *> *)times API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Creates a warp animation as above, optionally restoring the original geometry when it finishes.
+ (nullable SKAction *)animateWithWarps:(NSArray<SKWarpGeometry *> *)warps
                                  times:(NSArray<NSNumber *> *)times
                                restore:(BOOL)restore API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
@end
NS_ASSUME_NONNULL_END
