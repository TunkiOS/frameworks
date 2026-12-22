#pragma once
#import <Foundation/Foundation.h>
#import <SpriteKit/SpriteKitBase.h>
@class SKNode;
@class SKTexture;
/// How an action spreads its change over its duration.
typedef NS_ENUM(NSInteger, SKActionTimingMode) {
    /// At an even pace from start to end.
    SKActionTimingLinear,
    /// Slowly at first, speeding up toward the end.
    SKActionTimingEaseIn,
    /// Quickly at first, slowing down toward the end.
    SKActionTimingEaseOut,
    /// Slowly at both ends and fastest in the middle.
    SKActionTimingEaseInEaseOut
} NS_ENUM_AVAILABLE(10_9, 7_0);
/// A block that maps how much of an action's time has passed, from 0 to 1, to how much of its change should be done.
typedef float (^SKActionTimingFunction)(float time);
NS_ASSUME_NONNULL_BEGIN
/// A change a node makes over time when it runs the action: moving, turning, fading, swapping textures, waiting, calling code, or a sequence or group of other actions.
/// Make actions with the class methods and start them with the node's `runAction:`.
/// See https://developer.apple.com/documentation/spritekit/skaction
SK_EXPORT @interface SKAction : NSObject <NSCopying, NSSecureCoding>
/// How long the action takes, in seconds. Setting it stretches or shrinks the action, including any actions inside it.
@property (nonatomic) NSTimeInterval duration;
/// How the action spreads its change over its duration; linear by default.
@property (nonatomic) SKActionTimingMode timingMode;
/// A block that reshapes the action's pace, in place of the timing mode. Ours stores the block but does not use it yet; reading it before one is set gives a block that changes nothing.
@property (nonatomic) SKActionTimingFunction timingFunction API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// How fast the action runs: 2 takes half the time, 0.5 twice as long. 1 by default.
@property (nonatomic) CGFloat speed;
/// A new action that undoes this one, such as moving back by the same amount; sequences run backwards. Actions toward a fixed target, such as `moveTo:duration:`, reverse to a wait of the same length; actions that run code, set textures or act on physics reverse to themselves.
- (SKAction *)reversedAction;
@end
/// The kinds of action the framework provides.
@interface SKAction (SKActions)
/// Moves the node by the vector, in points, over the duration in seconds.
+ (SKAction *)moveBy:(CGVector)delta duration:(NSTimeInterval)duration;
/// Moves the node by x and y points over the duration.
+ (SKAction *)moveByX:(CGFloat)deltaX y:(CGFloat)deltaY duration:(NSTimeInterval)duration;
/// Moves the node to a point in its parent's coordinates over the duration.
+ (SKAction *)moveTo:(CGPoint)location duration:(NSTimeInterval)duration;
/// Moves the node to the x coordinate over the duration, leaving y alone.
+ (SKAction *)moveToX:(CGFloat)x duration:(NSTimeInterval)duration;
/// Moves the node to the y coordinate over the duration, leaving x alone.
+ (SKAction *)moveToY:(CGFloat)y duration:(NSTimeInterval)duration;
/// Turns the node by the angle, in radians, over the duration; positive is counterclockwise.
+ (SKAction *)rotateByAngle:(CGFloat)radians duration:(NSTimeInterval)duration;
/// Turns the node to the angle, in radians, over the duration, going straight from its current angle without wrapping.
+ (SKAction *)rotateToAngle:(CGFloat)radians duration:(NSTimeInterval)duration;
/// Like `rotateToAngle:duration:`; with `shortestUnitArc` YES the node turns whichever way round is shorter.
+ (SKAction *)rotateToAngle:(CGFloat)radians duration:(NSTimeInterval)duration shortestUnitArc:(BOOL)shortestUnitArc;
/// Grows a sprite's size by the width and height, in points, over the duration.
+ (SKAction *)resizeByWidth:(CGFloat)width height:(CGFloat)height duration:(NSTimeInterval)duration;
/// Changes a sprite's size to the width and height, in points, over the duration.
+ (SKAction *)resizeToWidth:(CGFloat)width height:(CGFloat)height duration:(NSTimeInterval)duration;
/// Changes a sprite's width over the duration, leaving its height alone.
+ (SKAction *)resizeToWidth:(CGFloat)width duration:(NSTimeInterval)duration;
/// Changes a sprite's height over the duration, leaving its width alone.
+ (SKAction *)resizeToHeight:(CGFloat)height duration:(NSTimeInterval)duration;
/// Multiplies the node's x and y scales by the factor over the duration.
+ (SKAction *)scaleBy:(CGFloat)scale duration:(NSTimeInterval)duration;
/// Multiplies the node's x and y scales by their own factors over the duration.
+ (SKAction *)scaleXBy:(CGFloat)xScale y:(CGFloat)yScale duration:(NSTimeInterval)duration;
/// Changes the node's x and y scales to the value over the duration.
+ (SKAction *)scaleTo:(CGFloat)scale duration:(NSTimeInterval)duration;
/// Changes the node's x and y scales to their own values over the duration.
+ (SKAction *)scaleXTo:(CGFloat)xScale y:(CGFloat)yScale duration:(NSTimeInterval)duration;
/// Changes the node's x scale to the value over the duration, leaving y alone.
+ (SKAction *)scaleXTo:(CGFloat)scale duration:(NSTimeInterval)duration;
/// Changes the node's y scale to the value over the duration, leaving x alone.
+ (SKAction *)scaleYTo:(CGFloat)scale duration:(NSTimeInterval)duration;
/// Changes the node's scales over the duration until it is drawn at the size, in points.
+ (SKAction *)scaleToSize:(CGSize)size duration:(NSTimeInterval)duration API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Runs the actions one after another; it lasts as long as all of them together.
+ (SKAction *)sequence:(NSArray<SKAction*> *)actions;
/// Starts the actions together; it lasts until the longest of them ends.
+ (SKAction *)group:(NSArray<SKAction*> *)actions;
/// Runs the action the given number of times in a row.
+ (SKAction *)repeatAction:(SKAction *)action count:(NSUInteger)count;
/// Runs the action again each time it ends, until the action is removed from the node.
+ (SKAction *)repeatActionForever:(SKAction *)action;
/// Raises the node's alpha to 1 over the duration.
+ (SKAction *)fadeInWithDuration:(NSTimeInterval)duration;
/// Lowers the node's alpha to 0 over the duration.
+ (SKAction *)fadeOutWithDuration:(NSTimeInterval)duration;
/// Changes the node's alpha by the amount over the duration.
+ (SKAction *)fadeAlphaBy:(CGFloat)factor duration:(NSTimeInterval)duration;
/// Changes the node's alpha to the value over the duration.
+ (SKAction *)fadeAlphaTo:(CGFloat)alpha duration:(NSTimeInterval)duration;
/// Hides the node at once. Its reverse shows it.
+ (SKAction *)hide API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Shows a hidden node at once. Its reverse hides it.
+ (SKAction *)unhide API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Gives a sprite the texture at once, keeping the sprite's size.
+ (SKAction *)setTexture:(SKTexture *)texture API_AVAILABLE(ios(7.1), tvos(7.1), watchos(1.0), macos(10.10));
/// Gives a sprite the normal map at once.
+ (SKAction *)setNormalTexture:(SKTexture *)texture API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));;
/// Gives a sprite the texture at once; with `resize` YES the sprite also takes the texture's size.
+ (SKAction *)setTexture:(SKTexture *)texture resize:(BOOL)resize API_AVAILABLE(ios(7.1), tvos(7.1), watchos(1.0), macos(10.10));
/// Gives a sprite the normal map at once; with `resize` YES the sprite also takes the texture's size.
+ (SKAction *)setNormalTexture:(SKTexture *)texture resize:(BOOL)resize API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Shows the textures on a sprite one after another, each for the time per frame in seconds, and leaves the last one up.
+ (SKAction *)animateWithTextures:(NSArray<SKTexture*> *)textures timePerFrame:(NSTimeInterval)sec;
/// Gives a sprite each normal map in turn, each for the time per frame in seconds.
+ (SKAction *)animateWithNormalTextures:(NSArray<SKTexture*> *)textures timePerFrame:(NSTimeInterval)sec API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Like `animateWithTextures:timePerFrame:`; `resize` makes the sprite take each texture's size, and `restore` puts back the texture it had once the animation ends.
+ (SKAction *)animateWithTextures:(NSArray<SKTexture*> *)textures timePerFrame:(NSTimeInterval)sec resize:(BOOL)resize restore:(BOOL)restore;
/// Like `animateWithNormalTextures:timePerFrame:`, with the same `resize` and `restore` options.
+ (SKAction *)animateWithNormalTextures:(NSArray<SKTexture*> *)textures timePerFrame:(NSTimeInterval)sec resize:(BOOL)resize restore:(BOOL)restore API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Plays a sound file from the app's resources; with `wait` YES the action lasts until the sound ends. Not implemented yet: ours plays nothing and ends at once.
+ (SKAction *)playSoundFileNamed:(NSString*)soundFile waitForCompletion:(BOOL)wait;
/// Changes a sprite's color and color blend factor to the values over the duration.
+ (SKAction *)colorizeWithColor:(SKColor *)color colorBlendFactor:(CGFloat)colorBlendFactor duration:(NSTimeInterval)duration;
/// Changes a sprite's color blend factor to the value over the duration, leaving its color alone.
+ (SKAction *)colorizeWithColorBlendFactor:(CGFloat)colorBlendFactor duration:(NSTimeInterval)sec;
/// Changes a light node's falloff to the value over the duration.
+ (SKAction *)falloffTo:(float)falloff duration:(NSTimeInterval)duration API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Changes a light node's falloff by the amount over the duration.
+ (SKAction *)falloffBy:(float)falloff duration:(NSTimeInterval)duration API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Moves the node along the path over the duration, turning it to face along the path; the path's points are taken relative to where the node starts.
+ (SKAction *)followPath:(CGPathRef)path duration:(NSTimeInterval)duration;
/// Moves the node along the path over the duration. With `offset` YES the path's points are relative to where the node starts, otherwise they are positions in the parent; with `orient` YES the node turns to face along the path.
+ (SKAction *)followPath:(CGPathRef)path asOffset:(BOOL)offset orientToPath:(BOOL)orient duration:(NSTimeInterval)duration;
/// Moves the node along the path at the speed, in points per second, relative to where it starts and facing along the path.
+ (SKAction *)followPath:(CGPathRef)path speed:(CGFloat)speed;
/// Moves the node along the path at the speed, in points per second, with the same `offset` and `orient` options as the timed form.
+ (SKAction *)followPath:(CGPathRef)path asOffset:(BOOL)offset orientToPath:(BOOL)orient speed:(CGFloat)speed;
/// Changes the node's `speed` by the amount over the duration.
+ (SKAction *)speedBy:(CGFloat)speed duration:(NSTimeInterval)duration;
/// Changes the node's `speed` to the value over the duration.
+ (SKAction *)speedTo:(CGFloat)speed duration:(NSTimeInterval)duration;
/// Turns the nodes in the chain from the root down to the running node, within their reach constraints, so the running node's position gets as close as it can to a point in scene coordinates, over the duration.
+ (SKAction *)reachTo:(CGPoint)position rootNode:(SKNode *)root duration:(NSTimeInterval)duration API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Like `reachTo:rootNode:duration:`, moving the end of the chain at the velocity, in points per second.
+ (SKAction *)reachTo:(CGPoint)position rootNode:(SKNode *)root velocity:(CGFloat)velocity API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Like `reachTo:rootNode:duration:`, aiming for another node's position and following it as it moves.
+ (SKAction *)reachToNode:(SKNode *)node rootNode:(SKNode *)root duration:(NSTimeInterval)sec API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Like `reachToNode:rootNode:duration:`, moving the end of the chain at the velocity, in points per second.
+ (SKAction *)reachToNode:(SKNode *)node rootNode:(SKNode *)root velocity:(CGFloat)velocity API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Changes a field node's strength to the value over the duration.
+ (SKAction *)strengthTo:(float)strength duration:(NSTimeInterval)duration API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Changes a field node's strength by the amount over the duration.
+ (SKAction *)strengthBy:(float)strength duration:(NSTimeInterval)duration API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Does nothing for the duration; used to put a pause in a sequence.
+ (SKAction *)waitForDuration:(NSTimeInterval)duration;
/// Does nothing for a random time: the duration, give or take up to half the range.
+ (SKAction *)waitForDuration:(NSTimeInterval)duration withRange:(NSTimeInterval)durationRange;
/// Takes the node out of its parent at once.
+ (SKAction *)removeFromParent;
/// Sends the message to the target at once. The target is kept until the action is released.
+ (SKAction *)performSelector:(SEL)selector onTarget:(id)target;
/// Calls the block at once, on the thread that runs the scene.
+ (SKAction *)runBlock:(dispatch_block_t)block;
/// Schedules the block on the queue and ends at once, without waiting for the block.
+ (SKAction *)runBlock:(dispatch_block_t)block queue:(dispatch_queue_t)queue;
/// Starts the action on the running node's child with that name, and ends at once.
+ (SKAction *)runAction:(SKAction *)action onChildWithName:(NSString*)name;
/// Calls the block each frame for the duration, with the node and the seconds since the action started.
+ (SKAction *)customActionWithDuration:(NSTimeInterval)duration actionBlock:(void (^)(SKNode *node, CGFloat elapsedTime))block;
/// The action with this name from the app's action files. Not implemented yet: ours gives an action that does nothing and ends at once, never nil.
+ (nullable SKAction *)actionNamed:(NSString *)name API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// The named action from the app's action files, retimed to the duration. Not implemented yet: ours gives an empty action.
+ (nullable SKAction *)actionNamed:(NSString *)name duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// The named action from the action file at the URL. Not implemented yet: ours gives an empty action.
+ (nullable SKAction *)actionNamed:(NSString *)name fromURL:(NSURL *)url API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// The named action from the action file at the URL, retimed to the duration. Not implemented yet: ours gives an empty action.
+ (nullable SKAction *)actionNamed:(NSString *)name fromURL:(NSURL *)url duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
@end
/// Actions that change the physics body of the node that runs them. A node without a body is left alone.
@interface SKAction (NodeWithPhysicsBody)
/// Changes the body's charge to the value over the duration.
+ (SKAction *)changeChargeTo:(float)v duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Changes the body's charge by the amount over the duration.
+ (SKAction *)changeChargeBy:(float)v duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Changes the body's mass, in kilograms, to the value over the duration.
+ (SKAction *)changeMassTo:(float)v duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Changes the body's mass by the amount over the duration.
+ (SKAction *)changeMassBy:(float)v duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Pushes on the body's center of mass with the force, in newtons, every step for the duration.
+ (SKAction *)applyForce:(CGVector)force duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));;
/// Pushes on the body at a point in scene coordinates with the force every step for the duration.
+ (SKAction *)applyForce:(CGVector)force atPoint:(CGPoint)point duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Twists the body with the torque, in newton-meters, every step for the duration.
+ (SKAction *)applyTorque:(CGFloat)torque duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Gives the body the impulse, in newton-seconds, spread evenly over the duration.
+ (SKAction *)applyImpulse:(CGVector)impulse duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Gives the body the impulse at a point in scene coordinates, spread evenly over the duration.
+ (SKAction *)applyImpulse:(CGVector)impulse atPoint:(CGPoint)point duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Gives the body the angular impulse, spread evenly over the duration.
+ (SKAction *)applyAngularImpulse:(CGFloat)impulse duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));;
@end
/// Actions that start and stop the sound of the audio node that runs them.
@interface SKAction (PlaybackControl)
/// Starts or resumes the audio node's sound at once.
+ (SKAction *)play API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Pauses the audio node's sound at once, so `play` resumes where it stopped.
+ (SKAction *)pause API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Stops the audio node's sound at once; the next `play` starts from the beginning.
+ (SKAction *)stop API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Changes how fast the audio node plays to the rate over the duration; 1 is normal speed.
+ (SKAction *)changePlaybackRateTo:(float)v duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));;
/// Changes how fast the audio node plays by the amount over the duration.
+ (SKAction *)changePlaybackRateBy:(float)v duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));;
@end
/// Actions that change the loudness of the audio node that runs them.
@interface SKAction (MixerControl)
/// Changes the audio node's volume to the value, from 0 (silent) to 1, over the duration.
+ (SKAction *)changeVolumeTo:(float)v duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));;
/// Changes the audio node's volume by the amount over the duration.
+ (SKAction *)changeVolumeBy:(float)v duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));;
@end
NS_ASSUME_NONNULL_END
