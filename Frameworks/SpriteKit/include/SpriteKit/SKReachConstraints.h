#pragma once
#import <Foundation/Foundation.h>
#import <SpriteKit/SpriteKitBase.h>
/// The reach constraints class.
SK_EXPORT API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10)) @interface SKReachConstraints : NSObject <NSSecureCoding>
/// The lower angle limit.
@property (nonatomic, assign) CGFloat lowerAngleLimit;
/// The upper angle limit.
@property (nonatomic, assign) CGFloat upperAngleLimit;
/// Instance method: init with lower angle limit upper angle limit.
- (instancetype)initWithLowerAngleLimit:(CGFloat)lowerAngleLimit upperAngleLimit:(CGFloat)upperAngleLimit NS_DESIGNATED_INITIALIZER;
@end
