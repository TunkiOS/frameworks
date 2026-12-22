#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIControl.h>
#import <UIKit/UITextInput.h>

NS_ASSUME_NONNULL_BEGIN

@class UIFont, UIColor, UIImage, UIMenu, UIMenuElement, UIInputSuggestion;
@protocol UITextFieldDelegate, UIEditMenuInteractionAnimating;

/// The frame drawn around a text field.
typedef NS_ENUM(NSInteger, UITextBorderStyle) {
    /// No frame.
    UITextBorderStyleNone,
    /// A thin line.
    UITextBorderStyleLine,
    /// A sunken bezel.
    UITextBorderStyleBezel,
    /// A rectangle with rounded corners.
    UITextBorderStyleRoundedRect
} API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UITextField.BorderStyle);

/// When one of a text field's overlay views is shown.
typedef NS_ENUM(NSInteger, UITextFieldViewMode) {
    /// Never.
    UITextFieldViewModeNever,
    /// Only while the text is being edited.
    UITextFieldViewModeWhileEditing,
    /// Only while the text is not being edited.
    UITextFieldViewModeUnlessEditing,
    /// At all times.
    UITextFieldViewModeAlways
} API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UITextField.ViewMode);

/// Why a text field stopped editing.
typedef NS_ENUM(NSInteger, UITextFieldDidEndEditingReason) {
    /// The edit was kept.
    UITextFieldDidEndEditingReasonCommitted,
    /// The edit was given up.
    UITextFieldDidEndEditingReasonCancelled API_UNAVAILABLE(ios, watchos) API_AVAILABLE(tvos(10.0))
} API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UITextField.DidEndEditingReason);

/// A control holding one line of editable text, with an optional placeholder,
/// border, background and views at either end.
API_AVAILABLE(ios(2.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UITextField : UIControl <UITextInput, NSCoding>

/// Makes an empty field at a frame; `init` comes here with an empty frame.
- (instancetype)initWithFrame:(CGRect)frame NS_DESIGNATED_INITIALIZER;
/// Reads a field from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

/// The text, or nil for none.
@property (nullable, nonatomic, copy) NSString *text;
/// The text with its attributes; the field's font, color and alignment fill in what the attributes leave out.
@property (nullable, nonatomic, copy) NSAttributedString *attributedText API_AVAILABLE(ios(6.0));
/// The text's color; nil draws black.
@property (nullable, nonatomic, strong) UIColor *textColor;
/// The text's font; nil uses the system font at 12 points.
@property (nullable, nonatomic, strong) UIFont *font;
/// How the text lines up across the field.
@property (nonatomic) NSTextAlignment textAlignment;
/// The frame drawn around the field.
@property (nonatomic) UITextBorderStyle borderStyle;
/// The attributes the whole text takes, built from the font, color and alignment.
@property (nonatomic, copy) NSDictionary<NSAttributedStringKey, id> *defaultTextAttributes API_AVAILABLE(ios(7.0));
/// The text shown in gray while the field is empty.
@property (nullable, nonatomic, copy) NSString *placeholder;
/// The placeholder with its attributes.
@property (nullable, nonatomic, copy) NSAttributedString *attributedPlaceholder API_AVAILABLE(ios(6.0));
/// Whether the text is emptied when editing begins.
@property (nonatomic) BOOL clearsOnBeginEditing;
/// Whether the font shrinks so the text fits the width.
@property (nonatomic) BOOL adjustsFontSizeToFitWidth;
/// The smallest font size the text shrinks to.
@property (nonatomic) CGFloat minimumFontSize;
/// The delegate, which is not retained.
@property (nullable, nonatomic, weak) id<UITextFieldDelegate> delegate;
/// An image drawn over the bounds in place of the border.
@property (nullable, nonatomic, strong) UIImage *background;
/// The image drawn when the field is disabled and has a background.
@property (nullable, nonatomic, strong) UIImage *disabledBackground;
/// Whether the field is being edited.
@property (nonatomic, readonly, getter=isEditing) BOOL editing;
/// Whether styling the text while editing is allowed.
@property (nonatomic) BOOL allowsEditingTextAttributes API_AVAILABLE(ios(6.0));
/// The attributes typed text takes; reset when the selection changes.
@property (nullable, nonatomic, copy) NSDictionary<NSAttributedStringKey, id> *typingAttributes API_AVAILABLE(ios(6.0));
/// When the clear button shows.
@property (nonatomic) UITextFieldViewMode clearButtonMode;
/// A view at the leading end.
@property (nullable, nonatomic, strong) UIView *leftView;
/// When the leading view shows.
@property (nonatomic) UITextFieldViewMode leftViewMode;
/// A view at the trailing end.
@property (nullable, nonatomic, strong) UIView *rightView;
/// When the trailing view shows.
@property (nonatomic) UITextFieldViewMode rightViewMode;

/// The rectangle the border is drawn in.
- (CGRect)borderRectForBounds:(CGRect)bounds;
/// The rectangle the text is drawn in.
- (CGRect)textRectForBounds:(CGRect)bounds;
/// The rectangle the placeholder is drawn in.
- (CGRect)placeholderRectForBounds:(CGRect)bounds;
/// The rectangle the text is edited in.
- (CGRect)editingRectForBounds:(CGRect)bounds;
/// The rectangle of the clear button.
- (CGRect)clearButtonRectForBounds:(CGRect)bounds;
/// The rectangle of the leading view.
- (CGRect)leftViewRectForBounds:(CGRect)bounds;
/// The rectangle of the trailing view.
- (CGRect)rightViewRectForBounds:(CGRect)bounds;
/// Draws the text in a rectangle; no longer called by the field.
- (void)drawTextInRect:(CGRect)rect API_DEPRECATED("This method is no longer called.", ios(2.0, 15.0), visionos(1.0, 1.0)) API_UNAVAILABLE(watchos);
/// Draws the placeholder in a rectangle.
- (void)drawPlaceholderInRect:(CGRect)rect;

/// A view shown in place of the keyboard while the field is edited.
@property (nullable, readwrite, strong) UIView *inputView;
/// A view shown above the keyboard while the field is edited.
@property (nullable, readwrite, strong) UIView *inputAccessoryView API_UNAVAILABLE(visionos);
/// Whether typing replaces the whole text.
@property (nonatomic) BOOL clearsOnInsertion API_AVAILABLE(ios(6.0));

@end

/// What a text field asks of its delegate and tells it while it is edited.
API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@protocol UITextFieldDelegate <NSObject>
@optional
/// Whether editing may begin.
- (BOOL)textFieldShouldBeginEditing:(UITextField *)textField;
/// Editing began.
- (void)textFieldDidBeginEditing:(UITextField *)textField;
/// Whether editing may end.
- (BOOL)textFieldShouldEndEditing:(UITextField *)textField;
/// Editing ended.
- (void)textFieldDidEndEditing:(UITextField *)textField;
/// Editing ended, and why; called in place of the method without the reason when present.
- (void)textFieldDidEndEditing:(UITextField *)textField reason:(UITextFieldDidEndEditingReason)reason API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(watchos);
/// Whether the characters in a range may be replaced.
- (BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string API_DEPRECATED_WITH_REPLACEMENT("-textField:shouldChangeCharactersInRanges:replacementString:", ios(2.0, API_TO_BE_DEPRECATED));
/// Whether the characters in some ranges may be replaced.
- (BOOL)textField:(UITextField *)textField shouldChangeCharactersInRanges:(NSArray<NSValue *> *)ranges replacementString:(NSString *)string API_AVAILABLE(ios(26.0), tvos(26.0), visionos(26.0), watchos(26.0));
/// The selection changed.
- (void)textFieldDidChangeSelection:(UITextField *)textField API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos);
/// Whether the clear button may empty the field.
- (BOOL)textFieldShouldClear:(UITextField *)textField;
/// Return was pressed; whether the field acts on it.
- (BOOL)textFieldShouldReturn:(UITextField *)textField;
/// The edit menu for a range, or nil for the standard one.
- (nullable UIMenu *)textField:(UITextField *)textField editMenuForCharactersInRange:(NSRange)range suggestedActions:(NSArray<UIMenuElement *> *)suggestedActions API_UNAVAILABLE(watchos) API_DEPRECATED_WITH_REPLACEMENT("-textField:editMenuForCharactersInRanges:suggestedActions", ios(16.0, API_TO_BE_DEPRECATED));
/// The edit menu for some ranges, or nil for the standard one.
- (nullable UIMenu *)textField:(UITextField *)textField editMenuForCharactersInRanges:(NSArray<NSValue *> *)ranges suggestedActions:(NSArray<UIMenuElement *> *)suggestedActions API_AVAILABLE(ios(26.0), tvos(26.0), visionos(26.0), watchos(26.0));
/// The edit menu is about to show.
- (void)textField:(UITextField *)textField willPresentEditMenuWithAnimator:(id<UIEditMenuInteractionAnimating>)animator API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(textField(_:willPresentEditMenuWith:));
/// The edit menu is about to go.
- (void)textField:(UITextField *)textField willDismissEditMenuWithAnimator:(id<UIEditMenuInteractionAnimating>)animator API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(textField(_:willDismissEditMenuWith:));
/// A suggestion was picked to be inserted.
- (void)textField:(UITextField *)textField insertInputSuggestion:(UIInputSuggestion *)inputSuggestion API_AVAILABLE(ios(18.4)) API_UNAVAILABLE(macCatalyst, watchos, tvos, visionos, macos) NS_SWIFT_NAME(textField(_:insertInputSuggestion:));
@end

NS_ASSUME_NONNULL_END
