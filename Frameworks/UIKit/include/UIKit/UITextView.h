#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIScrollView.h>
#import <UIKit/UITextInput.h>
#import <UIKit/UITextItemInteraction.h>

NS_ASSUME_NONNULL_BEGIN

@class UITextView, UIFont, UIColor, UIMenu, UIMenuElement, UIAction, UIInputSuggestion, UITextItem, UITextItemMenuConfiguration;
@class UITextFormattingViewController, NSTextAttachment, NSTextContainer, NSLayoutManager, NSTextLayoutManager, NSTextStorage;
@protocol UITextViewDelegate, UIEditMenuInteractionAnimating, UIContextMenuInteractionAnimating;

/// The frame drawn around a text view.
typedef NS_ENUM(NSInteger, UITextViewBorderStyle) {
    /// No frame.
    UITextViewBorderStyleNone,
    /// A rectangle with rounded corners.
    UITextViewBorderStyleRoundedRect API_AVAILABLE(visionos(1.0)) API_UNAVAILABLE(ios, watchos),
} API_AVAILABLE(ios(17.0), visionos(1.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UITextView.BorderStyle);

/// What a text view asks of its delegate and tells it while it is edited.
API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@protocol UITextViewDelegate <NSObject, UIScrollViewDelegate>
@optional
/// Whether editing may begin.
- (BOOL)textViewShouldBeginEditing:(UITextView *)textView;
/// Whether editing may end.
- (BOOL)textViewShouldEndEditing:(UITextView *)textView;
/// Editing began.
- (void)textViewDidBeginEditing:(UITextView *)textView;
/// Editing ended.
- (void)textViewDidEndEditing:(UITextView *)textView;
/// Whether the text in a range may be replaced.
- (BOOL)textView:(UITextView *)textView shouldChangeTextInRange:(NSRange)range replacementText:(NSString *)text API_DEPRECATED_WITH_REPLACEMENT("-textView:shouldChangeTextInRanges:replacementText:", ios(2.0, API_TO_BE_DEPRECATED));
/// Whether the text in some ranges may be replaced.
- (BOOL)textView:(UITextView *)textView shouldChangeTextInRanges:(NSArray<NSValue *> *)ranges replacementText:(NSString *)text API_AVAILABLE(ios(26.0), tvos(26.0), visionos(26.0), watchos(26.0));
/// The text changed through editing.
- (void)textViewDidChange:(UITextView *)textView;
/// The selection changed.
- (void)textViewDidChangeSelection:(UITextView *)textView;
/// The edit menu for a range, or nil for the standard one.
- (nullable UIMenu *)textView:(UITextView *)textView editMenuForTextInRange:(NSRange)range suggestedActions:(NSArray<UIMenuElement *> *)suggestedActions API_UNAVAILABLE(watchos) API_DEPRECATED_WITH_REPLACEMENT("-textView:editMenuForTextInRanges:suggestedActions:", ios(16.0, API_TO_BE_DEPRECATED));
/// The edit menu for some ranges, or nil for the standard one.
- (nullable UIMenu *)textView:(UITextView *)textView editMenuForTextInRanges:(NSArray<NSValue *> *)ranges suggestedActions:(NSArray<UIMenuElement *> *)suggestedActions API_AVAILABLE(ios(26.0), tvos(26.0), visionos(26.0), watchos(26.0));
/// The edit menu is about to show.
- (void)textView:(UITextView *)textView willPresentEditMenuWithAnimator:(id<UIEditMenuInteractionAnimating>)animator API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(textView(_:willPresentEditMenuWith:));
/// The edit menu is about to go.
- (void)textView:(UITextView *)textView willDismissEditMenuWithAnimator:(id<UIEditMenuInteractionAnimating>)animator API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(textView(_:willDismissEditMenuWith:));
/// The action run when a link or attachment is tapped, or nil for none.
- (nullable UIAction *)textView:(UITextView *)textView primaryActionForTextItem:(UITextItem *)textItem defaultAction:(UIAction *)defaultAction API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(tvos, watchos);
/// The menu shown for a link or attachment, or nil for none.
- (nullable UITextItemMenuConfiguration *)textView:(UITextView *)textView menuConfigurationForTextItem:(UITextItem *)textItem defaultMenu:(UIMenu *)defaultMenu API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(watchos);
/// The menu of a link or attachment is about to show.
- (void)textView:(UITextView *)textView textItemMenuWillDisplayForTextItem:(UITextItem *)textItem animator:(id<UIContextMenuInteractionAnimating>)animator API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(watchos);
/// The menu of a link or attachment is about to go.
- (void)textView:(UITextView *)textView textItemMenuWillEndForTextItem:(UITextItem *)textItem animator:(id<UIContextMenuInteractionAnimating>)animator API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(watchos);
/// Writing tools are about to work on the text.
- (void)textViewWritingToolsWillBegin:(UITextView *)textView API_AVAILABLE(ios(18.0), visionos(2.4)) API_UNAVAILABLE(tvos, watchos);
/// Writing tools finished working on the text.
- (void)textViewWritingToolsDidEnd:(UITextView *)textView API_AVAILABLE(ios(18.0), visionos(2.4)) API_UNAVAILABLE(tvos, watchos);
/// The ranges writing tools leave alone within a range.
- (NSArray<NSValue *> *)textView:(UITextView *)textView writingToolsIgnoredRangesInEnclosingRange:(NSRange)enclosingRange API_AVAILABLE(ios(18.0), visionos(2.4)) API_UNAVAILABLE(tvos, watchos);
/// Whether a link may be acted on.
- (BOOL)textView:(UITextView *)textView shouldInteractWithURL:(NSURL *)URL inRange:(NSRange)characterRange interaction:(UITextItemInteraction)interaction API_DEPRECATED("Replaced by primaryActionForTextItem: and menuConfigurationForTextItem: for additional customization options.", ios(10.0, 17.0), visionos(1.0, 1.0)) API_UNAVAILABLE(watchos);
/// Whether an attachment may be acted on.
- (BOOL)textView:(UITextView *)textView shouldInteractWithTextAttachment:(NSTextAttachment *)textAttachment inRange:(NSRange)characterRange interaction:(UITextItemInteraction)interaction API_DEPRECATED("Replaced by primaryActionForTextItem: and menuConfigurationForTextItem: for additional customization options.", ios(10.0, 17.0), visionos(1.0, 1.0)) API_UNAVAILABLE(watchos);
/// Whether a link may be opened.
- (BOOL)textView:(UITextView *)textView shouldInteractWithURL:(NSURL *)URL inRange:(NSRange)characterRange API_DEPRECATED_WITH_REPLACEMENT("textView:shouldInteractWithURL:inRange:interaction:", ios(7.0, 10.0)) API_UNAVAILABLE(visionos, watchos);
/// Whether an attachment may be opened.
- (BOOL)textView:(UITextView *)textView shouldInteractWithTextAttachment:(NSTextAttachment *)textAttachment inRange:(NSRange)characterRange API_DEPRECATED_WITH_REPLACEMENT("textView:shouldInteractWithTextAttachment:inRange:interaction:", ios(7.0, 10.0)) API_UNAVAILABLE(visionos, watchos);
/// The formatting panel is about to show.
- (void)textView:(UITextView *)textView willBeginFormattingWithViewController:(UITextFormattingViewController *)viewController API_AVAILABLE(ios(18.0), visionos(26.0)) API_UNAVAILABLE(macCatalyst) API_UNAVAILABLE(watchos, tvos);
/// The formatting panel showed.
- (void)textView:(UITextView *)textView didBeginFormattingWithViewController:(UITextFormattingViewController *)viewController API_AVAILABLE(ios(18.0), visionos(26.0)) API_UNAVAILABLE(macCatalyst) API_UNAVAILABLE(watchos, tvos);
/// The formatting panel is about to go.
- (void)textView:(UITextView *)textView willEndFormattingWithViewController:(UITextFormattingViewController *)viewController API_AVAILABLE(ios(18.0), visionos(26.0)) API_UNAVAILABLE(macCatalyst) API_UNAVAILABLE(watchos, tvos);
/// The formatting panel went.
- (void)textView:(UITextView *)textView didEndFormattingWithViewController:(UITextFormattingViewController *)viewController API_AVAILABLE(ios(18.0), visionos(26.0)) API_UNAVAILABLE(macCatalyst) API_UNAVAILABLE(watchos, tvos);
/// A suggestion was picked to be inserted.
- (void)textView:(UITextView *)textView insertInputSuggestion:(UIInputSuggestion *)inputSuggestion NS_SWIFT_NAME(textView(_:insertInputSuggestion:)) API_AVAILABLE(ios(18.4)) API_UNAVAILABLE(tvos, watchos, visionos, macCatalyst);
@end

/// A scrolling view of editable text of many lines, laid out by TextKit.
API_AVAILABLE(ios(2.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UITextView : UIScrollView <UITextInput>

/// The text; setting nil empties it.
@property (null_resettable, nonatomic, copy) NSString *text;
/// The text's font; nil uses the system font at 12 points.
@property (nullable, nonatomic, strong) UIFont *font;
/// The text's color; nil draws black.
@property (nullable, nonatomic, strong) UIColor *textColor;
/// How the text lines up across the view.
@property (nonatomic) NSTextAlignment textAlignment;
/// The selection as a range of characters.
@property (nonatomic) NSRange selectedRange API_DEPRECATED_WITH_REPLACEMENT("selectedRanges", ios(2.0, API_TO_BE_DEPRECATED));
/// The selection as ranges of characters; always at least one.
@property (nonatomic, copy, nonnull) NSArray<NSValue *> *selectedRanges API_AVAILABLE(ios(26.0), tvos(26.0), visionos(26.0), watchos(26.0)) NS_REFINED_FOR_SWIFT;
/// Whether the text can be changed.
@property (nonatomic, getter=isEditable) BOOL editable API_UNAVAILABLE(tvos);
/// Whether the text can be selected.
@property (nonatomic, getter=isSelectable) BOOL selectable API_AVAILABLE(ios(7.0));
/// Whether styling the text while editing is allowed.
@property (nonatomic) BOOL allowsEditingTextAttributes API_AVAILABLE(ios(6.0));
/// The text with its attributes; setting nil empties it.
@property (null_resettable, copy) NSAttributedString *attributedText API_AVAILABLE(ios(6.0));
/// The attributes typed text takes; reset when the selection changes.
@property (nonatomic, copy) NSDictionary<NSAttributedStringKey, id> *typingAttributes API_AVAILABLE(ios(6.0));
/// Scrolls so the characters of a range are on screen.
- (void)scrollRangeToVisible:(NSRange)range;
/// A view shown in place of the keyboard while the text is edited.
@property (nullable, readwrite, strong) UIView *inputView;
/// A view shown above the keyboard while the text is edited.
@property (nullable, readwrite, strong) UIView *inputAccessoryView API_UNAVAILABLE(visionos);
/// Whether typing replaces the whole text.
@property (nonatomic) BOOL clearsOnInsertion API_AVAILABLE(ios(6.0));
/// Makes a text view laying its text out in a container, or in a new one when nil.
- (instancetype)initWithFrame:(CGRect)frame textContainer:(nullable NSTextContainer *)textContainer API_AVAILABLE(ios(7.0)) NS_DESIGNATED_INITIALIZER;
/// Reads a text view from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// The container the text is laid out in.
@property (nonatomic, readonly) NSTextContainer *textContainer API_AVAILABLE(ios(7.0));
/// Space between the content's edges and the container.
@property (nonatomic, assign) UIEdgeInsets textContainerInset API_AVAILABLE(ios(7.0));
/// TextKit 2's layout manager, or nil once TextKit 1's is in use.
@property (nonatomic, nullable, readonly) NSTextLayoutManager *textLayoutManager API_AVAILABLE(ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
/// TextKit 1's layout manager; asking for it leaves TextKit 2 behind.
@property (nonatomic, readonly) NSLayoutManager *layoutManager API_AVAILABLE(ios(7.0));
/// The text, as storage that tells the layout when it changes.
@property (nonatomic, readonly, strong) NSTextStorage *textStorage API_AVAILABLE(ios(7.0));
/// The attributes links are drawn with.
@property (null_resettable, nonatomic, copy) NSDictionary<NSAttributedStringKey, id> *linkTextAttributes API_AVAILABLE(ios(7.0));
/// Whether text is drawn at the standard text scale.
@property (nonatomic) BOOL usesStandardTextScaling API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// The frame drawn around the view.
@property (nonatomic) UITextViewBorderStyle borderStyle API_AVAILABLE(ios(17.0), visionos(1.0)) API_UNAVAILABLE(watchos);

@end

/// The delegate, kept as the scroll view's delegate; implemented in Objective-C.
@interface UITextView (UITextViewDelegateProperty)
/// The delegate, which is not retained.
@property (nullable, nonatomic, weak) id<UITextViewDelegate> delegate API_AVAILABLE(ios(2.0));
@end

/// The factory of text views, implemented in Objective-C.
@interface UITextView (UITextViewFactories)
/// Makes a text view that starts with TextKit 2's layout manager, or with TextKit 1's.
+ (instancetype)textViewUsingTextLayoutManager:(BOOL)usingTextLayoutManager API_AVAILABLE(ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
@end

NS_ASSUME_NONNULL_END
