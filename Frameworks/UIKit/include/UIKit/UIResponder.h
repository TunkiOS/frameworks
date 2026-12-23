#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIEvent.h>
#import <UIKit/UITouch.h>

NS_ASSUME_NONNULL_BEGIN

@class NSTouchBar;

/// Whether a responder takes part in the system's editing gestures.
typedef NS_ENUM(NSInteger, UIEditingInteractionConfiguration) {
    /// It takes no part.
    UIEditingInteractionConfigurationNone = 0,
    /// It takes part as the system decides.
    UIEditingInteractionConfigurationDefault = 1,
} API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);

/// The base of everything that can take part in event handling: it knows
/// the next object up the responder chain, and whether it is the first
/// responder, where keyboard and action messages arrive first.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(2.0), macCatalyst(13.1))
@interface UIResponder : NSObject

/// Makes a responder that is on no chain and is not first responder.
- (instancetype)init NS_DESIGNATED_INITIALIZER;

/// The next object up the chain; nil for a plain responder.
@property (nonatomic, readonly, nullable) UIResponder *nextResponder NS_SWIFT_NAME(next) API_AVAILABLE(ios(2.0), macCatalyst(13.1));

/// Whether the responder agrees to become first responder; NO unless a
/// subclass says otherwise.
@property (nonatomic, readonly) BOOL canBecomeFirstResponder API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Makes the responder first responder, once the current one has resigned;
/// NO if either refuses. A view's first responder is kept by its window, any
/// other responder's by the process.
- (BOOL)becomeFirstResponder API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Whether the responder agrees to give up first responder; YES by default.
@property (nonatomic, readonly) BOOL canResignFirstResponder API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Stops being first responder, if it is; YES unless an override refuses.
- (BOOL)resignFirstResponder API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Whether the responder is first responder now.
@property (nonatomic, readonly) BOOL isFirstResponder API_AVAILABLE(ios(2.0), macCatalyst(13.1));

/// Action routing. A responder can perform an action when it implements the
/// selector; the target is the first responder on the chain that can.
- (BOOL)canPerformAction:(SEL)action withSender:(nullable id)sender API_AVAILABLE(ios(3.0), macCatalyst(13.1));
/// The responder, this one or one up the chain, that performs the action;
/// nil if none can.
- (nullable id)targetForAction:(SEL)action withSender:(nullable id)sender API_AVAILABLE(ios(7.0), macCatalyst(13.1));

/// The undo manager of the nearest responder up the chain that has one.
@property (nonatomic, readonly, nullable) NSUndoManager *undoManager API_AVAILABLE(ios(3.0), macCatalyst(13.1));
/// Asks for the input views to be shown again; there are none yet, so it
/// does nothing.
- (void)reloadInputViews API_AVAILABLE(ios(3.2), macCatalyst(13.1));

/// Editing actions that responders which edit override. This one copies the
/// selection to the pasteboard; it does nothing here.
- (void)copy:(nullable id)sender;
/// Removes the selection to the pasteboard; does nothing here.
- (void)cut:(nullable id)sender;
/// Inserts the pasteboard's contents; does nothing here.
- (void)paste:(nullable id)sender;
/// Removes the selection; does nothing here.
- (void)delete:(nullable id)sender;
/// Selects the item at the insertion point; does nothing here.
- (void)select:(nullable id)sender;
/// Selects everything; does nothing here.
- (void)selectAll:(nullable id)sender;

/// Touch delivery. Each message goes on to the next responder unless the
/// responder overrides it, which is how a touch nobody handles reaches the
/// end of the chain.
- (void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(nullable UIEvent *)event API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Touches moved; passed up the chain unless overridden.
- (void)touchesMoved:(NSSet<UITouch *> *)touches withEvent:(nullable UIEvent *)event API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Touches lifted; passed up the chain unless overridden.
- (void)touchesEnded:(NSSet<UITouch *> *)touches withEvent:(nullable UIEvent *)event API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Touches taken away, by a gesture recognizer for example; passed up the
/// chain unless overridden.
- (void)touchesCancelled:(NSSet<UITouch *> *)touches withEvent:(nullable UIEvent *)event API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Estimated values of touches became final; passed up the chain unless
/// overridden. Nothing sends it yet, since no values are estimated.
- (void)touchesEstimatedPropertiesUpdated:(NSSet<UITouch *> *)touches API_AVAILABLE(ios(9.1), macCatalyst(13.1));

/// Motion delivery, passed up the chain in the same way.
- (void)motionBegan:(UIEventSubtype)motion withEvent:(nullable UIEvent *)event API_AVAILABLE(ios(3.0), macCatalyst(13.1));
/// A motion finished; passed up the chain unless overridden.
- (void)motionEnded:(UIEventSubtype)motion withEvent:(nullable UIEvent *)event API_AVAILABLE(ios(3.0), macCatalyst(13.1));
/// A motion was abandoned; passed up the chain unless overridden.
- (void)motionCancelled:(UIEventSubtype)motion withEvent:(nullable UIEvent *)event API_AVAILABLE(ios(3.0), macCatalyst(13.1));

/// A media command from an accessory; passed up the chain unless overridden.
- (void)remoteControlReceivedWithEvent:(nullable UIEvent *)event API_AVAILABLE(ios(4.0));

/// Whether the responder takes part in the system's editing gestures; the
/// default configuration here.
@property (nonatomic, readonly) UIEditingInteractionConfiguration editingInteractionConfiguration API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);

@end

/// The Touch Bar of a responder, a class of AppKit's, so written apart.
@interface UIResponder (UIResponderTouchBarProvider)
/// The responder's Touch Bar: the one set, or else the one `makeTouchBar`
/// makes, which is kept once there is one.
@property (nonatomic, strong, readwrite, nullable) NSTouchBar *touchBar API_AVAILABLE(macCatalyst(13.0));
/// Makes the responder's Touch Bar; none here, for subclasses.
- (nullable NSTouchBar *)makeTouchBar API_AVAILABLE(macCatalyst(13.0));
@end

/// Filling a text input from text the camera sees.
@interface UIResponder (UICaptureTextFromCameraSupporting)
/// Asks for text from the camera to be put in the responder; with no camera here, nothing is captured.
- (void)captureTextFromCamera:(nullable id)sender API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos);
@end

/// Turns the typing attributes a text view is given into the ones it uses.
typedef NSDictionary<NSAttributedStringKey, id> * _Nonnull (^UITextAttributesConversionHandler)(NSDictionary<NSAttributedStringKey, id> * _Nonnull attributes) API_UNAVAILABLE(watchos);

NS_ASSUME_NONNULL_END
