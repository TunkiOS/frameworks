#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIResponder.h>
#import <UIKit/NSParagraphStyle.h>
#import <UIKit/UITextInputTraits.h>

NS_ASSUME_NONNULL_BEGIN

@class UITextPosition, UITextRange, UITextSelectionRect, UITextPlaceholder, UIDictationPhrase, UIView, UIMenu, UIMenuElement;
@class NSAdaptiveImageGlyph, UIConversationContext, UIInputSuggestion;
@protocol UITextInputTokenizer, UITextInputDelegate, UIEditMenuInteractionAnimating;

/// Which way through the stored text: toward its end or its start.
typedef NS_ENUM(NSInteger, UITextStorageDirection) {
    /// Toward the end.
    UITextStorageDirectionForward = 0,
    /// Toward the start.
    UITextStorageDirectionBackward,
};

/// Which way on screen.
typedef NS_ENUM(NSInteger, UITextLayoutDirection) {
    /// To the right.
    UITextLayoutDirectionRight = 2,
    /// To the left.
    UITextLayoutDirectionLeft,
    /// Up.
    UITextLayoutDirectionUp,
    /// Down.
    UITextLayoutDirectionDown,
};

/// A direction, either a storage direction or a layout direction.
typedef NSInteger UITextDirection NS_TYPED_ENUM;

/// The sizes of text units a tokenizer knows.
typedef NS_ENUM(NSInteger, UITextGranularity) {
    /// One composed character.
    UITextGranularityCharacter,
    /// A word.
    UITextGranularityWord,
    /// A sentence.
    UITextGranularitySentence,
    /// A paragraph.
    UITextGranularityParagraph,
    /// A line as laid out.
    UITextGranularityLine,
    /// The whole text.
    UITextGranularityDocument,
};

/// How sure the input method is of a text it inserts.
typedef NS_ENUM(NSInteger, UITextAlternativeStyle) {
    /// Sure enough to show it plainly.
    UITextAlternativeStyleNone,
    /// Unsure, so it may be marked for review.
    UITextAlternativeStyleLowConfidence,
};

/// Text that can take typed characters and delete them.
NS_SWIFT_UI_ACTOR
@protocol UIKeyInput <UITextInputTraits>
/// Whether there is any text.
@property (nonatomic, readonly) BOOL hasText;
/// Puts typed text in place of the selection.
- (void)insertText:(NSString *)text;
/// Deletes the selection or the character before the insertion point.
- (void)deleteBackward;
@end

/// Text an input method can edit through positions, ranges, a selection and marked text, and ask about its layout.
NS_SWIFT_UI_ACTOR
@protocol UITextInput <UIKeyInput>
@required
/// The text of a range.
- (nullable NSString *)textInRange:(UITextRange *)range;
/// Replaces the text of a range.
- (void)replaceRange:(UITextRange *)range withText:(NSString *)text;
/// The selection, empty for an insertion point, or nil for none.
@property (nullable, readwrite, copy) UITextRange *selectedTextRange;
/// The text being composed, or nil.
@property (nullable, nonatomic, readonly) UITextRange *markedTextRange;
/// The attributes marked text is drawn with.
@property (nullable, nonatomic, copy) NSDictionary<NSAttributedStringKey, id> *markedTextStyle;
/// Puts text being composed in place of the marked text or the selection, selecting a range within it.
- (void)setMarkedText:(nullable NSString *)markedText selectedRange:(NSRange)selectedRange;
/// Keeps the marked text as ordinary text.
- (void)unmarkText;
/// The position before the first character.
@property (nonatomic, readonly) UITextPosition *beginningOfDocument;
/// The position after the last character.
@property (nonatomic, readonly) UITextPosition *endOfDocument;
/// The range between two positions.
- (nullable UITextRange *)textRangeFromPosition:(UITextPosition *)fromPosition toPosition:(UITextPosition *)toPosition;
/// A position some characters away, or nil outside the text.
- (nullable UITextPosition *)positionFromPosition:(UITextPosition *)position offset:(NSInteger)offset;
/// A position some steps away on screen, or nil outside the text.
- (nullable UITextPosition *)positionFromPosition:(UITextPosition *)position inDirection:(UITextLayoutDirection)direction offset:(NSInteger)offset;
/// Orders two positions.
- (NSComparisonResult)comparePosition:(UITextPosition *)position toPosition:(UITextPosition *)other;
/// How many characters lie from one position to another, negative going back.
- (NSInteger)offsetFromPosition:(UITextPosition *)from toPosition:(UITextPosition *)toPosition;
/// What the system tells of changes to the text and selection.
@property (nullable, nonatomic, weak) id <UITextInputDelegate> inputDelegate;
/// What finds words, sentences and other units in the text.
@property (nonatomic, readonly) id <UITextInputTokenizer> tokenizer;
/// The end of a range that lies farthest in a direction.
- (nullable UITextPosition *)positionWithinRange:(UITextRange *)range farthestInDirection:(UITextLayoutDirection)direction;
/// The range of the character next to a position in a direction.
- (nullable UITextRange *)characterRangeByExtendingPosition:(UITextPosition *)position inDirection:(UITextLayoutDirection)direction;
/// The writing direction at a position.
- (NSWritingDirection)baseWritingDirectionForPosition:(UITextPosition *)position inDirection:(UITextStorageDirection)direction;
/// Sets the writing direction of a range.
- (void)setBaseWritingDirection:(NSWritingDirection)writingDirection forRange:(UITextRange *)range;
/// The rectangle of the first line of a range.
- (CGRect)firstRectForRange:(UITextRange *)range;
/// The rectangle of the insertion point at a position.
- (CGRect)caretRectForPosition:(UITextPosition *)position;
/// The rectangles that cover a range.
- (NSArray<UITextSelectionRect *> *)selectionRectsForRange:(UITextRange *)range API_AVAILABLE(ios(6.0));
/// The position nearest a point.
- (nullable UITextPosition *)closestPositionToPoint:(CGPoint)point;
/// The position within a range nearest a point.
- (nullable UITextPosition *)closestPositionToPoint:(CGPoint)point withinRange:(UITextRange *)range;
/// The range of the character at a point.
- (nullable UITextRange *)characterRangeAtPoint:(CGPoint)point;

@optional
/// Whether a range may be replaced with a text.
- (BOOL)shouldChangeTextInRange:(UITextRange *)range replacementText:(NSString *)text API_AVAILABLE(ios(6.0));
/// The attributes of the text at a position.
- (nullable NSDictionary<NSAttributedStringKey, id> *)textStylingAtPosition:(UITextPosition *)position inDirection:(UITextStorageDirection)direction;
/// The position at a character offset within a range.
- (nullable UITextPosition *)positionWithinRange:(UITextRange *)range atCharacterOffset:(NSInteger)offset;
/// The character offset of a position within a range.
- (NSInteger)characterOffsetOfPosition:(UITextPosition *)position withinRange:(UITextRange *)range;
/// The view whose coordinates the geometry is in.
@property (nonatomic, readonly) __kindof UIView *textInputView;
/// Which side of a line break an insertion point belongs to.
@property (nonatomic) UITextStorageDirection selectionAffinity;
/// Inserts dictated phrases with their alternatives.
- (void)insertDictationResult:(NSArray<UIDictationPhrase *> *)dictationResult;
/// Dictation has stopped listening.
- (void)dictationRecordingDidEnd;
/// Dictation could not make out the speech.
- (void)dictationRecognitionFailed;
/// A placeholder for dictation results still to come.
@property (nonatomic, readonly) id insertDictationResultPlaceholder;
/// Where a dictation placeholder is.
- (CGRect)frameForDictationResultPlaceholder:(id)placeholder;
/// Takes a dictation placeholder away.
- (void)removeDictationResultPlaceholder:(id)placeholder willInsertResult:(BOOL)willInsertResult;
/// Inserts text with other readings of it.
- (void)insertText:(NSString *)text alternatives:(NSArray<NSString *> *)alternatives style:(UITextAlternativeStyle)style;
/// Puts attributed text being composed in place of the marked text or the selection.
- (void)setAttributedMarkedText:(nullable NSAttributedString *)markedText selectedRange:(NSRange)selectedRange;
/// Inserts a placeholder of a size.
- (UITextPlaceholder *)insertTextPlaceholderWithSize:(CGSize)size;
/// Takes a placeholder away.
- (void)removeTextPlaceholder:(UITextPlaceholder *)textPlaceholder;
/// A floating cursor starts at a point.
- (void)beginFloatingCursorAtPoint:(CGPoint)point API_AVAILABLE(ios(9.0));
/// The floating cursor moves to a point.
- (void)updateFloatingCursorAtPoint:(CGPoint)point API_AVAILABLE(ios(9.0));
/// The floating cursor ends.
- (void)endFloatingCursor API_AVAILABLE(ios(9.0));
/// The transform of the insertion point at a position.
- (CGAffineTransform)caretTransformForPosition:(UITextPosition *)position API_AVAILABLE(ios(17.4)) API_UNAVAILABLE(watchos);
/// The edit menu to show for a range, or nil for the system's.
- (nullable UIMenu *)editMenuForTextRange:(UITextRange *)textRange suggestedActions:(NSArray<UIMenuElement *> *)suggestedActions API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos);
/// The edit menu is about to show.
- (void)willPresentEditMenuWithAnimator:(id<UIEditMenuInteractionAnimating>)animator NS_SWIFT_NAME(willPresentEditMenu(animator:)) API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(watchos);
/// The edit menu is about to go.
- (void)willDismissEditMenuWithAnimator:(id<UIEditMenuInteractionAnimating>)animator NS_SWIFT_NAME(willDismissEditMenu(animator:)) API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(watchos);
/// Whether adaptive image glyphs may be inserted.
@property (nonatomic) BOOL supportsAdaptiveImageGlyph API_AVAILABLE(ios(18.0),tvos(18.0),watchos(11.0),visionos(2.0));
/// Inserts an adaptive image glyph in place of a range.
- (void)insertAdaptiveImageGlyph:(NSAdaptiveImageGlyph *)adaptiveImageGlyph replacementRange:(UITextRange *)replacementRange API_AVAILABLE(ios(18.0),tvos(18.0),watchos(11.0),visionos(2.0));
/// Whether the text can be edited.
@property (nonatomic, readonly, getter=isEditable) BOOL editable API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos);
/// Inserts attributed text in place of the selection.
- (void)insertAttributedText:(NSAttributedString *)string API_AVAILABLE(ios(12.0), tvos(12.0), watchos(5.0), macos(10.14), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The attributed text of a range.
- (NSAttributedString *)attributedTextInRange:(UITextRange *)range API_AVAILABLE(ios(12.0), tvos(12.0), macos(10.14), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Replaces a range with attributed text.
- (void)replaceRange:(UITextRange *)range withAttributedText:(NSAttributedString *)attributedText API_AVAILABLE(ios(13.0), tvos(13.0), macos(10.15), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The writing tools are about to show.
- (void)willPresentWritingTools API_AVAILABLE(ios(18.0), visionos(2.4)) API_UNAVAILABLE(tvos, watchos);
/// The writing tools have gone.
- (void)didDismissWritingTools API_AVAILABLE(ios(18.0), visionos(2.4)) API_UNAVAILABLE(tvos, watchos);
/// Inserts a suggestion the keyboard offered.
- (void)insertInputSuggestion:(UIInputSuggestion *)inputSuggestion API_AVAILABLE(ios(18.4)) API_UNAVAILABLE(tvos, watchos, visionos, macCatalyst);
/// The part of the text input not covered by other views.
@property (nonatomic, readonly) CGRect unobscuredContentRect API_AVAILABLE(ios(26.4), tvos(26.4), visionos(26.4), watchos(26.4), macos(26.4));
@end

/// A place in a text. The class is abstract: a text input hands out its own kind.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(3.2)) API_UNAVAILABLE(watchos)
@interface UITextPosition : NSObject
@end

/// A part of a text between two positions. The class is abstract: a text input hands out its own kind.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(3.2)) API_UNAVAILABLE(watchos)
@interface UITextRange : NSObject
/// Whether the range covers nothing; the base class answers that it does.
@property (nonatomic, readonly, getter=isEmpty) BOOL empty;
/// Where the range starts; the base class has no positions.
@property (nonatomic, readonly) UITextPosition *start;
/// Where the range ends.
@property (nonatomic, readonly) UITextPosition *end;
@end

/// A rectangle of a selection, with what it holds of the selection.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(6.0)) API_UNAVAILABLE(watchos)
@interface UITextSelectionRect : NSObject
/// The rectangle.
@property (nonatomic, readonly) CGRect rect;
/// The direction of the text in it.
@property (nonatomic, readonly) NSWritingDirection writingDirection;
/// Whether it holds the start of the selection.
@property (nonatomic, readonly) BOOL containsStart;
/// Whether it holds the end of the selection.
@property (nonatomic, readonly) BOOL containsEnd;
/// Whether its text runs vertically.
@property (nonatomic, readonly) BOOL isVertical;
/// The transform of the rectangle.
@property (nonatomic, readonly) CGAffineTransform transform API_AVAILABLE(ios(17.4)) API_UNAVAILABLE(watchos);
@end

/// What a text input tells the system when its text or selection changes.
NS_SWIFT_UI_ACTOR
@protocol UITextInputDelegate <NSObject>
/// The selection is about to change.
- (void)selectionWillChange:(nullable id <UITextInput>)textInput;
/// The selection has changed.
- (void)selectionDidChange:(nullable id <UITextInput>)textInput;
/// The text is about to change.
- (void)textWillChange:(nullable id <UITextInput>)textInput;
/// The text has changed.
- (void)textDidChange:(nullable id <UITextInput>)textInput;
/// The conversation the text replies in has changed.
- (void)conversationContext:(nullable UIConversationContext *)context didChange:(nullable id <UITextInput>)textInput API_AVAILABLE(ios(18.4)) API_UNAVAILABLE(tvos, watchos, visionos, macCatalyst);
@end

/// Finds the boundaries of characters, words, sentences, paragraphs, lines and the document in a text.
NS_SWIFT_UI_ACTOR
@protocol UITextInputTokenizer <NSObject>
@required
/// The unit of a granularity a position is inside, going a direction, or nil.
- (nullable UITextRange *)rangeEnclosingPosition:(UITextPosition *)position withGranularity:(UITextGranularity)granularity inDirection:(UITextDirection)direction;
/// Whether a position is at a boundary of a unit going a direction.
- (BOOL)isPosition:(UITextPosition *)position atBoundary:(UITextGranularity)granularity inDirection:(UITextDirection)direction;
/// The next boundary of a unit going a direction, or nil.
- (nullable UITextPosition *)positionFromPosition:(UITextPosition *)position toBoundary:(UITextGranularity)granularity inDirection:(UITextDirection)direction;
/// Whether a position is inside a unit going a direction.
- (BOOL)isPosition:(UITextPosition *)position withinTextUnit:(UITextGranularity)granularity inDirection:(UITextDirection)direction;
@end

/// A tokenizer for any text input, working from its text alone. Lines are taken to be paragraphs: there is no layout
/// to break them.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(3.2)) API_UNAVAILABLE(watchos)
@interface UITextInputStringTokenizer : NSObject <UITextInputTokenizer>
/// A tokenizer of a text input's text.
- (instancetype)initWithTextInput:(UIResponder <UITextInput> *)textInput;
@end

/// The old name of a writing direction.
typedef NSWritingDirection UITextWritingDirection API_DEPRECATED_WITH_REPLACEMENT("NSWritingDirection", ios(3.2, 13.0), tvos(9.0, 13.0)) API_UNAVAILABLE(visionos, watchos);

/// The older name of the direction the text's language gives.
static const UITextWritingDirection UITextWritingDirectionNatural API_DEPRECATED_WITH_REPLACEMENT("NSWritingDirectionNatural", ios(3.2, 13.0), tvos(9.0, 13.0)) API_UNAVAILABLE(visionos, watchos) = NSWritingDirectionNatural;
/// The older name of left-to-right.
static const UITextWritingDirection UITextWritingDirectionLeftToRight API_DEPRECATED_WITH_REPLACEMENT("NSWritingDirectionLeftToRight", ios(3.2, 13.0), tvos(9.0, 13.0)) API_UNAVAILABLE(visionos, watchos) = NSWritingDirectionLeftToRight;
/// The older name of right-to-left.
static const UITextWritingDirection UITextWritingDirectionRightToLeft API_DEPRECATED_WITH_REPLACEMENT("NSWritingDirectionRightToLeft", ios(3.2, 13.0), tvos(9.0, 13.0)) API_UNAVAILABLE(visionos, watchos) = NSWritingDirectionRightToLeft;

NS_ASSUME_NONNULL_END
