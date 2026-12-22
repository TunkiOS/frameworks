#pragma once
#include <os/availability.h>
#import <SceneKit/SceneKitTypes.h>

@class SCNNode;
@class SCNAction;
@class SCNAudioSource;
/// Gives how far along an action is, from how much of its time is over; both from 0 to 1.
typedef float (^SCNActionTimingFunction)(float);

/// What runs actions.
@protocol SCNActionable <NSObject>
/// Runs an action.
- (void)runAction:(nonnull SCNAction *)action API_AVAILABLE(macos(10.10));
/// Runs an action, then a block.
- (void)runAction:(nonnull SCNAction *)action completionHandler:(nullable void (^)(void))block API_AVAILABLE(macos(10.10));
/// Runs an action under a key, in place of any that has it.
- (void)runAction:(nonnull SCNAction *)action forKey:(nullable NSString *)key API_AVAILABLE(macos(10.10));
/// Runs an action under a key, then a block.
- (void)runAction:(nonnull SCNAction *)action forKey:(nullable NSString *)key completionHandler:(nullable void (^)(void))block API_AVAILABLE(macos(10.10));
/// Whether any action is running.
@property (readonly, nonatomic) BOOL hasActions API_AVAILABLE(macos(10.10));
/// The action that runs under a key.
- (nullable SCNAction *)actionForKey:(nonnull NSString *)key API_AVAILABLE(macos(10.10));
/// Stops the action under a key where it is.
- (void)removeActionForKey:(nonnull NSString *)key API_AVAILABLE(macos(10.10));
/// Stops all actions where they are.
- (void)removeAllActions API_AVAILABLE(macos(10.10));
/// The keys of the actions that run.
@property (readonly, nonatomic) NSArray<NSString *> *actionKeys API_AVAILABLE(macos(10.10));
@end

#ifdef __cplusplus
extern "C" {
#endif

/// A change to a node over some time, which any number of nodes can run.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.10))
@interface SCNAction : NSObject <NSCopying, NSSecureCoding>
/// How long it takes, in seconds.
@property (nonatomic) NSTimeInterval duration;
/// Whether it starts and ends slowly.
@property (nonatomic) SCNActionTimingMode timingMode;
/// The program's own timing, in place of the mode.
@property (nonatomic, nullable) SCNActionTimingFunction timingFunction;
/// How fast it goes; 2 takes half the time.
@property (nonatomic) CGFloat speed;
/// The action that undoes this one; for those that can't be undone, one that does the same or nothing.
- (nonnull SCNAction *)reversedAction;
/// Moves the node by a distance along each axis.
+ (nonnull SCNAction *)moveByX:(CGFloat)deltaX y:(CGFloat)deltaY z:(CGFloat)deltaZ duration:(NSTimeInterval)duration;
/// Moves the node by a vector.
+ (nonnull SCNAction *)moveBy:(SCNVector3)delta duration:(NSTimeInterval)duration;
/// Moves the node to a place.
+ (nonnull SCNAction *)moveTo:(SCNVector3)location duration:(NSTimeInterval)duration;
/// Adds to the node's Euler angles, in radians.
+ (nonnull SCNAction *)rotateByX:(CGFloat)xAngle y:(CGFloat)yAngle z:(CGFloat)zAngle duration:(NSTimeInterval)duration;
/// Turns the node to some Euler angles.
+ (nonnull SCNAction *)rotateToX:(CGFloat)xAngle y:(CGFloat)yAngle z:(CGFloat)zAngle duration:(NSTimeInterval)duration;
/// Turns the node to some Euler angles, by the shortest way if wanted.
+ (nonnull SCNAction *)rotateToX:(CGFloat)xAngle y:(CGFloat)yAngle z:(CGFloat)zAngle duration:(NSTimeInterval)duration shortestUnitArc:(BOOL)shortestUnitArc;
/// Turns the node by an angle around an axis.
+ (nonnull SCNAction *)rotateByAngle:(CGFloat)angle aroundAxis:(SCNVector3)axis duration:(NSTimeInterval)duration;
/// Turns the node to an axis and an angle around it.
+ (nonnull SCNAction *)rotateToAxisAngle:(SCNVector4)axisAngle duration:(NSTimeInterval)duration;
/// Makes the node bigger by a factor.
+ (nonnull SCNAction *)scaleBy:(CGFloat)scale duration:(NSTimeInterval)sec;
/// Gives the node a scale.
+ (nonnull SCNAction *)scaleTo:(CGFloat)scale duration:(NSTimeInterval)sec;
/// Runs actions one after another.
+ (nonnull SCNAction *)sequence:(nonnull NSArray<SCNAction *> *)actions;
/// Runs actions at the same time.
+ (nonnull SCNAction *)group:(nonnull NSArray<SCNAction *> *)actions;
/// Runs an action a number of times.
+ (nonnull SCNAction *)repeatAction:(nonnull SCNAction *)action count:(NSUInteger)count;
/// Runs an action again and again.
+ (nonnull SCNAction *)repeatActionForever:(nonnull SCNAction *)action;
/// Brings the node's opacity to 1.
+ (nonnull SCNAction *)fadeInWithDuration:(NSTimeInterval)sec;
/// Brings the node's opacity to 0.
+ (nonnull SCNAction *)fadeOutWithDuration:(NSTimeInterval)sec;
/// Adds to the node's opacity.
+ (nonnull SCNAction *)fadeOpacityBy:(CGFloat)factor duration:(NSTimeInterval)sec;
/// Brings the node's opacity to a value.
+ (nonnull SCNAction *)fadeOpacityTo:(CGFloat)opacity duration:(NSTimeInterval)sec;
/// Hides the node.
+ (nonnull SCNAction *)hide API_AVAILABLE(macos(10.11), ios(9.0));
/// Shows the node.
+ (nonnull SCNAction *)unhide API_AVAILABLE(macos(10.11), ios(9.0));
/// Does nothing for some time.
+ (nonnull SCNAction *)waitForDuration:(NSTimeInterval)sec;
/// Does nothing for some time, at random up to half the range longer or shorter.
+ (nonnull SCNAction *)waitForDuration:(NSTimeInterval)sec withRange:(NSTimeInterval)durationRange;
/// Takes the node out of its parent.
+ (nonnull SCNAction *)removeFromParentNode;
/// Runs a block.
+ (nonnull SCNAction *)runBlock:(nonnull void (^)(SCNNode * _Nonnull))block;
/// Runs a block on a queue.
+ (nonnull SCNAction *)runBlock:(nonnull void (^)(SCNNode * _Nonnull))block queue:(nonnull dispatch_queue_t)queue;
/// Runs a script over some time, with the node and how far along it is.
+ (nonnull SCNAction *)javaScriptActionWithScript:(nonnull NSString *)script duration:(NSTimeInterval)seconds;
/// Runs a block at each frame for some time.
+ (nonnull SCNAction *)customActionWithDuration:(NSTimeInterval)seconds actionBlock:(nonnull void (^)(SCNNode * _Nonnull __strong, CGFloat))block;
/// Plays a sound from the node, and takes as long if wanted.
+ (nonnull SCNAction *)playAudioSource:(nonnull SCNAudioSource *)source waitForCompletion:(BOOL)wait API_AVAILABLE(macos(10.11), ios(9.0));
@end

#ifdef __cplusplus
}
#endif
