#pragma once
#import <SpriteKit/SpriteKitBase.h>
#import <SpriteKit/SKNode.h>
NS_ASSUME_NONNULL_BEGIN
NS_CLASS_AVAILABLE(10_10, 8_0)
/// A span of numbers between a lower and an upper limit, used by constraints. A missing limit is stored as the largest float of the matching sign.
/// See https://developer.apple.com/documentation/spritekit/skrange
SK_EXPORT @interface SKRange : NSObject <NSSecureCoding, NSCopying>
/// Makes a range from a lower and an upper limit.
- (instancetype)initWithLowerLimit:(CGFloat)lower upperLimit:(CGFloat)upper NS_DESIGNATED_INITIALIZER;
/// Class form of `initWithLowerLimit:upperLimit:`.
+ (instancetype)rangeWithLowerLimit:(CGFloat)lower upperLimit:(CGFloat)upper;
/// A range of every number at or above the limit.
+ (instancetype)rangeWithLowerLimit:(CGFloat)lower;
/// A range of every number at or below the limit.
+ (instancetype)rangeWithUpperLimit:(CGFloat)upper;
/// A range whose limits are both the value, so it allows that value alone.
+ (instancetype)rangeWithConstantValue:(CGFloat)value;
/// A range from `value - variance` to `value + variance`.
+ (instancetype)rangeWithValue:(CGFloat)value variance:(CGFloat)variance;
/// A range that allows every number.
+ (instancetype)rangeWithNoLimits;
/// The lowest number the range allows.
@property CGFloat lowerLimit;
/// The highest number the range allows.
@property CGFloat upperLimit;
@end
NS_CLASS_AVAILABLE(10_10, 8_0)
/// A rule that corrects a node's position or rotation once per frame, after actions and physics have run. Attach constraints with the node's `constraints` property; they apply in order.
/// See https://developer.apple.com/documentation/spritekit/skconstraint
SK_EXPORT @interface SKConstraint : NSObject <NSSecureCoding, NSCopying>
/// Whether the rule is applied; YES by default.
@property BOOL enabled;
/// The node whose coordinates the rule's values are in. Nil means the coordinates of the constrained node's parent.
@property (retain, nonatomic, nullable) SKNode *referenceNode;
/// Keeps the node's x position inside the range.
+ (instancetype)positionX:(SKRange *)range;
/// Keeps the node's y position inside the range.
+ (instancetype)positionY:(SKRange *)range;
/// Keeps the node's x and y positions inside their ranges.
+ (instancetype)positionX:(SKRange *)xRange Y:(SKRange *)yRange;
/// Keeps the node's distance from another node inside the range.
+ (instancetype)distance:(SKRange *)range toNode:(SKNode *)node;
/// Keeps the node's distance from a point, in the parent's coordinates, inside the range.
+ (instancetype)distance:(SKRange *)range toPoint:(CGPoint)point;
/// Keeps the node's distance from a point, in another node's coordinates, inside the range.
+ (instancetype)distance:(SKRange *)range toPoint:(CGPoint)point inNode:(SKNode *)node;
/// Keeps the node's rotation, in radians, inside the range.
+ (instancetype)zRotation:(SKRange *)zRange;
/// Turns the node so it points at another node, allowing an extra turn within the range, in radians.
+ (instancetype)orientToNode:(SKNode *)node offset:(SKRange *)radians;
/// Turns the node so it points at a point in the parent's coordinates, allowing an extra turn within the range.
+ (instancetype)orientToPoint:(CGPoint)point offset:(SKRange *)radians;
/// Turns the node so it points at a point in another node's coordinates, allowing an extra turn within the range.
+ (instancetype)orientToPoint:(CGPoint)point inNode:(SKNode *)node offset:(SKRange *)radians;
@end
NS_ASSUME_NONNULL_END
