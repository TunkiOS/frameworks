#pragma once
#import <Foundation/Foundation.h>
#import <SpriteKit/SpriteKitBase.h>
/// Angle limits that restrict how far a joint may bend during inverse-kinematics reaching.
SK_EXPORT API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10)) @interface SKReachConstraints : NSObject <NSSecureCoding>
/// The smallest joint angle allowed, in radians.
@property (nonatomic, assign) CGFloat lowerAngleLimit;
/// The largest joint angle allowed, in radians.
@property (nonatomic, assign) CGFloat upperAngleLimit;
/// Initializes constraints with the given minimum and maximum joint angles, in radians.
- (instancetype)initWithLowerAngleLimit:(CGFloat)lowerAngleLimit upperAngleLimit:(CGFloat)upperAngleLimit NS_DESIGNATED_INITIALIZER;
@end
