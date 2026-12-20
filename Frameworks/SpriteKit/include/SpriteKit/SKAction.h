#pragma once
#import <Foundation/Foundation.h>
#import <SpriteKit/SpriteKitBase.h>
@class SKNode;
@class SKTexture;
/// A set of related constants.
typedef NS_ENUM(NSInteger, SKActionTimingMode) {
    /// Action timing linear.
    SKActionTimingLinear,
    /// Action timing ease in.
    SKActionTimingEaseIn,
    /// Action timing ease out.
    SKActionTimingEaseOut,
    /// Action timing ease in ease out.
    SKActionTimingEaseInEaseOut
} NS_ENUM_AVAILABLE(10_9, 7_0);
typedef float (^SKActionTimingFunction)(float time);
NS_ASSUME_NONNULL_BEGIN
/// The action class.
SK_EXPORT @interface SKAction : NSObject <NSCopying, NSSecureCoding>
/// The duration.
@property (nonatomic) NSTimeInterval duration;
/// The timing mode.
@property (nonatomic) SKActionTimingMode timingMode;
/// The timing function.
@property (nonatomic) SKActionTimingFunction timingFunction API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// The speed.
@property (nonatomic) CGFloat speed;
/// Instance method: reversed action.
- (SKAction *)reversedAction;
@end
/// Additions to action class (actions).
@interface SKAction (SKActions)
/// Class method: move by duration.
+ (SKAction *)moveBy:(CGVector)delta duration:(NSTimeInterval)duration;
/// Class method: move by x y duration.
+ (SKAction *)moveByX:(CGFloat)deltaX y:(CGFloat)deltaY duration:(NSTimeInterval)duration;
/// Class method: move to duration.
+ (SKAction *)moveTo:(CGPoint)location duration:(NSTimeInterval)duration;
/// Class method: move to x duration.
+ (SKAction *)moveToX:(CGFloat)x duration:(NSTimeInterval)duration;
/// Class method: move to y duration.
+ (SKAction *)moveToY:(CGFloat)y duration:(NSTimeInterval)duration;
/// Class method: rotate by angle duration.
+ (SKAction *)rotateByAngle:(CGFloat)radians duration:(NSTimeInterval)duration;
/// Class method: rotate to angle duration.
+ (SKAction *)rotateToAngle:(CGFloat)radians duration:(NSTimeInterval)duration;
/// Class method: rotate to angle duration shortest unit arc.
+ (SKAction *)rotateToAngle:(CGFloat)radians duration:(NSTimeInterval)duration shortestUnitArc:(BOOL)shortestUnitArc;
/// Class method: resize by width height duration.
+ (SKAction *)resizeByWidth:(CGFloat)width height:(CGFloat)height duration:(NSTimeInterval)duration;
/// Class method: resize to width height duration.
+ (SKAction *)resizeToWidth:(CGFloat)width height:(CGFloat)height duration:(NSTimeInterval)duration;
/// Class method: resize to width duration.
+ (SKAction *)resizeToWidth:(CGFloat)width duration:(NSTimeInterval)duration;
/// Class method: resize to height duration.
+ (SKAction *)resizeToHeight:(CGFloat)height duration:(NSTimeInterval)duration;
/// Class method: scale by duration.
+ (SKAction *)scaleBy:(CGFloat)scale duration:(NSTimeInterval)duration;
/// Class method: scale x by y duration.
+ (SKAction *)scaleXBy:(CGFloat)xScale y:(CGFloat)yScale duration:(NSTimeInterval)duration;
/// Class method: scale to duration.
+ (SKAction *)scaleTo:(CGFloat)scale duration:(NSTimeInterval)duration;
/// Class method: scale x to y duration.
+ (SKAction *)scaleXTo:(CGFloat)xScale y:(CGFloat)yScale duration:(NSTimeInterval)duration;
/// Class method: scale x to duration.
+ (SKAction *)scaleXTo:(CGFloat)scale duration:(NSTimeInterval)duration;
/// Class method: scale y to duration.
+ (SKAction *)scaleYTo:(CGFloat)scale duration:(NSTimeInterval)duration;
/// Class method: scale to size duration.
+ (SKAction *)scaleToSize:(CGSize)size duration:(NSTimeInterval)duration API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Class method: sequence.
+ (SKAction *)sequence:(NSArray<SKAction*> *)actions;
/// Class method: group.
+ (SKAction *)group:(NSArray<SKAction*> *)actions;
/// Class method: repeat action count.
+ (SKAction *)repeatAction:(SKAction *)action count:(NSUInteger)count;
/// Class method: repeat action forever.
+ (SKAction *)repeatActionForever:(SKAction *)action;
/// Class method: fade in with duration.
+ (SKAction *)fadeInWithDuration:(NSTimeInterval)duration;
/// Class method: fade out with duration.
+ (SKAction *)fadeOutWithDuration:(NSTimeInterval)duration;
/// Class method: fade alpha by duration.
+ (SKAction *)fadeAlphaBy:(CGFloat)factor duration:(NSTimeInterval)duration;
/// Class method: fade alpha to duration.
+ (SKAction *)fadeAlphaTo:(CGFloat)alpha duration:(NSTimeInterval)duration;
/// Class method: hide.
+ (SKAction *)hide API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Class method: unhide.
+ (SKAction *)unhide API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Class method: set texture.
+ (SKAction *)setTexture:(SKTexture *)texture API_AVAILABLE(ios(7.1), tvos(7.1), watchos(1.0), macos(10.10));
/// Class method: set normal texture.
+ (SKAction *)setNormalTexture:(SKTexture *)texture API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));;
/// Class method: set texture resize.
+ (SKAction *)setTexture:(SKTexture *)texture resize:(BOOL)resize API_AVAILABLE(ios(7.1), tvos(7.1), watchos(1.0), macos(10.10));
/// Class method: set normal texture resize.
+ (SKAction *)setNormalTexture:(SKTexture *)texture resize:(BOOL)resize API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Class method: animate with textures time per frame.
+ (SKAction *)animateWithTextures:(NSArray<SKTexture*> *)textures timePerFrame:(NSTimeInterval)sec;
/// Class method: animate with normal textures time per frame.
+ (SKAction *)animateWithNormalTextures:(NSArray<SKTexture*> *)textures timePerFrame:(NSTimeInterval)sec API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Class method: animate with textures time per frame resize restore.
+ (SKAction *)animateWithTextures:(NSArray<SKTexture*> *)textures timePerFrame:(NSTimeInterval)sec resize:(BOOL)resize restore:(BOOL)restore;
/// Class method: animate with normal textures time per frame resize restore.
+ (SKAction *)animateWithNormalTextures:(NSArray<SKTexture*> *)textures timePerFrame:(NSTimeInterval)sec resize:(BOOL)resize restore:(BOOL)restore API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Class method: play sound file named wait for completion.
+ (SKAction *)playSoundFileNamed:(NSString*)soundFile waitForCompletion:(BOOL)wait;
/// Class method: colorize with color color blend factor duration.
+ (SKAction *)colorizeWithColor:(SKColor *)color colorBlendFactor:(CGFloat)colorBlendFactor duration:(NSTimeInterval)duration;
/// Class method: colorize with color blend factor duration.
+ (SKAction *)colorizeWithColorBlendFactor:(CGFloat)colorBlendFactor duration:(NSTimeInterval)sec;
/// Class method: falloff to duration.
+ (SKAction *)falloffTo:(float)falloff duration:(NSTimeInterval)duration API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Class method: falloff by duration.
+ (SKAction *)falloffBy:(float)falloff duration:(NSTimeInterval)duration API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Class method: follow path duration.
+ (SKAction *)followPath:(CGPathRef)path duration:(NSTimeInterval)duration;
/// Class method: follow path as offset orient to path duration.
+ (SKAction *)followPath:(CGPathRef)path asOffset:(BOOL)offset orientToPath:(BOOL)orient duration:(NSTimeInterval)duration;
/// Class method: follow path speed.
+ (SKAction *)followPath:(CGPathRef)path speed:(CGFloat)speed;
/// Class method: follow path as offset orient to path speed.
+ (SKAction *)followPath:(CGPathRef)path asOffset:(BOOL)offset orientToPath:(BOOL)orient speed:(CGFloat)speed;
/// Class method: speed by duration.
+ (SKAction *)speedBy:(CGFloat)speed duration:(NSTimeInterval)duration;
/// Class method: speed to duration.
+ (SKAction *)speedTo:(CGFloat)speed duration:(NSTimeInterval)duration;
/// Class method: reach to root node duration.
+ (SKAction *)reachTo:(CGPoint)position rootNode:(SKNode *)root duration:(NSTimeInterval)duration API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Class method: reach to root node velocity.
+ (SKAction *)reachTo:(CGPoint)position rootNode:(SKNode *)root velocity:(CGFloat)velocity API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Class method: reach to node root node duration.
+ (SKAction *)reachToNode:(SKNode *)node rootNode:(SKNode *)root duration:(NSTimeInterval)sec API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Class method: reach to node root node velocity.
+ (SKAction *)reachToNode:(SKNode *)node rootNode:(SKNode *)root velocity:(CGFloat)velocity API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Class method: strength to duration.
+ (SKAction *)strengthTo:(float)strength duration:(NSTimeInterval)duration API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Class method: strength by duration.
+ (SKAction *)strengthBy:(float)strength duration:(NSTimeInterval)duration API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Class method: wait for duration.
+ (SKAction *)waitForDuration:(NSTimeInterval)duration;
/// Class method: wait for duration with range.
+ (SKAction *)waitForDuration:(NSTimeInterval)duration withRange:(NSTimeInterval)durationRange;
/// Class method: remove from parent.
+ (SKAction *)removeFromParent;
/// Class method: perform selector on target.
+ (SKAction *)performSelector:(SEL)selector onTarget:(id)target;
/// Class method: run block.
+ (SKAction *)runBlock:(dispatch_block_t)block;
/// Class method: run block queue.
+ (SKAction *)runBlock:(dispatch_block_t)block queue:(dispatch_queue_t)queue;
/// Class method: run action on child with name.
+ (SKAction *)runAction:(SKAction *)action onChildWithName:(NSString*)name;
/// Class method: custom action with duration action block.
+ (SKAction *)customActionWithDuration:(NSTimeInterval)duration actionBlock:(void (^)(SKNode *node, CGFloat elapsedTime))block;
/// Class method: action named.
+ (nullable SKAction *)actionNamed:(NSString *)name API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Class method: action named duration.
+ (nullable SKAction *)actionNamed:(NSString *)name duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Class method: action named from url.
+ (nullable SKAction *)actionNamed:(NSString *)name fromURL:(NSURL *)url API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Class method: action named from url duration.
+ (nullable SKAction *)actionNamed:(NSString *)name fromURL:(NSURL *)url duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
@end
/// Additions to action class (node with physics body).
@interface SKAction (NodeWithPhysicsBody)
/// Class method: change charge to duration.
+ (SKAction *)changeChargeTo:(float)v duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Class method: change charge by duration.
+ (SKAction *)changeChargeBy:(float)v duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Class method: change mass to duration.
+ (SKAction *)changeMassTo:(float)v duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Class method: change mass by duration.
+ (SKAction *)changeMassBy:(float)v duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Class method: apply force duration.
+ (SKAction *)applyForce:(CGVector)force duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));;
/// Class method: apply force at point duration.
+ (SKAction *)applyForce:(CGVector)force atPoint:(CGPoint)point duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Class method: apply torque duration.
+ (SKAction *)applyTorque:(CGFloat)torque duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Class method: apply impulse duration.
+ (SKAction *)applyImpulse:(CGVector)impulse duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Class method: apply impulse at point duration.
+ (SKAction *)applyImpulse:(CGVector)impulse atPoint:(CGPoint)point duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Class method: apply angular impulse duration.
+ (SKAction *)applyAngularImpulse:(CGFloat)impulse duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));;
@end
/// Additions to action class (playback control).
@interface SKAction (PlaybackControl)
/// Class method: play.
+ (SKAction *)play API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Class method: pause.
+ (SKAction *)pause API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Class method: stop.
+ (SKAction *)stop API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Class method: change playback rate to duration.
+ (SKAction *)changePlaybackRateTo:(float)v duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));;
/// Class method: change playback rate by duration.
+ (SKAction *)changePlaybackRateBy:(float)v duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));;
@end
/// Additions to action class (mixer control).
@interface SKAction (MixerControl)
/// Class method: change volume to duration.
+ (SKAction *)changeVolumeTo:(float)v duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));;
/// Class method: change volume by duration.
+ (SKAction *)changeVolumeBy:(float)v duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));;
@end
NS_ASSUME_NONNULL_END
