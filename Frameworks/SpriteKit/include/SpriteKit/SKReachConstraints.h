#pragma once
#import <Foundation/Foundation.h>
#import <SpriteKit/SpriteKitBase.h>
NS_ASSUME_NONNULL_BEGIN
/// The range of angles a node may turn to, relative to its parent, when a reach action bends the chain it belongs to.
/// Assign it to a node's `reachConstraints`; later changes to the limits reach the nodes that use it.
SK_EXPORT API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10)) @interface SKReachConstraints : NSObject <NSSecureCoding>
/// The lowest angle the node may turn to, in radians.
@property (nonatomic, assign) CGFloat lowerAngleLimit;
/// The highest angle the node may turn to, in radians.
@property (nonatomic, assign) CGFloat upperAngleLimit;
/// Makes limits from a lowest and a highest angle, both in radians.
- (instancetype)initWithLowerAngleLimit:(CGFloat)lowerAngleLimit upperAngleLimit:(CGFloat)upperAngleLimit NS_DESIGNATED_INITIALIZER;
@end
NS_ASSUME_NONNULL_END
