#import <Foundation/Foundation.h>
#import <UIKit/UIView.h>
#import <UIKit/UIViewController.h>
#import <UIKit/UITextInput.h>
#import <UIKit/NSLayoutAnchor.h>
#import <UIKit/UITrackingLayoutGuide.h>

NS_ASSUME_NONNULL_BEGIN

@class UILexicon, UIEvent, UITextInputMode;

/// How an input view's background looks.
typedef NS_ENUM(NSInteger, UIInputViewStyle) {
    /// No background of its own.
    UIInputViewStyleDefault,
    /// The keyboard's background.
    UIInputViewStyleKeyboard,
} API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(watchos);

/// A view to use as a responder's input view or input accessory view, with the keyboard's look when asked.
API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIInputView : UIView
/// The look the view was made with.
@property (nonatomic, readonly) UIInputViewStyle inputViewStyle;
/// Whether the view's own constraints decide its height rather than the system's; NO at first.
@property (nonatomic, assign) BOOL allowsSelfSizing API_AVAILABLE(ios(9.0));
/// A view with a frame and a look.
- (instancetype)initWithFrame:(CGRect)frame inputViewStyle:(UIInputViewStyle)inputViewStyle NS_DESIGNATED_INITIALIZER;
/// Reads a view from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
@end

/// What a custom keyboard sees of the text it types into.
API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@protocol UITextDocumentProxy <UIKeyInput>
/// The text before the insertion point, as far as the system shares it.
@property (nullable, nonatomic, readonly) NSString *documentContextBeforeInput;
/// The text after the insertion point.
@property (nullable, nonatomic, readonly) NSString *documentContextAfterInput;
/// The selected text.
@property (nullable, nonatomic, readonly) NSString *selectedText API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos);
/// The input mode the text asks for.
@property (nullable, nonatomic, readonly) UITextInputMode *documentInputMode API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(watchos);
/// Names the text being typed into.
@property (nonatomic, readonly, copy) NSUUID *documentIdentifier API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos);
/// Moves the insertion point by characters.
- (void)adjustTextPositionByCharacterOffset:(NSInteger)offset;
/// Puts marked text in place of the marked text or the selection.
- (void)setMarkedText:(NSString *)markedText selectedRange:(NSRange)selectedRange API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// Accepts the marked text.
- (void)unmarkText API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
@end

/// The controller of a custom keyboard or of a responder's input view. Outside a keyboard extension it has no
/// document: its proxy reports no text and takes none.
API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIInputViewController : UIViewController <UITextInputDelegate>
/// A controller whose view is loaded from a nib, or made when first asked for.
- (instancetype)initWithNibName:(nullable NSString *)nibNameOrNil bundle:(nullable NSBundle *)nibBundleOrNil NS_DESIGNATED_INITIALIZER;
/// Reads a controller from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// The controller's view, an input view made when first asked for.
@property (nullable, nonatomic, strong) UIInputView *inputView;
/// The text the keyboard types into.
@property (nonatomic, readonly) id<UITextDocumentProxy> textDocumentProxy;
/// The keyboard's language; nil, the extension's own, at first.
@property (nullable, nonatomic, copy) NSString *primaryLanguage;
/// Whether the keyboard shows a dictation key.
@property (nonatomic) BOOL hasDictationKey;
/// Whether the keyboard has full access.
@property (nonatomic, readonly) BOOL hasFullAccess API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos);
/// Whether the keyboard should show a key to switch to the next one.
@property (nonatomic, readonly) BOOL needsInputModeSwitchKey API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos);
/// Puts the keyboard away.
- (void)dismissKeyboard;
/// Switches to the next keyboard.
- (void)advanceToNextInputMode;
/// Handles a touch on the switch key: a tap switches to the next keyboard.
- (void)handleInputModeListFromView:(nonnull UIView *)view withEvent:(nonnull UIEvent *)event API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(watchos);
/// Hands the keyboard the person's lexicon, later, on the main queue.
- (void)requestSupplementaryLexiconWithCompletion:(void (^)(UILexicon *))completionHandler;
@end

/// A view's guide to the keyboard's place. There is no software keyboard here, so the keyboard is always away:
/// the guide's top follows the bottom of the safe area and its bottom the view's bottom.
API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_UI_ACTOR
@interface UIKeyboardLayoutGuide : UITrackingLayoutGuide
/// Whether the guide follows the keyboard when it is not docked; NO at first.
@property (nonatomic, readwrite) BOOL followsUndockedKeyboard;
/// Whether the guide's top stops at the bottom of the safe area when the keyboard is away.
@property (nonatomic, readwrite) BOOL usesBottomSafeArea API_AVAILABLE(ios(17.0));
/// How far above the keyboard a drag must reach to put it away.
@property (nonatomic, readwrite) CGFloat keyboardDismissPadding API_AVAILABLE(ios(17.0));
@end

/// The keyboard layout guide of a view.
@interface UIView (UIKeyboardLayoutGuide)
/// The view's guide to the keyboard, made and added to the view when first asked for.
@property (nonatomic, readonly, strong) UIKeyboardLayoutGuide *keyboardLayoutGuide API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(tvos, watchos);
@end

/// The input views of a responder.
@interface UIResponder (UIResponderInputViews)
/// The view shown in place of the keyboard while the responder is first; nil, the keyboard, by default.
@property (nullable, nonatomic, readonly, strong) __kindof UIView *inputView API_AVAILABLE(ios(3.2));
/// The view shown above the keyboard; nil by default.
@property (nullable, nonatomic, readonly, strong) __kindof UIView *inputAccessoryView API_AVAILABLE(ios(3.2));
/// The shortcuts of the keyboard's bar for the responder.
@property (nonatomic, readonly, strong, nonnull) UITextInputAssistantItem *inputAssistantItem API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(tvos, watchos);
/// The controller of the input view; nil by default.
@property (nullable, nonatomic, readonly, strong) UIInputViewController *inputViewController API_AVAILABLE(ios(8.0));
/// The controller of the input accessory view; nil by default.
@property (nullable, nonatomic, readonly, strong) UIInputViewController *inputAccessoryViewController API_AVAILABLE(ios(8.0));
/// The keyboard in use while the responder takes text, else nil.
@property (nullable, nonatomic, readonly, strong) UITextInputMode *textInputMode API_AVAILABLE(ios(7.0));
/// A name under which the system remembers the responder's keyboard; nil by default.
@property (nullable, nonatomic, readonly, strong) NSString *textInputContextIdentifier API_AVAILABLE(ios(7.0));
/// Forgets the keyboard remembered under a name.
+ (void)clearTextInputContextIdentifier:(NSString *)identifier API_AVAILABLE(ios(7.0));
@end

NS_ASSUME_NONNULL_END
