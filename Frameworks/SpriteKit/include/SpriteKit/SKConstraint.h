#pragma once
#import <SpriteKit/SpriteKitBase.h>
#import <SpriteKit/SKNode.h>
NS_ASSUME_NONNULL_BEGIN
NS_CLASS_AVAILABLE(10_10, 8_0)
/// The range class.
SK_EXPORT @interface SKRange : NSObject <NSSecureCoding, NSCopying>
/// Instance method: init with lower limit upper limit.
- (instancetype)initWithLowerLimit:(CGFloat)lower upperLimit:(CGFloat)upper NS_DESIGNATED_INITIALIZER;
/// Class method: range with lower limit upper limit.
+ (instancetype)rangeWithLowerLimit:(CGFloat)lower upperLimit:(CGFloat)upper;
/// Class method: range with lower limit.
+ (instancetype)rangeWithLowerLimit:(CGFloat)lower;
/// Class method: range with upper limit.
+ (instancetype)rangeWithUpperLimit:(CGFloat)upper;
/// Class method: range with constant value.
+ (instancetype)rangeWithConstantValue:(CGFloat)value;
/// Class method: range with value variance.
+ (instancetype)rangeWithValue:(CGFloat)value variance:(CGFloat)variance;
/// Class method: range with no limits.
+ (instancetype)rangeWithNoLimits;
/// The lower limit.
@property CGFloat lowerLimit;
/// The upper limit.
@property CGFloat upperLimit;
@end
NS_CLASS_AVAILABLE(10_10, 8_0)
/// The constraint class.
SK_EXPORT @interface SKConstraint : NSObject <NSSecureCoding, NSCopying>
/// Whether enabled.
@property BOOL enabled;
/// The reference node.
@property (retain, nonatomic, nullable) SKNode *referenceNode;
/// Class method: position x.
+ (instancetype)positionX:(SKRange *)range;
/// Class method: position y.
+ (instancetype)positionY:(SKRange *)range;
/// Class method: position x y.
+ (instancetype)positionX:(SKRange *)xRange Y:(SKRange *)yRange;
/// Class method: distance to node.
+ (instancetype)distance:(SKRange *)range toNode:(SKNode *)node;
/// Class method: distance to point.
+ (instancetype)distance:(SKRange *)range toPoint:(CGPoint)point;
/// Class method: distance to point in node.
+ (instancetype)distance:(SKRange *)range toPoint:(CGPoint)point inNode:(SKNode *)node;
/// Class method: z rotation.
+ (instancetype)zRotation:(SKRange *)zRange;
/// Class method: orient to node offset.
+ (instancetype)orientToNode:(SKNode *)node offset:(SKRange *)radians;
/// Class method: orient to point offset.
+ (instancetype)orientToPoint:(CGPoint)point offset:(SKRange *)radians;
/// Class method: orient to point in node offset.
+ (instancetype)orientToPoint:(CGPoint)point inNode:(SKNode *)node offset:(SKRange *)radians;
@end
NS_ASSUME_NONNULL_END
