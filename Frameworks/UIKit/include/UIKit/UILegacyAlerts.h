#import <Foundation/Foundation.h>
#import <UIKit/UIView.h>
#import <UIKit/UIBarButtonItem.h>

@class UITextField, UIToolbar, UITabBar;
@protocol UIAlertViewDelegate, UIActionSheetDelegate;

NS_ASSUME_NONNULL_BEGIN

/// What an alert view asks the user to type, if anything.
typedef NS_ENUM(NSInteger, UIAlertViewStyle) {
    /// Nothing to type.
    UIAlertViewStyleDefault = 0,
    /// One hidden field, for a password.
    UIAlertViewStyleSecureTextInput,
    /// One plain field.
    UIAlertViewStylePlainTextInput,
    /// A plain field for a login and a hidden one for a password.
    UIAlertViewStyleLoginAndPasswordInput
} API_UNAVAILABLE(tvos, watchos);

/// The look of an action sheet.
typedef NS_ENUM(NSInteger, UIActionSheetStyle) {
    /// The look of the bar the sheet is shown from.
    UIActionSheetStyleAutomatic = -1,
    /// The default look.
    UIActionSheetStyleDefault = UIBarStyleDefault,
    /// Dark and see-through.
    UIActionSheetStyleBlackTranslucent = UIBarStyleBlackTranslucent,
    /// Dark and solid.
    UIActionSheetStyleBlackOpaque = UIBarStyleBlackOpaque,
} API_DEPRECATED("UIActionSheet is deprecated. Use UIAlertController with a preferredStyle of UIAlertControllerStyleActionSheet instead.", ios(2.0, 13.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(visionos, watchos);

/// The old alert: a title, a message and buttons, shown through an alert controller, telling its delegate
/// which button was chosen.
API_DEPRECATED("UIAlertView is deprecated. Use UIAlertController with a preferredStyle of UIAlertControllerStyleAlert instead", ios(2.0, 9.0)) API_UNAVAILABLE(visionos, watchos) NS_SWIFT_UI_ACTOR
@interface UIAlertView : UIView
/// An alert with a cancel button first and then the other buttons, in order.
- (instancetype)initWithTitle:(nullable NSString *)title message:(nullable NSString *)message delegate:(nullable id)delegate cancelButtonTitle:(nullable NSString *)cancelButtonTitle otherButtonTitles:(nullable NSString *)otherButtonTitles, ... NS_REQUIRES_NIL_TERMINATION;
- (id)initWithFrame:(CGRect)frame NS_DESIGNATED_INITIALIZER;
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// The object told about the alert.
@property (nullable, nonatomic, weak) id delegate;
/// The alert's title.
@property (nonatomic, copy) NSString *title;
/// The text under the title.
@property (nullable, nonatomic, copy) NSString *message;
/// Adds a button at the end; its index. A button needs a title.
- (NSInteger)addButtonWithTitle:(nullable NSString *)title;
/// The title of a button; a missing index raises NSRangeException.
- (nullable NSString *)buttonTitleAtIndex:(NSInteger)buttonIndex;
/// How many buttons there are.
@property (nonatomic, readonly) NSInteger numberOfButtons;
/// The index of the cancel button; -1 for none.
@property (nonatomic) NSInteger cancelButtonIndex;
/// The index of the first of the initializer's other buttons; -1 for none.
@property (nonatomic, readonly) NSInteger firstOtherButtonIndex;
/// Whether the alert is shown.
@property (nonatomic, readonly, getter=isVisible) BOOL visible;
/// Shows the alert over the key window's front controller.
- (void)show;
/// Dismisses the alert as if a button were chosen.
- (void)dismissWithClickedButtonIndex:(NSInteger)buttonIndex animated:(BOOL)animated;
/// What the alert asks the user to type.
@property (nonatomic, assign) UIAlertViewStyle alertViewStyle API_AVAILABLE(ios(5.0));
/// One of the style's text fields; nil when the style has no field at the index.
- (nullable UITextField *)textFieldAtIndex:(NSInteger)textFieldIndex API_AVAILABLE(ios(5.0));
@end

/// An object told about an alert view.
API_UNAVAILABLE(tvos, visionos, watchos) NS_SWIFT_UI_ACTOR
@protocol UIAlertViewDelegate <NSObject>
@optional
/// A button was chosen.
- (void)alertView:(UIAlertView *)alertView clickedButtonAtIndex:(NSInteger)buttonIndex API_DEPRECATED("Use UIAlertController instead.", ios(2.0, 9.0));
/// The alert is cancelled by the system.
- (void)alertViewCancel:(UIAlertView *)alertView API_DEPRECATED("Use UIAlertController instead.", ios(2.0, 9.0));
/// The alert is about to show.
- (void)willPresentAlertView:(UIAlertView *)alertView API_DEPRECATED("Use UIAlertController instead.", ios(2.0, 9.0));
/// The alert is shown.
- (void)didPresentAlertView:(UIAlertView *)alertView API_DEPRECATED("Use UIAlertController instead.", ios(2.0, 9.0));
/// The alert is about to go away after a button.
- (void)alertView:(UIAlertView *)alertView willDismissWithButtonIndex:(NSInteger)buttonIndex API_DEPRECATED("Use UIAlertController instead.", ios(2.0, 9.0));
/// The alert went away after a button.
- (void)alertView:(UIAlertView *)alertView didDismissWithButtonIndex:(NSInteger)buttonIndex API_DEPRECATED("Use UIAlertController instead.", ios(2.0, 9.0));
/// Whether the first other button can be chosen, asked as the user types.
- (BOOL)alertViewShouldEnableFirstOtherButton:(UIAlertView *)alertView API_DEPRECATED("Use UIAlertController instead.", ios(2.0, 9.0));
@end

/// The old action sheet: a list of buttons, shown through an alert controller, telling its delegate which one
/// was chosen.
API_DEPRECATED("UIActionSheet is deprecated. Use UIAlertController with a preferredStyle of UIAlertControllerStyleActionSheet instead", ios(2.0, 8.3)) API_UNAVAILABLE(visionos, watchos) NS_SWIFT_UI_ACTOR
@interface UIActionSheet : UIView
/// A sheet with the destructive button first, then the other buttons, then the cancel button.
- (instancetype)initWithTitle:(nullable NSString *)title delegate:(nullable id<UIActionSheetDelegate>)delegate cancelButtonTitle:(nullable NSString *)cancelButtonTitle destructiveButtonTitle:(nullable NSString *)destructiveButtonTitle otherButtonTitles:(nullable NSString *)otherButtonTitles, ... NS_REQUIRES_NIL_TERMINATION;
/// The object told about the sheet.
@property (nullable, nonatomic, weak) id<UIActionSheetDelegate> delegate;
/// The sheet's title.
@property (nonatomic, copy) NSString *title;
/// The sheet's look.
@property (nonatomic) UIActionSheetStyle actionSheetStyle;
/// Adds a button at the end; its index. A button needs a title.
- (NSInteger)addButtonWithTitle:(nullable NSString *)title;
/// The title of a button; a missing index raises NSRangeException.
- (nullable NSString *)buttonTitleAtIndex:(NSInteger)buttonIndex;
/// How many buttons there are.
@property (nonatomic, readonly) NSInteger numberOfButtons;
/// The index of the cancel button; -1 for none.
@property (nonatomic) NSInteger cancelButtonIndex;
/// The index of the destructive button; -1 for none.
@property (nonatomic) NSInteger destructiveButtonIndex;
/// The index of the first of the initializer's other buttons; -1 for none.
@property (nonatomic, readonly) NSInteger firstOtherButtonIndex;
/// Whether the sheet is shown.
@property (nonatomic, readonly, getter=isVisible) BOOL visible;
/// Shows the sheet from a toolbar.
- (void)showFromToolbar:(UIToolbar *)view;
/// Shows the sheet from a tab bar.
- (void)showFromTabBar:(UITabBar *)view;
/// Shows the sheet pointing at a bar button.
- (void)showFromBarButtonItem:(UIBarButtonItem *)item animated:(BOOL)animated API_AVAILABLE(ios(3.2));
/// Shows the sheet pointing at a rectangle of a view.
- (void)showFromRect:(CGRect)rect inView:(UIView *)view animated:(BOOL)animated API_AVAILABLE(ios(3.2));
/// Shows the sheet over a view.
- (void)showInView:(UIView *)view;
/// Dismisses the sheet as if a button were chosen.
- (void)dismissWithClickedButtonIndex:(NSInteger)buttonIndex animated:(BOOL)animated;
@end

/// An object told about an action sheet.
API_UNAVAILABLE(tvos, watchos) NS_SWIFT_UI_ACTOR
@protocol UIActionSheetDelegate <NSObject>
@optional
/// A button was chosen.
- (void)actionSheet:(UIActionSheet *)actionSheet clickedButtonAtIndex:(NSInteger)buttonIndex API_DEPRECATED("Use UIAlertController instead.", ios(2.0, 8.3)) API_UNAVAILABLE(visionos);
/// The sheet is cancelled by the system.
- (void)actionSheetCancel:(UIActionSheet *)actionSheet API_DEPRECATED("Use UIAlertController instead.", ios(2.0, 8.3)) API_UNAVAILABLE(visionos);
/// The sheet is about to show.
- (void)willPresentActionSheet:(UIActionSheet *)actionSheet API_DEPRECATED("Use UIAlertController instead.", ios(2.0, 8.3)) API_UNAVAILABLE(visionos);
/// The sheet is shown.
- (void)didPresentActionSheet:(UIActionSheet *)actionSheet API_DEPRECATED("Use UIAlertController instead.", ios(2.0, 8.3)) API_UNAVAILABLE(visionos);
/// The sheet is about to go away after a button.
- (void)actionSheet:(UIActionSheet *)actionSheet willDismissWithButtonIndex:(NSInteger)buttonIndex API_DEPRECATED("Use UIAlertController instead.", ios(2.0, 8.3)) API_UNAVAILABLE(visionos);
/// The sheet went away after a button.
- (void)actionSheet:(UIActionSheet *)actionSheet didDismissWithButtonIndex:(NSInteger)buttonIndex API_DEPRECATED("Use UIAlertController instead.", ios(2.0, 8.3)) API_UNAVAILABLE(visionos);
@end

NS_ASSUME_NONNULL_END
