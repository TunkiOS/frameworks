#import <UIKit/UIView.h>
#import <UIKit/UIAction.h>

NS_ASSUME_NONNULL_BEGIN

@class UITouch, UIEvent, UIToolTipInteraction;

/// The events a control sends actions for.
typedef NS_OPTIONS(NSUInteger, UIControlEvents) {
    /// A finger landed on the control.
    UIControlEventTouchDown = 1 << 0,
    /// A finger landed again, as a later tap of a series.
    UIControlEventTouchDownRepeat = 1 << 1,
    /// A finger moved inside the control.
    UIControlEventTouchDragInside = 1 << 2,
    /// A finger moved outside the control.
    UIControlEventTouchDragOutside = 1 << 3,
    /// A finger moved into the control.
    UIControlEventTouchDragEnter = 1 << 4,
    /// A finger moved out of the control.
    UIControlEventTouchDragExit = 1 << 5,
    /// A finger lifted inside the control.
    UIControlEventTouchUpInside = 1 << 6,
    /// A finger lifted outside the control.
    UIControlEventTouchUpOutside = 1 << 7,
    /// The touch was taken away from the control.
    UIControlEventTouchCancel = 1 << 8,
    /// The control's value changed.
    UIControlEventValueChanged = 1 << 12,
    /// The control's main action happened, such as a tap of a button.
    UIControlEventPrimaryActionTriggered API_AVAILABLE(ios(9.0)) = 1 << 13,
    /// The control's menu is about to be shown.
    UIControlEventMenuActionTriggered API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos) = 1 << 14,
    /// Editing of a text field began.
    UIControlEventEditingDidBegin = 1 << 16,
    /// The text of a text field changed.
    UIControlEventEditingChanged = 1 << 17,
    /// Editing of a text field ended.
    UIControlEventEditingDidEnd = 1 << 18,
    /// Editing of a text field ended with the return key.
    UIControlEventEditingDidEndOnExit = 1 << 19,
    /// Every touch event.
    UIControlEventAllTouchEvents = 0x00000FFF,
    /// Every editing event.
    UIControlEventAllEditingEvents = 0x000F0000,
    /// Events left for the program's own use.
    UIControlEventApplicationReserved = 0x0F000000,
    /// Events kept for the system.
    UIControlEventSystemReserved = 0xF0000000,
    /// Every event.
    UIControlEventAllEvents = 0xFFFFFFFF
} API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UIControl.Event);

/// Where a control puts its content up and down.
typedef NS_ENUM(NSInteger, UIControlContentVerticalAlignment) {
    UIControlContentVerticalAlignmentCenter = 0,
    UIControlContentVerticalAlignmentTop = 1,
    UIControlContentVerticalAlignmentBottom = 2,
    /// The content fills the height.
    UIControlContentVerticalAlignmentFill = 3,
} API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UIControl.ContentVerticalAlignment);

/// Where a control puts its content across.
typedef NS_ENUM(NSInteger, UIControlContentHorizontalAlignment) {
    UIControlContentHorizontalAlignmentCenter = 0,
    UIControlContentHorizontalAlignmentLeft = 1,
    UIControlContentHorizontalAlignmentRight = 2,
    /// The content fills the width.
    UIControlContentHorizontalAlignmentFill = 3,
    /// At the start of a line in the writing direction.
    UIControlContentHorizontalAlignmentLeading API_AVAILABLE(ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos) = 4,
    /// At the end of a line in the writing direction.
    UIControlContentHorizontalAlignmentTrailing API_AVAILABLE(ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos) = 5,
} API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UIControl.ContentHorizontalAlignment);

/// The state of a control, as flags.
typedef NS_OPTIONS(NSUInteger, UIControlState) {
    /// Enabled, and neither highlighted nor selected.
    UIControlStateNormal NS_SWIFT_NAME(normal) = 0,
    /// Being pressed.
    UIControlStateHighlighted = 1 << 0,
    /// Not taking touches.
    UIControlStateDisabled = 1 << 1,
    /// Selected.
    UIControlStateSelected = 1 << 2,
    /// Holding the focus.
    UIControlStateFocused API_AVAILABLE(ios(9.0)) = 1 << 3,
    /// Flags left for the program's own use.
    UIControlStateApplication = 0x00FF0000,
    /// Flags kept for the system.
    UIControlStateReserved = 0xFF000000
} API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UIControl.State);

/// A view that turns touches into actions: it follows a touch, keeps an
/// enabled, selected and highlighted state, and sends actions to targets,
/// or runs action objects, for its events.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(2.0)) API_UNAVAILABLE(watchos)
@interface UIControl : UIView

- (instancetype)init NS_DESIGNATED_INITIALIZER;
- (instancetype)initWithFrame:(CGRect)frame NS_DESIGNATED_INITIALIZER;
/// Reads a control from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// Makes a control that runs an action for its primary action event.
- (instancetype)initWithFrame:(CGRect)frame primaryAction:(nullable UIAction *)primaryAction API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos);

/// Whether the control takes touches; a disabled control is left out of hit testing.
@property (nonatomic, getter=isEnabled) BOOL enabled;
/// Whether the control is selected.
@property (nonatomic, getter=isSelected) BOOL selected;
/// Whether the control is drawn as pressed; set while a touch is down inside it.
@property (nonatomic, getter=isHighlighted) BOOL highlighted;
/// Where the content goes up and down; centered by default.
@property (nonatomic) UIControlContentVerticalAlignment contentVerticalAlignment;
/// Where the content goes across; centered by default.
@property (nonatomic) UIControlContentHorizontalAlignment contentHorizontalAlignment;
/// The horizontal alignment with leading and trailing made left or right.
@property (nonatomic, readonly) UIControlContentHorizontalAlignment effectiveContentHorizontalAlignment;
/// The enabled, selected and highlighted flags as one mask.
@property (nonatomic, readonly) UIControlState state;
/// Whether a touch is being followed.
@property (nonatomic, readonly, getter=isTracking) BOOL tracking;
/// Whether the followed touch is inside the control.
@property (nonatomic, readonly, getter=isTouchInside) BOOL touchInside;

/// Called when a touch lands; answering NO stops following it. Answers YES.
- (BOOL)beginTrackingWithTouch:(UITouch *)touch withEvent:(nullable UIEvent *)event NS_SWIFT_NAME(beginTracking(_:with:));
/// Called when the touch moves; answering NO stops following it. Answers YES.
- (BOOL)continueTrackingWithTouch:(UITouch *)touch withEvent:(nullable UIEvent *)event NS_SWIFT_NAME(continueTracking(_:with:));
/// Called when the touch lifts. Does nothing.
- (void)endTrackingWithTouch:(nullable UITouch *)touch withEvent:(nullable UIEvent *)event NS_SWIFT_NAME(endTracking(_:with:));
/// Called when the touch is taken away. Does nothing.
- (void)cancelTrackingWithEvent:(nullable UIEvent *)event NS_SWIFT_NAME(cancelTracking(with:));

/// Sends an action to a target, or up the responder chain when the target
/// is nil, for events. The target is not retained; adding the same pair
/// again adds the events to it.
- (void)addTarget:(nullable id)target action:(SEL)action forControlEvents:(UIControlEvents)controlEvents NS_SWIFT_NAME(addTarget(_:action:for:));
/// Takes events away from pairs; a nil target or action matches any.
- (void)removeTarget:(nullable id)target action:(nullable SEL)action forControlEvents:(UIControlEvents)controlEvents NS_SWIFT_NAME(removeTarget(_:action:for:));
/// Runs an action object for events; one with the same identifier is replaced.
- (void)addAction:(UIAction *)action forControlEvents:(UIControlEvents)controlEvents NS_SWIFT_NAME(addAction(_:for:)) API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos);
/// Stops running an action object, or the one with its identifier, for events.
- (void)removeAction:(UIAction *)action forControlEvents:(UIControlEvents)controlEvents NS_SWIFT_NAME(removeAction(_:for:)) API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos);
/// Stops running the action object with an identifier for events.
- (void)removeActionForIdentifier:(UIActionIdentifier)actionIdentifier forControlEvents:(UIControlEvents)controlEvents NS_SWIFT_NAME(removeAction(identifiedBy:for:)) API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos);
/// Sends the primary action event's actions, as if the control were used.
- (void)performPrimaryAction API_AVAILABLE(ios(17.4)) API_UNAVAILABLE(watchos);

/// Every target; NSNull stands for pairs with no target.
@property (nonatomic, readonly) NSSet *allTargets;
/// Every event that has a target and action or an action object.
@property (nonatomic, readonly) UIControlEvents allControlEvents;
/// The names of the actions sent to a target for events; nil if none.
- (nullable NSArray<NSString *> *)actionsForTarget:(nullable id)target forControlEvent:(UIControlEvents)controlEvent NS_SWIFT_NAME(actions(forTarget:forControlEvent:));
/// Calls a block for each handler: the target and action pairs first, then the action objects.
- (void)enumerateEventHandlers:(void (NS_NOESCAPE ^)(UIAction * _Nullable actionHandler, id _Nullable target, SEL _Nullable action, UIControlEvents controlEvents, BOOL *stop))iterator NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos);

/// Sends one action through the application, which delivers it.
- (void)sendAction:(SEL)action to:(nullable id)target forEvent:(nullable UIEvent *)event NS_SWIFT_NAME(sendAction(_:to:for:));
/// Runs an action object with the control as its sender.
- (void)sendAction:(UIAction *)action NS_SWIFT_NAME(sendAction(_:)) API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos);
/// Sends the actions of the events, targets first, then action objects.
- (void)sendActionsForControlEvents:(UIControlEvents)controlEvents NS_SWIFT_NAME(sendActions(for:));

/// Whether a long press shows the control's menu.
@property (nonatomic, readwrite, assign, getter=isContextMenuInteractionEnabled) BOOL contextMenuInteractionEnabled API_AVAILABLE(ios(14.0), tvos(17.0)) API_UNAVAILABLE(watchos);
/// Whether a tap shows the control's menu in place of its primary action.
@property (nonatomic, readwrite, assign) BOOL showsMenuAsPrimaryAction API_AVAILABLE(ios(14.0), tvos(17.0)) API_UNAVAILABLE(watchos);
/// Text shown when the pointer rests on the control.
@property (nonatomic, copy, nullable) NSString *toolTip API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos, tvos);
/// The tool tip interaction the control made for its tool tip; nil while it has none.
@property (nonatomic, readonly, strong, nullable) UIToolTipInteraction *toolTipInteraction API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos, tvos);
/// Whether symbol images in the control animate.
@property (nonatomic, getter=isSymbolAnimationEnabled) BOOL symbolAnimationEnabled API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);

@end

NS_ASSUME_NONNULL_END
