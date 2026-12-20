#pragma once
#import <SpriteKit/SpriteKitBase.h>
#import <SpriteKit/SKAction.h>
#import <simd/simd.h>
NS_ASSUME_NONNULL_BEGIN
@class SKTexture, SKShader, SKWarpGeometry, SKWarpGeometryGrid;
SK_EXPORT API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12)) @protocol SKWarpable <NSObject>
/// The warp geometry.
@property (nonatomic, nullable) SKWarpGeometry *warpGeometry;
/// The subdivision levels.
@property (nonatomic) NSInteger subdivisionLevels;
@end
/// The warp geometry class.
SK_EXPORT API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12)) @interface SKWarpGeometry : NSObject <NSCopying, NSSecureCoding>
@end
/// The warp geometry grid class.
SK_EXPORT API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12)) @interface SKWarpGeometryGrid : SKWarpGeometry <NSSecureCoding>
/// Instance method: init with coder.
- (nullable instancetype)initWithCoder:(NSCoder *)aDecoder NS_DESIGNATED_INITIALIZER;
/// Class method: grid.
+ (instancetype)grid;
/// Class method: grid with columns rows.
+ (instancetype)gridWithColumns:(NSInteger)cols
                           rows:(NSInteger)rows;
/// Class method: grid with columns rows source positions dest positions.
+ (instancetype)gridWithColumns:(NSInteger)cols
                           rows:(NSInteger)rows
                sourcePositions:(nullable const vector_float2 *)sourcePositions
                  destPositions:(nullable const vector_float2 *)destPositions NS_REFINED_FOR_SWIFT;
/// Instance method: init with columns rows source positions dest positions.
- (instancetype)initWithColumns:(NSInteger)cols
                           rows:(NSInteger)rows
                sourcePositions:(nullable const vector_float2 *)sourcePositions
                  destPositions:(nullable const vector_float2 *)destPositions NS_DESIGNATED_INITIALIZER NS_REFINED_FOR_SWIFT;
/// The number of columns (read only).
@property (nonatomic, readonly) NSInteger numberOfColumns;
/// The number of rows (read only).
@property (nonatomic, readonly) NSInteger numberOfRows;
/// The vertex count (read only).
@property (nonatomic, readonly) NSInteger vertexCount;
/// Instance method: source position at index.
- (vector_float2)sourcePositionAtIndex:(NSInteger)index;
/// Instance method: dest position at index.
- (vector_float2)destPositionAtIndex:(NSInteger)index;
/// Instance method: grid by replacing source positions.
- (instancetype)gridByReplacingSourcePositions:(const vector_float2 *)sourcePositions NS_REFINED_FOR_SWIFT;
/// Instance method: grid by replacing dest positions.
- (instancetype)gridByReplacingDestPositions:(const vector_float2 *)destPositions NS_REFINED_FOR_SWIFT;
@end
/// Additions to action class (warpable).
@interface SKAction (SKWarpable)
/// Class method: warp to duration.
+ (nullable SKAction *)warpTo:(SKWarpGeometry *)warp
                     duration:(NSTimeInterval)duration API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Class method: animate with warps times.
+ (nullable SKAction *)animateWithWarps:(NSArray<SKWarpGeometry *> *)warps
                                  times:(NSArray<NSNumber *> *)times API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Class method: animate with warps times restore.
+ (nullable SKAction *)animateWithWarps:(NSArray<SKWarpGeometry *> *)warps
                                  times:(NSArray<NSNumber *> *)times
                                restore:(BOOL)restore API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
@end
NS_ASSUME_NONNULL_END
