#import <Foundation/Foundation.h>
#import <UIKit/UIViewController.h>

NS_ASSUME_NONNULL_BEGIN

@class UIAlertAction, UIAlertController, UITextField;

/// How an alert's button looks: plain, the one that backs out, or one that
/// destroys something.
typedef NS_ENUM(NSInteger, UIAlertActionStyle) {
    /// A plain button.
    UIAlertActionStyleDefault = 0,
    /// The button that backs out without doing anything.
    UIAlertActionStyleCancel,
    /// A button for something that deletes or cannot be undone.
    UIAlertActionStyleDestructive
} NS_SWIFT_NAME(UIAlertAction.Style) API_AVAILABLE(ios(8.0), macCatalyst(13.1));

/// Whether an alert controller is a sheet of choices or a modal alert.
typedef NS_ENUM(NSInteger, UIAlertControllerStyle) {
    /// A sheet of choices tied to what the user touched.
    UIAlertControllerStyleActionSheet = 0,
    /// A modal alert in the middle of the screen.
    UIAlertControllerStyleAlert
} NS_SWIFT_NAME(UIAlertController.Style) API_AVAILABLE(ios(8.0), macCatalyst(13.1));

/// How serious an alert is.
typedef NS_ENUM(NSInteger, UIAlertControllerSeverity) {
    /// An ordinary alert.
    UIAlertControllerSeverityDefault = 0,
    /// An alert about something that needs attention now.
    UIAlertControllerSeverityCritical
} NS_SWIFT_NAME(UIAlertController.Severity) API_AVAILABLE(ios(16.0), macCatalyst(16.0));

/// One button of an alert: a title, a style, and a block run when it is
/// chosen.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(8.0), macCatalyst(13.1))
@interface UIAlertAction : NSObject <NSCopying>

/// An action with a title, a style and a block to run when it is chosen.
+ (instancetype)actionWithTitle:(nullable NSString *)title style:(UIAlertActionStyle)style handler:(void (^ __nullable)(UIAlertAction *action))handler NS_SWIFT_NAME(action(title:style:handler:)) API_AVAILABLE(ios(8.0), macCatalyst(13.1));
/// The button's title.
@property (nullable, nonatomic, readonly) NSString *title API_AVAILABLE(ios(8.0), macCatalyst(13.1));
/// The button's style.
@property (nonatomic, readonly) UIAlertActionStyle style API_AVAILABLE(ios(8.0), macCatalyst(13.1));
/// Whether the button can be chosen.
@property (nonatomic, getter=isEnabled) BOOL enabled API_AVAILABLE(ios(8.0), macCatalyst(13.1));

@end

/// A controller that shows an alert or an action sheet: a title, a message,
/// buttons and, for alerts, text fields.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(8.0), macCatalyst(13.1))
@interface UIAlertController : UIViewController

/// Reading an alert from an archive; not written yet.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

/// A controller with a title, a message and a style.
+ (instancetype)alertControllerWithTitle:(nullable NSString *)title message:(nullable NSString *)message preferredStyle:(UIAlertControllerStyle)preferredStyle NS_SWIFT_NAME(alertController(title:message:preferredStyle:)) API_AVAILABLE(ios(8.0), macCatalyst(13.1));
/// Adds a button; there can be only one cancel button.
- (void)addAction:(UIAlertAction *)action API_AVAILABLE(ios(8.0), macCatalyst(13.1));
/// The buttons, in the order they were added.
@property (nonatomic, readonly) NSArray<UIAlertAction *> *actions API_AVAILABLE(ios(8.0), macCatalyst(13.1));
/// The button chosen by the return key; one of the buttons, or nil.
@property (nonatomic, strong, nullable) UIAlertAction *preferredAction API_AVAILABLE(ios(9.0), macCatalyst(13.1));
/// Adds a text field to an alert and hands it to the block to set up.
- (void)addTextFieldWithConfigurationHandler:(void (^ __nullable)(UITextField *textField))configurationHandler API_AVAILABLE(ios(8.0), macCatalyst(13.1));
/// The alert's text fields, in the order they were added.
@property (nullable, nonatomic, readonly) NSArray<UITextField *> *textFields API_AVAILABLE(ios(8.0), macCatalyst(13.1));
/// The alert's title.
@property (nullable, nonatomic, copy) NSString *title API_AVAILABLE(ios(8.0), macCatalyst(13.1));
/// The text under the title.
@property (nullable, nonatomic, copy) NSString *message API_AVAILABLE(ios(8.0), macCatalyst(13.1));
/// Whether it is an alert or an action sheet.
@property (nonatomic, readonly) UIAlertControllerStyle preferredStyle API_AVAILABLE(ios(8.0), macCatalyst(13.1));
/// How serious the alert is.
@property (nonatomic) UIAlertControllerSeverity severity API_AVAILABLE(ios(16.0), macCatalyst(16.0));

/// Chooses a button as a user would: the controller is dismissed, then the
/// button's block runs. A platform layer calls this.
- (void)_compatChooseAction:(UIAlertAction *)action;

@end

/// An alert as spring-loaded drags see it.
@interface UIAlertController (UIKitSpringLoading)
/// Whether hovering a drag over a button chooses it; no until set.
@property (nonatomic, assign, getter=isSpringLoaded) BOOL springLoaded API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, tvos);
@end

/// An action as accessibility sees it.
@interface UIAlertAction (UIKitAccessibilityIdentification)
/// The name tests use to find the action; none until set, and not carried by copies.
@property (nullable, nonatomic, copy) NSString *accessibilityIdentifier API_AVAILABLE(ios(5.0));
@end

NS_ASSUME_NONNULL_END
