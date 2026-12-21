#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSImage;
@class NSSliderAccessoryBehavior;

NS_ASSUME_NONNULL_BEGIN

/// An image at one end of a slider that acts on the slider when pressed,
/// as its behavior says.
API_AVAILABLE(macos(10.12)) NS_SWIFT_UI_ACTOR
@interface NSSliderAccessory : NSObject <NSCoding>

/// An enabled accessory showing the image, with the automatic behavior.
+ (NSSliderAccessory *)accessoryWithImage:(NSImage *)image NS_SWIFT_NAME(accessory(image:));
/// What pressing the accessory does.
@property (copy) NSSliderAccessoryBehavior *behavior;
/// Whether the accessory can be pressed.
@property (getter=isEnabled) BOOL enabled;

@end

/// What a slider accessory does when pressed: one of the standard
/// behaviors, a message to a target, or a block.
API_AVAILABLE(macos(10.12)) NS_SWIFT_UI_ACTOR
@interface NSSliderAccessoryBehavior : NSObject <NSCoding, NSCopying>

/// Moves the slider to the accessory's end.
@property (class, readonly, copy) NSSliderAccessoryBehavior *automaticBehavior;
/// Steps the slider toward the accessory's end.
@property (class, readonly, copy) NSSliderAccessoryBehavior *valueStepBehavior;
/// Moves the slider to the accessory's end.
@property (class, readonly, copy) NSSliderAccessoryBehavior *valueResetBehavior;
/// Sends the action to the target, with the behavior as the sender.
+ (NSSliderAccessoryBehavior *)behaviorWithTarget:(nullable id)target action:(SEL)action NS_SWIFT_NAME(behavior(target:action:));
/// Calls the block with the accessory.
+ (NSSliderAccessoryBehavior *)behaviorWithHandler:(void(^)(NSSliderAccessory *))handler NS_SWIFT_NAME(behavior(handler:));
/// Does what the behavior says for the accessory.
- (void)handleAction:(NSSliderAccessory *)sender;

@end

NS_ASSUME_NONNULL_END
