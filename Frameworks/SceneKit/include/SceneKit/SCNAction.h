#pragma once
#include <os/availability.h>
#import <SceneKit/SceneKitTypes.h>

@class SCNNode;
@class SCNAction;
@class SCNAudioSource;
typedef float (^SCNActionTimingFunction)(float);

@protocol SCNActionable <NSObject>
- (void)runAction:(nonnull SCNAction *)action API_AVAILABLE(macos(10.10));
- (void)runAction:(nonnull SCNAction *)action completionHandler:(nullable void (^)(void))block API_AVAILABLE(macos(10.10));
- (void)runAction:(nonnull SCNAction *)action forKey:(nullable NSString *)key API_AVAILABLE(macos(10.10));
- (void)runAction:(nonnull SCNAction *)action forKey:(nullable NSString *)key completionHandler:(nullable void (^)(void))block API_AVAILABLE(macos(10.10));
@property (readonly, nonatomic) BOOL hasActions API_AVAILABLE(macos(10.10));
- (nullable SCNAction *)actionForKey:(nonnull NSString *)key API_AVAILABLE(macos(10.10));
- (void)removeActionForKey:(nonnull NSString *)key API_AVAILABLE(macos(10.10));
- (void)removeAllActions API_AVAILABLE(macos(10.10));
@property (readonly, nonatomic) NSArray<NSString *> *actionKeys API_AVAILABLE(macos(10.10));
@end

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.10))
@interface SCNAction : NSObject <NSCopying, NSSecureCoding>
@property (nonatomic) NSTimeInterval duration;
@property (nonatomic) SCNActionTimingMode timingMode;
@property (nonatomic, nullable) SCNActionTimingFunction timingFunction;
@property (nonatomic) CGFloat speed;
- (nonnull SCNAction *)reversedAction;
+ (nonnull SCNAction *)moveByX:(CGFloat)deltaX y:(CGFloat)deltaY z:(CGFloat)deltaZ duration:(NSTimeInterval)duration;
+ (nonnull SCNAction *)moveBy:(SCNVector3)delta duration:(NSTimeInterval)duration;
+ (nonnull SCNAction *)moveTo:(SCNVector3)location duration:(NSTimeInterval)duration;
+ (nonnull SCNAction *)rotateByX:(CGFloat)xAngle y:(CGFloat)yAngle z:(CGFloat)zAngle duration:(NSTimeInterval)duration;
+ (nonnull SCNAction *)rotateToX:(CGFloat)xAngle y:(CGFloat)yAngle z:(CGFloat)zAngle duration:(NSTimeInterval)duration;
+ (nonnull SCNAction *)rotateToX:(CGFloat)xAngle y:(CGFloat)yAngle z:(CGFloat)zAngle duration:(NSTimeInterval)duration shortestUnitArc:(BOOL)shortestUnitArc;
+ (nonnull SCNAction *)rotateByAngle:(CGFloat)angle aroundAxis:(SCNVector3)axis duration:(NSTimeInterval)duration;
+ (nonnull SCNAction *)rotateToAxisAngle:(SCNVector4)axisAngle duration:(NSTimeInterval)duration;
+ (nonnull SCNAction *)scaleBy:(CGFloat)scale duration:(NSTimeInterval)sec;
+ (nonnull SCNAction *)scaleTo:(CGFloat)scale duration:(NSTimeInterval)sec;
+ (nonnull SCNAction *)sequence:(nonnull NSArray<SCNAction *> *)actions;
+ (nonnull SCNAction *)group:(nonnull NSArray<SCNAction *> *)actions;
+ (nonnull SCNAction *)repeatAction:(nonnull SCNAction *)action count:(NSUInteger)count;
+ (nonnull SCNAction *)repeatActionForever:(nonnull SCNAction *)action;
+ (nonnull SCNAction *)fadeInWithDuration:(NSTimeInterval)sec;
+ (nonnull SCNAction *)fadeOutWithDuration:(NSTimeInterval)sec;
+ (nonnull SCNAction *)fadeOpacityBy:(CGFloat)factor duration:(NSTimeInterval)sec;
+ (nonnull SCNAction *)fadeOpacityTo:(CGFloat)opacity duration:(NSTimeInterval)sec;
+ (nonnull SCNAction *)hide API_AVAILABLE(macos(10.11), ios(9.0));
+ (nonnull SCNAction *)unhide API_AVAILABLE(macos(10.11), ios(9.0));
+ (nonnull SCNAction *)waitForDuration:(NSTimeInterval)sec;
+ (nonnull SCNAction *)waitForDuration:(NSTimeInterval)sec withRange:(NSTimeInterval)durationRange;
+ (nonnull SCNAction *)removeFromParentNode;
+ (nonnull SCNAction *)runBlock:(nonnull void (^)(SCNNode * _Nonnull))block;
+ (nonnull SCNAction *)runBlock:(nonnull void (^)(SCNNode * _Nonnull))block queue:(nonnull dispatch_queue_t)queue;
+ (nonnull SCNAction *)javaScriptActionWithScript:(nonnull NSString *)script duration:(NSTimeInterval)seconds;
+ (nonnull SCNAction *)customActionWithDuration:(NSTimeInterval)seconds actionBlock:(nonnull void (^)(SCNNode * _Nonnull __strong, CGFloat))block;
+ (nonnull SCNAction *)playAudioSource:(nonnull SCNAudioSource *)source waitForCompletion:(BOOL)wait API_AVAILABLE(macos(10.11), ios(9.0));
@end

#ifdef __cplusplus
}
#endif
