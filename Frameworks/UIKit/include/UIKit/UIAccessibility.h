#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIAccessibilityConstants.h>

NS_ASSUME_NONNULL_BEGIN

@class UIView, UIBezierPath, UIEvent;

/// The ears a hearing device is paired with.
typedef NS_OPTIONS(NSUInteger, UIAccessibilityHearingDeviceEar) {
    /// No paired device.
    UIAccessibilityHearingDeviceEarNone = 0,
    /// The left ear.
    UIAccessibilityHearingDeviceEarLeft = 1 << 1,
    /// The right ear.
    UIAccessibilityHearingDeviceEarRight = 1 << 2,
    /// Both ears.
    UIAccessibilityHearingDeviceEarBoth = UIAccessibilityHearingDeviceEarLeft | UIAccessibilityHearingDeviceEarRight,
} API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_NAME(UIAccessibility.HearingDeviceEar);

/// The direction an assistive technology asks content to scroll.
typedef NS_ENUM(NSInteger, UIAccessibilityScrollDirection) {
    /// Toward the right.
    UIAccessibilityScrollDirectionRight = 1,
    /// Toward the left.
    UIAccessibilityScrollDirectionLeft,
    /// Upward.
    UIAccessibilityScrollDirectionUp,
    /// Downward.
    UIAccessibilityScrollDirectionDown,
    /// To the next page.
    UIAccessibilityScrollDirectionNext API_AVAILABLE(ios(5.0)),
    /// To the previous page.
    UIAccessibilityScrollDirectionPrevious API_AVAILABLE(ios(5.0)),
} API_UNAVAILABLE(watchos);

/// The basic description an assistive technology reads from any object. Each
/// is kept as set; an object that sets none is not an accessibility element.
@interface NSObject (UIAccessibility)
/// Whether assistive technologies see the object as an element: NO at first.
@property (nonatomic) BOOL isAccessibilityElement API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR;
/// A short name for the element.
@property (nullable, nonatomic, copy) NSString *accessibilityLabel API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR;
/// What happens when the element is used.
@property (nullable, nonatomic, copy) NSString *accessibilityHint API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR;
/// The element's current value.
@property (nullable, nonatomic, copy) NSString *accessibilityValue API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR;
/// What the element is and how it behaves: none at first.
@property (nonatomic) UIAccessibilityTraits accessibilityTraits API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR;
/// The element's frame in screen coordinates: zero at first.
@property (nonatomic) CGRect accessibilityFrame API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR;
/// The names a person may say or type to use the element, the likeliest first: none at first, and again when set to nil.
@property (null_resettable, nonatomic, strong) NSArray<NSString *> *accessibilityUserInputLabels API_AVAILABLE(ios(13.0), macCatalyst(13.1)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR;
@end

/// What an element hears as an assistive technology's focus reaches or
/// leaves it. With no assistive technology running, nothing is ever focused.
@interface NSObject (UIAccessibilityFocus)
/// Called when an assistive technology focuses the element; does nothing.
- (void)accessibilityElementDidBecomeFocused API_AVAILABLE(ios(4.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR;
/// Called when the focus leaves the element; does nothing.
- (void)accessibilityElementDidLoseFocus API_AVAILABLE(ios(4.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR;
/// Whether an assistive technology has the element in focus: never here.
- (BOOL)accessibilityElementIsFocused API_AVAILABLE(ios(4.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR;
/// The assistive technologies focused on the element: none, so nil.
- (nullable NSSet<UIAccessibilityAssistiveTechnologyIdentifier> *)accessibilityAssistiveTechnologyFocusedIdentifiers API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR;
@end

/// Actions an assistive technology asks an element to perform. Each default
/// declines; an element overrides the ones it supports.
@interface NSObject (UIAccessibilityAction)
/// Activates the element in its own way; the default declines with NO.
- (BOOL)accessibilityActivate API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR;
/// Raises an adjustable element's value; the default does nothing.
- (void)accessibilityIncrement API_AVAILABLE(ios(4.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR;
/// Lowers an adjustable element's value; the default does nothing.
- (void)accessibilityDecrement API_AVAILABLE(ios(4.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR;
/// Zooms in on a point; the default declines with NO.
- (BOOL)accessibilityZoomInAtPoint:(CGPoint)point API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR;
/// Zooms out at a point; the default declines with NO.
- (BOOL)accessibilityZoomOutAtPoint:(CGPoint)point API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR;
/// Scrolls the content by a page in a direction; the default declines with NO.
- (BOOL)accessibilityScroll:(UIAccessibilityScrollDirection)direction API_AVAILABLE(ios(4.2)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR;
/// Leaves a modal or nested interface; the default declines with NO.
- (BOOL)accessibilityPerformEscape API_AVAILABLE(ios(5.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR;
/// Performs the screen's most important action; the default declines with NO.
- (BOOL)accessibilityPerformMagicTap API_AVAILABLE(ios(6.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR;
@end

/// Finding the accessibility element at a point.
@interface NSObject (UIAccessibilityHitTest)
/// The element at a point in the receiver's coordinates; the default finds
/// none.
- (nullable id)accessibilityHitTest:(CGPoint)point withEvent:(nullable UIEvent *)event NS_SWIFT_NAME(accessibilityHitTest(_:event:)) API_AVAILABLE(ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR;
@end

/// Converts a rectangle in a view's coordinates to the screen's.
extern CGRect UIAccessibilityConvertFrameToScreenCoordinates(CGRect rect, UIView *view) API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_SWIFT_NAME(UIAccessibility.convertToScreenCoordinates(_:in:));
/// Returns a copy of a path in a view's coordinates, converted to the
/// screen's; for a view in no window, the path itself.
extern UIBezierPath *UIAccessibilityConvertPathToScreenCoordinates(UIBezierPath *path, UIView *view) API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_SWIFT_NAME(UIAccessibility.convertToScreenCoordinates(_:in:));
/// The element an assistive technology has in focus: none here, so nil.
extern _Nullable id UIAccessibilityFocusedElement(UIAccessibilityAssistiveTechnologyIdentifier _Nullable assistiveTechnologyIdentifier) API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_SWIFT_NAME(UIAccessibility.focusedElement(using:));
/// Tells assistive technologies of a change; with none running, it goes
/// nowhere.
extern void UIAccessibilityPostNotification(UIAccessibilityNotifications notification, _Nullable id argument) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_SWIFT_NAME(UIAccessibility.post(notification:argument:));

// The settings and assistive technologies a program can ask about. None of
// them is on or running here: each answers NO, but for the two settings
// that are on by default.

/// Whether VoiceOver is running.
extern BOOL UIAccessibilityIsVoiceOverRunning(void) API_AVAILABLE(ios(4.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_SWIFT_NAME(getter:UIAccessibility.isVoiceOverRunning());
/// Whether audio is mixed to mono.
extern BOOL UIAccessibilityIsMonoAudioEnabled(void) API_AVAILABLE(ios(5.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_SWIFT_NAME(getter:UIAccessibility.isMonoAudioEnabled());
/// Whether closed captions are wanted.
extern BOOL UIAccessibilityIsClosedCaptioningEnabled(void) API_AVAILABLE(ios(5.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_SWIFT_NAME(getter:UIAccessibility.isClosedCaptioningEnabled());
/// Whether colors are inverted.
extern BOOL UIAccessibilityIsInvertColorsEnabled(void) API_AVAILABLE(ios(6.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_SWIFT_NAME(getter:UIAccessibility.isInvertColorsEnabled());
/// Whether a Guided Access session is running.
extern BOOL UIAccessibilityIsGuidedAccessEnabled(void) API_AVAILABLE(ios(6.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_SWIFT_NAME(getter:UIAccessibility.isGuidedAccessEnabled());
/// Whether bold text is wanted.
extern BOOL UIAccessibilityIsBoldTextEnabled(void) API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_SWIFT_NAME(getter:UIAccessibility.isBoldTextEnabled());
/// Whether buttons are drawn with shapes.
extern BOOL UIAccessibilityButtonShapesEnabled(void) API_DEPRECATED_WITH_REPLACEMENT("AXShowBordersEnabled", ios(14.0, 26.1), tvos(14.0, 26.1)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_SWIFT_NAME(getter:UIAccessibility.buttonShapesEnabled());
/// Whether the screen is shown in grays.
extern BOOL UIAccessibilityIsGrayscaleEnabled(void) API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_SWIFT_NAME(getter:UIAccessibility.isGrayscaleEnabled());
/// Whether transparency is reduced.
extern BOOL UIAccessibilityIsReduceTransparencyEnabled(void) API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_SWIFT_NAME(getter:UIAccessibility.isReduceTransparencyEnabled());
/// Whether motion is reduced.
extern BOOL UIAccessibilityIsReduceMotionEnabled(void) API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_SWIFT_NAME(getter:UIAccessibility.isReduceMotionEnabled());
/// Whether cross-fades are wanted in place of sliding transitions.
extern BOOL UIAccessibilityPrefersCrossFadeTransitions(void) API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_SWIFT_NAME(getter:UIAccessibility.prefersCrossFadeTransitions());
/// Whether videos may play by themselves: YES, the default setting.
extern BOOL UIAccessibilityIsVideoAutoplayEnabled(void) API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_SWIFT_NAME(getter:UIAccessibility.isVideoAutoplayEnabled());
/// Whether darker system colors are wanted.
extern BOOL UIAccessibilityDarkerSystemColorsEnabled(void) API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_SWIFT_NAME(getter:UIAccessibility.isDarkerSystemColorsEnabled());
/// Whether Switch Control is running.
extern BOOL UIAccessibilityIsSwitchControlRunning(void) API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_SWIFT_NAME(getter:UIAccessibility.isSwitchControlRunning());
/// Whether selected text can be spoken.
extern BOOL UIAccessibilityIsSpeakSelectionEnabled(void) API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_SWIFT_NAME(getter:UIAccessibility.isSpeakSelectionEnabled());
/// Whether the whole screen can be spoken.
extern BOOL UIAccessibilityIsSpeakScreenEnabled(void) API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_SWIFT_NAME(getter:UIAccessibility.isSpeakScreenEnabled());
/// Whether shaking the device undoes: YES, the default setting.
extern BOOL UIAccessibilityIsShakeToUndoEnabled(void) API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_SWIFT_NAME(getter:UIAccessibility.isShakeToUndoEnabled());
/// Whether AssistiveTouch is running.
extern BOOL UIAccessibilityIsAssistiveTouchRunning(void) API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_SWIFT_NAME(getter:UIAccessibility.isAssistiveTouchRunning());
/// Whether meaning should be shown by more than color.
extern BOOL UIAccessibilityShouldDifferentiateWithoutColor(void) API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_SWIFT_NAME(getter:UIAccessibility.shouldDifferentiateWithoutColor());
/// Whether switches show on and off labels.
extern BOOL UIAccessibilityIsOnOffSwitchLabelsEnabled(void) API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_SWIFT_NAME(getter:UIAccessibility.isOnOffSwitchLabelsEnabled());

/// Asks to start or end a single-app Guided Access session. The program is
/// not managed into Single App Mode here, so the handler hears NO, later on
/// the main queue.
extern void UIAccessibilityRequestGuidedAccessSession(BOOL enable, void (^NS_SWIFT_UI_ACTOR completionHandler)(BOOL didSucceed)) API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_SWIFT_NAME(UIAccessibility.requestGuidedAccessSession(enabled:completionHandler:));
/// The ears a hearing device is paired with: none here.
extern UIAccessibilityHearingDeviceEar UIAccessibilityHearingDevicePairedEar(void) API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_UI_ACTOR NS_SWIFT_NAME(getter:UIAccessibility.hearingDevicePairedEar());

@class UIAccessibilityCustomAction;
@protocol UITextInput;

/// A block that gives a Boolean when an accessibility value is asked for.
typedef BOOL (^AXBoolReturnBlock)(void);
/// A block that gives a string when an accessibility value is asked for.
typedef NSString * _Nullable (^AXStringReturnBlock)(void);
/// A block that gives strings when an accessibility value is asked for.
typedef NSArray<NSString *> * _Nullable (^AXStringArrayReturnBlock)(void);
/// A block that gives an attributed string when an accessibility value is asked for.
typedef NSAttributedString * _Nullable (^AXAttributedStringReturnBlock)(void);
/// A block that gives attributed strings when an accessibility value is asked for.
typedef NSArray<NSAttributedString *> * _Nullable (^AXAttributedStringArrayReturnBlock)(void);
/// A block that gives a rectangle when an accessibility value is asked for.
typedef CGRect (^AXRectReturnBlock)(void);
/// A block that gives a path when an accessibility value is asked for.
typedef UIBezierPath * _Nullable (^AXPathReturnBlock)(void);
/// A block that gives a point when an accessibility value is asked for.
typedef CGPoint (^AXPointReturnBlock)(void);
/// A block that gives an object when an accessibility value is asked for.
typedef id _Nullable (^AXObjectReturnBlock)(void);
/// A block that gives an array when an accessibility value is asked for.
typedef NSArray * _Nullable (^AXArrayReturnBlock)(void);
/// A block that performs an accessibility action, such as activating an element.
typedef void (^AXVoidReturnBlock)(void);
/// A block that gives traits when an accessibility value is asked for.
typedef UIAccessibilityTraits (^AXTraitsReturnBlock)(void);
/// A block that gives a navigation style when an accessibility value is asked for.
typedef UIAccessibilityNavigationStyle (^AXNavigationStyleReturnBlock)(void);
/// A block that gives a container type when an accessibility value is asked for.
typedef UIAccessibilityContainerType (^AXContainerTypeReturnBlock)(void);
/// A block that gives a textual context when an accessibility value is asked for.
typedef UIAccessibilityTextualContext _Nullable (^AXTextualContextReturnBlock)(void);
/// A block that gives custom actions when an accessibility value is asked for.
typedef NSArray<UIAccessibilityCustomAction *> * _Nullable (^AXCustomActionsReturnBlock)(void);
/// A block that gives a text input when an accessibility value is asked for.
typedef id<UITextInput> _Nullable (^AXUITextInputReturnBlock)(void) API_AVAILABLE(ios(18.1));

NS_ASSUME_NONNULL_END
