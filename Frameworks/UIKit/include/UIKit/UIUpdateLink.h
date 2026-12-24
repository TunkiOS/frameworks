#import <Foundation/Foundation.h>
#import <QuartzCore/CABase.h>
#import <UIKit/UIUpdateActionPhase.h>
#import <UIKit/UIUpdateInfo.h>

NS_ASSUME_NONNULL_BEGIN

@class UIWindowScene, UIView;

/// Runs actions at chosen phases of each frame's update, for a window scene
/// or for a view while it is in a window.
API_AVAILABLE(ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIUpdateLink : NSObject
+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;
/// Adds a block run at a phase of each update.
- (void)addActionToPhase:(UIUpdateActionPhase *)phase handler:(void (^)(UIUpdateLink *updateLink, UIUpdateInfo *updateInfo))handler NS_SWIFT_NAME(addAction(to:handler:));
/// Adds a message sent at a phase of each update, with the link and the
/// update's information as its arguments.
- (void)addActionToPhase:(UIUpdateActionPhase *)phase target:(id)target selector:(SEL)selector NS_SWIFT_NAME(addAction(to:target:selector:));
/// Whether the link runs its actions; off when made.
@property (nonatomic, getter=isEnabled) BOOL enabled;
/// Whether the link asks for a frame every time, not only when something
/// else changes.
@property (nonatomic) BOOL requiresContinuousUpdates;
/// Whether the link asks for late events to be handled.
@property (nonatomic) BOOL wantsLowLatencyEventDispatch;
/// Whether the link asks for frames to go to the screen as soon as they are
/// committed.
@property (nonatomic) BOOL wantsImmediatePresentation;
/// The frame rates the link asks for.
@property (nonatomic) CAFrameRateRange preferredFrameRateRange;
/// The update in progress, while the link's actions run; nil otherwise.
- (nullable UIUpdateInfo *)currentUpdateInfo;
@end

/// Making links.
@interface UIUpdateLink (UIUpdateLinkFactories)
/// Makes a disabled link for a window scene.
+ (UIUpdateLink *)updateLinkForWindowScene:(UIWindowScene *)windowScene NS_SWIFT_NAME(init(windowScene:)) API_AVAILABLE(ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
/// Makes a disabled link for a view.
+ (UIUpdateLink *)updateLinkForView:(UIView *)view NS_SWIFT_NAME(init(view:)) API_AVAILABLE(ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
@end

/// Shorter ways to make a link and add actions, at the phase before the
/// frame's changes are committed.
@interface UIUpdateLink (Convenience)
/// Adds a block run before each commit.
- (void)addActionWithHandler:(void (^)(UIUpdateLink *updateLink, UIUpdateInfo *updateInfo))handler NS_SWIFT_NAME(addAction(handler:));
/// Adds a message sent before each commit.
- (void)addActionWithTarget:(id)target selector:(SEL)selector NS_SWIFT_NAME(addAction(target:selector:));
/// Makes a link for a window scene with a block.
+ (UIUpdateLink *)updateLinkForWindowScene:(UIWindowScene *)windowScene actionHandler:(void (^)(UIUpdateLink *updateLink, UIUpdateInfo *updateInfo))handler NS_SWIFT_NAME(init(windowScene:actionHandler:));
/// Makes a link for a window scene with a message.
+ (UIUpdateLink *)updateLinkForWindowScene:(UIWindowScene *)windowScene actionTarget:(id)target selector:(SEL)selector NS_SWIFT_NAME(init(windowScene:actionTarget:selector:));
/// Makes a link for a view with a block.
+ (UIUpdateLink *)updateLinkForView:(UIView *)view actionHandler:(void (^)(UIUpdateLink *updateLink, UIUpdateInfo *updateInfo))handler NS_SWIFT_NAME(init(view:actionHandler:));
/// Makes a link for a view with a message.
+ (UIUpdateLink *)updateLinkForView:(UIView *)view actionTarget:(id)target selector:(SEL)selector NS_SWIFT_NAME(init(view:actionTarget:selector:));
@end

NS_ASSUME_NONNULL_END
