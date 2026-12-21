#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSEvent.h>

NS_ASSUME_NONNULL_BEGIN

@class NSView;

/// Turns the mouse events of a view into a gesture. A window offers the mouse events aimed at a
/// view to the recognizers of that view and its superviews before the view gets them; a recognizer
/// that sees its gesture sends its action to its target as its state changes.
API_AVAILABLE(macos(10.10)) NS_SWIFT_UI_ACTOR
@interface NSGestureRecognizer : NSObject <NSCoding>

/// Makes a recognizer that sends the action to the target.
- (instancetype)initWithTarget:(nullable id)target action:(nullable SEL)action NS_DESIGNATED_INITIALIZER;
/// Reads a recognizer from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

/// The object the action goes to; not retained.
@property (nullable, weak) id target;
/// The message sent when the gesture begins, changes, ends or is cancelled, or is recognized.
@property (nullable) SEL action;
/// Where the gesture is: possible until it is seen, then began and changed, or recognized, or failed.
@property (readonly) NSGestureRecognizerState state;
/// The object that may hold the gesture back; not retained.
@property (nullable, weak) id <NSGestureRecognizerDelegate> delegate;
/// Whether the recognizer looks at events. Turning it off ends a gesture in progress.
@property (getter=isEnabled) BOOL enabled;
/// The view the recognizer belongs to.
@property (nullable, readonly) NSView *view;
/// Whether the view's primary button events wait until the gesture fails.
@property BOOL delaysPrimaryMouseButtonEvents;
/// Whether the view's secondary button events wait until the gesture fails.
@property BOOL delaysSecondaryMouseButtonEvents;
/// Whether the view's other button events wait until the gesture fails.
@property BOOL delaysOtherMouseButtonEvents;
/// Whether the view's key events wait until the gesture fails.
@property BOOL delaysKeyEvents;
/// Whether the view's magnify events wait until the gesture fails.
@property BOOL delaysMagnificationEvents;
/// Whether the view's rotate events wait until the gesture fails.
@property BOOL delaysRotationEvents;
/// Where the last event of the gesture happened, in the view's coordinates, or the window's for nil.
- (NSPoint)locationInView:(nullable NSView *)view;

@end

@interface NSGestureRecognizer (NSTouchBar)
/// The kinds of touches the recognizer takes.
@property NSTouchTypeMask allowedTouchTypes API_AVAILABLE(macos(10.12.2));
@end

@interface NSGestureRecognizer (NSSubclassUse)
/// The state, which a subclass sets as it sees its gesture; the change sends the action.
@property NSGestureRecognizerState state;
/// Back to the possible state, after a gesture ends or fails.
- (void)reset;
@end

/// Recognizes clicks: a button going down and up without the pointer moving off, as many times as required.
API_AVAILABLE(macos(10.10))
@interface NSClickGestureRecognizer : NSGestureRecognizer <NSCoding>
/// The buttons that count, bit 0 for the primary one; the primary one at first.
@property NSUInteger buttonMask;
/// The clicks needed; one at first.
@property NSInteger numberOfClicksRequired;
/// The touches needed on a touch bar; one at first.
@property NSInteger numberOfTouchesRequired API_AVAILABLE(macos(10.12.2));
@end

/// Recognizes drags: it begins once the pointer has moved a few points with a button down, changes as it moves, and ends when the button comes up.
API_AVAILABLE(macos(10.10))
@interface NSPanGestureRecognizer : NSGestureRecognizer <NSCoding>
/// The buttons that count, bit 0 for the primary one; the primary one at first.
@property NSUInteger buttonMask;
/// How far the pointer has moved since the gesture began, in the view's coordinates.
- (NSPoint)translationInView:(nullable NSView *)view;
/// Sets the translation, which later moves add to.
- (void)setTranslation:(NSPoint)translation inView:(nullable NSView *)view;
/// How fast the pointer moves, in the view's points a second.
- (NSPoint)velocityInView:(nullable NSView*)view;
/// The touches needed on a touch bar; one at first.
@property NSInteger numberOfTouchesRequired API_DEPRECATED_WITH_REPLACEMENT("minimumNumberOfTouches", macos(10.12.2, 27.0));
@end

/// Recognizes a button held down for a time without the pointer moving far.
API_AVAILABLE(macos(10.10))
@interface NSPressGestureRecognizer : NSGestureRecognizer <NSCoding>
/// The buttons that count, bit 0 for the primary one; the primary one at first.
@property NSUInteger buttonMask;
/// How long the button must be held, in seconds.
@property NSTimeInterval minimumPressDuration;
/// How far, in points, the pointer may move before the press fails.
@property CGFloat allowableMovement;
@end

/// Recognizes a trackpad pinch from magnify events.
API_AVAILABLE(macos(10.10))
@interface NSMagnificationGestureRecognizer : NSGestureRecognizer
/// The change in scale since the gesture began.
@property CGFloat magnification;
@end

/// Recognizes a trackpad rotation from rotate events.
API_AVAILABLE(macos(10.10))
@interface NSRotationGestureRecognizer : NSGestureRecognizer
/// The angle turned since the gesture began, in radians.
@property CGFloat rotation;
@end

NS_ASSUME_NONNULL_END
