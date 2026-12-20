#pragma once
#import <SpriteKit/SpriteKitBase.h>
#import <SpriteKit/SKNode.h>
NS_ASSUME_NONNULL_BEGIN
NS_CLASS_AVAILABLE(10_10, 8_0)
/// A closed interval of values, either bounded on both ends, one end, or neither.
SK_EXPORT @interface SKRange : NSObject <NSSecureCoding, NSCopying>
/// Initializes a range with the given lower and upper limits.
- (instancetype)initWithLowerLimit:(CGFloat)lower upperLimit:(CGFloat)upper NS_DESIGNATED_INITIALIZER;
/// Creates a range with the given lower and upper limits.
+ (instancetype)rangeWithLowerLimit:(CGFloat)lower upperLimit:(CGFloat)upper;
/// Creates a range with a lower limit and no upper limit.
+ (instancetype)rangeWithLowerLimit:(CGFloat)lower;
/// Creates a range with an upper limit and no lower limit.
+ (instancetype)rangeWithUpperLimit:(CGFloat)upper;
/// Creates a range containing only the given value.
+ (instancetype)rangeWithConstantValue:(CGFloat)value;
/// Creates a range extending the given variance on each side of a value.
+ (instancetype)rangeWithValue:(CGFloat)value variance:(CGFloat)variance;
/// Creates a range with no lower or upper limit.
+ (instancetype)rangeWithNoLimits;
/// The smallest value in the range.
@property CGFloat lowerLimit;
/// The largest value in the range.
@property CGFloat upperLimit;
@end
NS_CLASS_AVAILABLE(10_10, 8_0)
/// A rule that adjusts a node's position or rotation each frame after actions and physics have run.
SK_EXPORT @interface SKConstraint : NSObject <NSSecureCoding, NSCopying>
/// Whether the constraint is applied.
@property BOOL enabled;
/// Node whose coordinate system the constraint values are expressed in. When nil, the scene is used.
@property (retain, nonatomic, nullable) SKNode *referenceNode;
/// Creates a constraint that keeps the node's x position within a range.
+ (instancetype)positionX:(SKRange *)range;
/// Creates a constraint that keeps the node's y position within a range.
+ (instancetype)positionY:(SKRange *)range;
/// Creates a constraint that keeps the node's x and y positions within the given ranges.
+ (instancetype)positionX:(SKRange *)xRange Y:(SKRange *)yRange;
/// Creates a constraint that keeps the node's distance from another node within a range.
+ (instancetype)distance:(SKRange *)range toNode:(SKNode *)node;
/// Creates a constraint that keeps the node's distance from a point within a range.
+ (instancetype)distance:(SKRange *)range toPoint:(CGPoint)point;
/// Creates a constraint that keeps the node's distance from a point, given in another node's coordinates, within a range.
+ (instancetype)distance:(SKRange *)range toPoint:(CGPoint)point inNode:(SKNode *)node;
/// Creates a constraint that keeps the node's rotation, in radians, within a range.
+ (instancetype)zRotation:(SKRange *)zRange;
/// Creates a constraint that turns the node to face another node, plus an offset in radians.
+ (instancetype)orientToNode:(SKNode *)node offset:(SKRange *)radians;
/// Creates a constraint that turns the node to face a point, plus an offset in radians.
+ (instancetype)orientToPoint:(CGPoint)point offset:(SKRange *)radians;
/// Creates a constraint that turns the node to face a point given in another node's coordinates, plus an offset in radians.
+ (instancetype)orientToPoint:(CGPoint)point inNode:(SKNode *)node offset:(SKRange *)radians;
@end
NS_ASSUME_NONNULL_END
