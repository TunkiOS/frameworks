#pragma once
#import <Foundation/Foundation.h>
#import <SpriteKit/SpriteKitBase.h>
@class SKNode;
@class SKTexture;
/// Easing curves that shape how an action's progress maps onto elapsed time.
typedef NS_ENUM(NSInteger, SKActionTimingMode) {
    /// Progress advances at a constant rate.
    SKActionTimingLinear,
    /// Progress starts slowly and accelerates.
    SKActionTimingEaseIn,
    /// Progress starts quickly and decelerates toward the end.
    SKActionTimingEaseOut,
    /// Progress is slow at both the start and the end, fastest in the middle.
    SKActionTimingEaseInEaseOut
} NS_ENUM_AVAILABLE(10_9, 7_0);
typedef float (^SKActionTimingFunction)(float time);
NS_ASSUME_NONNULL_BEGIN
/// A unit of change (movement, fade, sound, custom code and so on) that a node can run over time.
SK_EXPORT @interface SKAction : NSObject <NSCopying, NSSecureCoding>
/// How long the action takes to complete, in seconds.
@property (nonatomic) NSTimeInterval duration;
/// The preset easing curve applied to the action's progress.
@property (nonatomic) SKActionTimingMode timingMode;
/// A custom easing block that maps normalized time (0 to 1) to normalized progress; overrides the timing mode when set.
@property (nonatomic) SKActionTimingFunction timingFunction API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// A multiplier applied to how fast the action runs; 1.0 is normal speed.
@property (nonatomic) CGFloat speed;
/// Returns an action that undoes this one by running its effect backwards.
- (SKAction *)reversedAction;
@end
/// Factory methods for creating the standard SpriteKit actions.
@interface SKAction (SKActions)
/// Creates an action that moves a node by a relative vector over the given duration.
+ (SKAction *)moveBy:(CGVector)delta duration:(NSTimeInterval)duration;
/// Creates an action that moves a node by relative x and y offsets over the given duration.
+ (SKAction *)moveByX:(CGFloat)deltaX y:(CGFloat)deltaY duration:(NSTimeInterval)duration;
/// Creates an action that moves a node to an absolute position in its parent over the given duration.
+ (SKAction *)moveTo:(CGPoint)location duration:(NSTimeInterval)duration;
/// Creates an action that moves a node to an absolute x coordinate, leaving y unchanged.
+ (SKAction *)moveToX:(CGFloat)x duration:(NSTimeInterval)duration;
/// Creates an action that moves a node to an absolute y coordinate, leaving x unchanged.
+ (SKAction *)moveToY:(CGFloat)y duration:(NSTimeInterval)duration;
/// Creates an action that rotates a node by a relative angle in radians.
+ (SKAction *)rotateByAngle:(CGFloat)radians duration:(NSTimeInterval)duration;
/// Creates an action that rotates a node to an absolute angle in radians.
+ (SKAction *)rotateToAngle:(CGFloat)radians duration:(NSTimeInterval)duration;
/// Creates an action that rotates a node to an absolute angle in radians, optionally taking the shorter way around the circle.
+ (SKAction *)rotateToAngle:(CGFloat)radians duration:(NSTimeInterval)duration shortestUnitArc:(BOOL)shortestUnitArc;
/// Creates an action that changes a node's size by relative width and height amounts.
+ (SKAction *)resizeByWidth:(CGFloat)width height:(CGFloat)height duration:(NSTimeInterval)duration;
/// Creates an action that resizes a node to an absolute width and height.
+ (SKAction *)resizeToWidth:(CGFloat)width height:(CGFloat)height duration:(NSTimeInterval)duration;
/// Creates an action that resizes a node to an absolute width, leaving its height unchanged.
+ (SKAction *)resizeToWidth:(CGFloat)width duration:(NSTimeInterval)duration;
/// Creates an action that resizes a node to an absolute height, leaving its width unchanged.
+ (SKAction *)resizeToHeight:(CGFloat)height duration:(NSTimeInterval)duration;
/// Creates an action that multiplies a node's x and y scale by a factor.
+ (SKAction *)scaleBy:(CGFloat)scale duration:(NSTimeInterval)duration;
/// Creates an action that multiplies a node's x and y scales by separate factors.
+ (SKAction *)scaleXBy:(CGFloat)xScale y:(CGFloat)yScale duration:(NSTimeInterval)duration;
/// Creates an action that sets a node's x and y scale to an absolute value.
+ (SKAction *)scaleTo:(CGFloat)scale duration:(NSTimeInterval)duration;
/// Creates an action that sets a node's x and y scales to separate absolute values.
+ (SKAction *)scaleXTo:(CGFloat)xScale y:(CGFloat)yScale duration:(NSTimeInterval)duration;
/// Creates an action that sets only a node's x scale to an absolute value.
+ (SKAction *)scaleXTo:(CGFloat)scale duration:(NSTimeInterval)duration;
/// Creates an action that sets only a node's y scale to an absolute value.
+ (SKAction *)scaleYTo:(CGFloat)scale duration:(NSTimeInterval)duration;
/// Creates an action that scales a node so that its size reaches the given dimensions.
+ (SKAction *)scaleToSize:(CGSize)size duration:(NSTimeInterval)duration API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Creates an action that runs the given actions one after another.
+ (SKAction *)sequence:(NSArray<SKAction*> *)actions;
/// Creates an action that runs the given actions at the same time.
+ (SKAction *)group:(NSArray<SKAction*> *)actions;
/// Creates an action that runs another action a fixed number of times.
+ (SKAction *)repeatAction:(SKAction *)action count:(NSUInteger)count;
/// Creates an action that runs another action over and over until it is removed.
+ (SKAction *)repeatActionForever:(SKAction *)action;
/// Creates an action that animates a node's alpha to 1.0.
+ (SKAction *)fadeInWithDuration:(NSTimeInterval)duration;
/// Creates an action that animates a node's alpha to 0.0.
+ (SKAction *)fadeOutWithDuration:(NSTimeInterval)duration;
/// Creates an action that changes a node's alpha by a relative amount.
+ (SKAction *)fadeAlphaBy:(CGFloat)factor duration:(NSTimeInterval)duration;
/// Creates an action that animates a node's alpha to an absolute value.
+ (SKAction *)fadeAlphaTo:(CGFloat)alpha duration:(NSTimeInterval)duration;
/// Creates an instantaneous action that hides a node.
+ (SKAction *)hide API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Creates an instantaneous action that makes a hidden node visible again.
+ (SKAction *)unhide API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Creates an instantaneous action that replaces a sprite's texture, resizing the sprite to fit.
+ (SKAction *)setTexture:(SKTexture *)texture API_AVAILABLE(ios(7.1), tvos(7.1), watchos(1.0), macos(10.10));
/// Creates an instantaneous action that replaces a sprite's normal-map texture, resizing the sprite to fit.
+ (SKAction *)setNormalTexture:(SKTexture *)texture API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));;
/// Creates an instantaneous action that replaces a sprite's texture, optionally resizing the sprite to match.
+ (SKAction *)setTexture:(SKTexture *)texture resize:(BOOL)resize API_AVAILABLE(ios(7.1), tvos(7.1), watchos(1.0), macos(10.10));
/// Creates an instantaneous action that replaces a sprite's normal-map texture, optionally resizing the sprite to match.
+ (SKAction *)setNormalTexture:(SKTexture *)texture resize:(BOOL)resize API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Creates an action that cycles a sprite through the textures, showing each for the given number of seconds.
+ (SKAction *)animateWithTextures:(NSArray<SKTexture*> *)textures timePerFrame:(NSTimeInterval)sec;
/// Creates an action that cycles a sprite's normal-map texture through the given textures, showing each for the given number of seconds.
+ (SKAction *)animateWithNormalTextures:(NSArray<SKTexture*> *)textures timePerFrame:(NSTimeInterval)sec API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Creates a texture-animation action with options to resize the sprite for each frame and to restore the original texture when done.
+ (SKAction *)animateWithTextures:(NSArray<SKTexture*> *)textures timePerFrame:(NSTimeInterval)sec resize:(BOOL)resize restore:(BOOL)restore;
/// Creates a normal-texture animation action with options to resize the sprite for each frame and to restore the original texture when done.
+ (SKAction *)animateWithNormalTextures:(NSArray<SKTexture*> *)textures timePerFrame:(NSTimeInterval)sec resize:(BOOL)resize restore:(BOOL)restore API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Creates an action that plays a sound file from the app bundle, optionally holding the action until the sound ends.
+ (SKAction *)playSoundFileNamed:(NSString*)soundFile waitForCompletion:(BOOL)wait;
/// Creates an action that animates a sprite's color and color blend factor to the given values.
+ (SKAction *)colorizeWithColor:(SKColor *)color colorBlendFactor:(CGFloat)colorBlendFactor duration:(NSTimeInterval)duration;
/// Creates an action that animates only a sprite's color blend factor.
+ (SKAction *)colorizeWithColorBlendFactor:(CGFloat)colorBlendFactor duration:(NSTimeInterval)sec;
/// Creates an action that animates a light's falloff to an absolute value.
+ (SKAction *)falloffTo:(float)falloff duration:(NSTimeInterval)duration API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Creates an action that changes a light's falloff by a relative amount.
+ (SKAction *)falloffBy:(float)falloff duration:(NSTimeInterval)duration API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Creates an action that moves a node along a path over the given duration, treating the path as absolute coordinates.
+ (SKAction *)followPath:(CGPathRef)path duration:(NSTimeInterval)duration;
/// Creates an action that moves a node along a path over the given duration, optionally treating points as offsets and rotating the node to face along the path.
+ (SKAction *)followPath:(CGPathRef)path asOffset:(BOOL)offset orientToPath:(BOOL)orient duration:(NSTimeInterval)duration;
/// Creates an action that moves a node along a path at a constant speed in points per second.
+ (SKAction *)followPath:(CGPathRef)path speed:(CGFloat)speed;
/// Creates an action that moves a node along a path at a constant speed, optionally treating points as offsets and rotating the node to face along the path.
+ (SKAction *)followPath:(CGPathRef)path asOffset:(BOOL)offset orientToPath:(BOOL)orient speed:(CGFloat)speed;
/// Creates an action that changes a node's speed multiplier by a relative amount.
+ (SKAction *)speedBy:(CGFloat)speed duration:(NSTimeInterval)duration;
/// Creates an action that animates a node's speed multiplier to an absolute value.
+ (SKAction *)speedTo:(CGFloat)speed duration:(NSTimeInterval)duration;
/// Creates an inverse-kinematics action that moves a joint chain's end toward a position, within the given duration.
+ (SKAction *)reachTo:(CGPoint)position rootNode:(SKNode *)root duration:(NSTimeInterval)duration API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Creates an inverse-kinematics action that moves a joint chain's end toward a position at the given velocity.
+ (SKAction *)reachTo:(CGPoint)position rootNode:(SKNode *)root velocity:(CGFloat)velocity API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Creates an inverse-kinematics action that moves a joint chain's end toward another node, within the given duration.
+ (SKAction *)reachToNode:(SKNode *)node rootNode:(SKNode *)root duration:(NSTimeInterval)sec API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Creates an inverse-kinematics action that moves a joint chain's end toward another node at the given velocity.
+ (SKAction *)reachToNode:(SKNode *)node rootNode:(SKNode *)root velocity:(CGFloat)velocity API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Creates an action that animates a field node's strength to an absolute value.
+ (SKAction *)strengthTo:(float)strength duration:(NSTimeInterval)duration API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Creates an action that changes a field node's strength by a relative amount.
+ (SKAction *)strengthBy:(float)strength duration:(NSTimeInterval)duration API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Creates an action that does nothing for the given number of seconds, typically used as a delay in a sequence.
+ (SKAction *)waitForDuration:(NSTimeInterval)duration;
/// Creates a delay action whose length is the duration plus or minus a random amount up to half of the given range.
+ (SKAction *)waitForDuration:(NSTimeInterval)duration withRange:(NSTimeInterval)durationRange;
/// Creates an instantaneous action that removes the node from its parent.
+ (SKAction *)removeFromParent;
/// Creates an instantaneous action that calls the given selector on the target object.
+ (SKAction *)performSelector:(SEL)selector onTarget:(id)target;
/// Creates an instantaneous action that invokes a block.
+ (SKAction *)runBlock:(dispatch_block_t)block;
/// Creates an instantaneous action that invokes a block on the given dispatch queue.
+ (SKAction *)runBlock:(dispatch_block_t)block queue:(dispatch_queue_t)queue;
/// Creates an action that runs another action on the child node with the given name.
+ (SKAction *)runAction:(SKAction *)action onChildWithName:(NSString*)name;
/// Creates an action that calls a block every frame for the given duration, passing the node and the elapsed time in seconds.
+ (SKAction *)customActionWithDuration:(NSTimeInterval)duration actionBlock:(void (^)(SKNode *node, CGFloat elapsedTime))block;
/// Loads a pre-built action by name from the app's action files, or returns nil if it cannot be found.
+ (nullable SKAction *)actionNamed:(NSString *)name API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Loads a pre-built action by name and overrides its duration in seconds; returns nil if it cannot be found.
+ (nullable SKAction *)actionNamed:(NSString *)name duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Loads a pre-built action by name from the action file at the URL, or returns nil on failure.
+ (nullable SKAction *)actionNamed:(NSString *)name fromURL:(NSURL *)url API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Loads a pre-built action by name from the action file at the URL and overrides its duration in seconds; returns nil on failure.
+ (nullable SKAction *)actionNamed:(NSString *)name fromURL:(NSURL *)url duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
@end
/// Actions that act on a node's physics body.
@interface SKAction (NodeWithPhysicsBody)
/// Creates an action that animates a physics body's electric charge to an absolute value.
+ (SKAction *)changeChargeTo:(float)v duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Creates an action that changes a physics body's electric charge by a relative amount.
+ (SKAction *)changeChargeBy:(float)v duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Creates an action that animates a physics body's mass to an absolute value.
+ (SKAction *)changeMassTo:(float)v duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Creates an action that changes a physics body's mass by a relative amount.
+ (SKAction *)changeMassBy:(float)v duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Creates an action that applies a constant force to a physics body for the given duration.
+ (SKAction *)applyForce:(CGVector)force duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));;
/// Creates an action that applies a constant force at a specific point on a physics body for the given duration.
+ (SKAction *)applyForce:(CGVector)force atPoint:(CGPoint)point duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Creates an action that applies a constant torque to a physics body for the given duration.
+ (SKAction *)applyTorque:(CGFloat)torque duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Creates an action that applies a one-time impulse to a physics body, spread over the given duration.
+ (SKAction *)applyImpulse:(CGVector)impulse duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Creates an action that applies a one-time impulse at a specific point on a physics body.
+ (SKAction *)applyImpulse:(CGVector)impulse atPoint:(CGPoint)point duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Creates an action that applies a one-time angular impulse to a physics body.
+ (SKAction *)applyAngularImpulse:(CGFloat)impulse duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));;
@end
/// Actions that control playback of an audio node.
@interface SKAction (PlaybackControl)
/// Creates an instantaneous action that starts playback of an audio node.
+ (SKAction *)play API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Creates an instantaneous action that pauses playback of an audio node.
+ (SKAction *)pause API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Creates an instantaneous action that stops playback of an audio node.
+ (SKAction *)stop API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Creates an action that animates an audio node's playback rate to an absolute value.
+ (SKAction *)changePlaybackRateTo:(float)v duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));;
/// Creates an action that changes an audio node's playback rate by a relative amount.
+ (SKAction *)changePlaybackRateBy:(float)v duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));;
@end
/// Actions that adjust the mixer settings of an audio node.
@interface SKAction (MixerControl)
/// Creates an action that animates an audio node's volume to an absolute value.
+ (SKAction *)changeVolumeTo:(float)v duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));;
/// Creates an action that changes an audio node's volume by a relative amount.
+ (SKAction *)changeVolumeBy:(float)v duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));;
@end
NS_ASSUME_NONNULL_END
