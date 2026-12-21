#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSText.h>
#import <AppKit/NSView.h>
#import <AppKit/NSTextStorage.h>
#import <AppKit/NSTextContainer.h>
#import <AppKit/NSLayoutManager.h>

NS_ASSUME_NONNULL_BEGIN

@protocol NSTextViewDelegate;

@protocol NSTextDelegate;

/// A view that shows and edits a run of text. This class holds the settings
/// (editable, selectable, rich, fonts, colors, size limits) and a plain
/// string; `NSTextView` keeps attributed text in a text storage instead. A
/// view of either kind is flipped, and takes the keyboard focus.
NS_SWIFT_UI_ACTOR
@interface NSText : NSView

- (instancetype)initWithFrame:(NSRect)frameRect NS_DESIGNATED_INITIALIZER;
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// The characters.
@property (copy) NSString *string;
/// Replaces the characters of the range.
- (void)replaceCharactersInRange:(NSRange)range withString:(NSString *)string;
/// The delegate, not retained.
@property (weak, nullable) id<NSTextDelegate> delegate;
/// Whether the user may change the text.
@property (getter=isEditable) BOOL editable NS_SWIFT_NAME(isEditable);
/// Whether the user may select the text.
@property (getter=isSelectable) BOOL selectable NS_SWIFT_NAME(isSelectable);
/// Whether the text may have more than one font and color.
@property (getter=isRichText) BOOL richText NS_SWIFT_NAME(isRichText);
/// Whether pictures may be put in the text. Kept.
@property BOOL importsGraphics;
/// Whether the view is the editor of a field.
@property (getter=isFieldEditor) BOOL fieldEditor NS_SWIFT_NAME(isFieldEditor);
/// Whether the font panel changes the font here. Kept.
@property BOOL usesFontPanel;
/// Whether the background is filled.
@property BOOL drawsBackground;
/// The background color.
@property (copy, nullable) NSColor *backgroundColor;
/// Whether a ruler shows. Never here.
@property (readonly, getter=isRulerVisible) BOOL rulerVisible NS_SWIFT_NAME(isRulerVisible);
/// The selected range; its length is zero for an insertion point.
@property NSRange selectedRange;
/// Scrolls the range into view.
- (void)scrollRangeToVisible:(NSRange)range;
/// The font of the text, or of the first character.
@property (strong, nullable) NSFont *font;
/// The color of the text, or of the first character.
@property (copy, nullable) NSColor *textColor;
/// How lines sit between the edges.
@property NSTextAlignment alignment;
/// The direction of text.
@property NSWritingDirection baseWritingDirection;
/// Gives the characters of the range a color.
- (void)setTextColor:(nullable NSColor *)color range:(NSRange)range;
/// Gives the characters of the range a font.
- (void)setFont:(NSFont *)font range:(NSRange)range;
/// The largest size the view takes when it resizes itself to its text.
@property NSSize maxSize;
/// The smallest size the view takes when it resizes itself to its text.
@property NSSize minSize;
/// Whether the view may become wider than its text needs.
@property (getter=isHorizontallyResizable) BOOL horizontallyResizable NS_SWIFT_NAME(isHorizontallyResizable);
/// Whether the view's height follows its text.
@property (getter=isVerticallyResizable) BOOL verticallyResizable NS_SWIFT_NAME(isVerticallyResizable);
/// Resizes the view to its text within the size limits.
- (void)sizeToFit;
/// Puts the selected text on the general pasteboard.
- (void)copy:(nullable id)sender;
/// Copies the selected text and removes it.
- (void)cut:(nullable id)sender;
/// Removes the selected text.
- (void)delete:(nullable id)sender;
/// Removes the selected text.
/// Replaces the selection with the text on the general pasteboard.
- (void)paste:(nullable id)sender;
/// Aligns the text to the left.
- (void)alignLeft:(nullable id)sender;
/// Aligns the text to the right.
- (void)alignRight:(nullable id)sender;
/// Centers the text.
- (void)alignCenter:(nullable id)sender;

@end

/// What the delegate of a text view hears. Every method is optional.
@protocol NSTextDelegate <NSObject>
@optional
/// Whether editing may begin.
- (BOOL)textShouldBeginEditing:(NSText *)textObject;
/// Whether editing may end.
- (BOOL)textShouldEndEditing:(NSText *)textObject;
/// Editing began.
- (void)textDidBeginEditing:(NSNotification *)notification;
/// Editing ended.
- (void)textDidEndEditing:(NSNotification *)notification;
/// The text changed.
- (void)textDidChange:(NSNotification *)notification;
@end

/// A text view: attributed text in a text storage, laid out by a layout
/// manager in a text container and drawn from the top left. It edits as the
/// first responder: typing, the movement and deletion commands, the mouse and
/// the pasteboard change the text and the selection, and the delegate and
/// the notification center hear of it. Its height follows its text when it
/// resizes vertically, as it does in a scroll view.
NS_SWIFT_UI_ACTOR
@interface NSTextView : NSText

/// Makes a text view with a container; the container's layout manager and text storage are the view's.
- (instancetype)initWithFrame:(NSRect)frameRect textContainer:(nullable NSTextContainer *)container NS_DESIGNATED_INITIALIZER;
- (instancetype)initWithFrame:(NSRect)frameRect;
- (nullable instancetype)initWithCoder:(NSCoder *)coder;
/// The container the text flows into.
@property (strong, nullable) NSTextContainer *textContainer;
/// Gives the view another container, with its layout manager and text storage.
- (void)replaceTextContainer:(NSTextContainer *)newContainer;
/// The space kept around the container.
@property NSSize textContainerInset;
/// Where the container's top left is in the view.
@property (readonly) NSPoint textContainerOrigin;
/// The layout manager of the container.
@property (readonly, strong, nullable) NSLayoutManager *layoutManager;
/// The text of the layout manager.
@property (readonly, strong, nullable) NSTextStorage *textStorage;
/// Types over the range, or the selection when the range's location is NSNotFound.
- (void)insertText:(id)string replacementRange:(NSRange)replacementRange;
/// Whether the text may change in the range to the string; the delegate is asked.
- (BOOL)shouldChangeTextInRange:(NSRange)affectedCharRange replacementString:(nullable NSString *)replacementString;
/// Tells the delegate and observers the text changed.
- (void)didChangeText;
/// The selected ranges; this view has one.
@property (copy) NSArray<NSValue *> *selectedRanges;
/// Selects the ranges.
- (void)setSelectedRanges:(NSArray<NSValue *> *)ranges affinity:(NSSelectionAffinity)affinity stillSelecting:(BOOL)stillSelectingFlag;
/// Selects the range; `stillSelecting` is yes while the mouse is down.
- (void)setSelectedRange:(NSRange)charRange affinity:(NSSelectionAffinity)affinity stillSelecting:(BOOL)stillSelectingFlag;
/// Which side of a line break the insertion point is on. Always the downstream one.
@property (readonly) NSSelectionAffinity selectionAffinity;
/// The attributes of text typed at the insertion point.
@property (copy) NSDictionary<NSAttributedStringKey, id> *typingAttributes;
/// The colors of the selection: its text color and its background.
@property (copy) NSDictionary<NSAttributedStringKey, id> *selectedTextAttributes;
/// The look of links.
@property (copy, nullable) NSDictionary<NSAttributedStringKey, id> *linkTextAttributes;
/// The color of the insertion point.
@property (copy) NSColor *insertionPointColor;
/// The paragraph style new paragraphs get.
@property (copy, nullable) NSParagraphStyle *defaultParagraphStyle;
/// Whether editing registers undo actions. Kept.
@property BOOL allowsUndo;
/// Whether a ruler may show. Kept.
@property BOOL usesRuler;
/// Whether the text is checked as it is typed. Kept.
@property (getter=isContinuousSpellCheckingEnabled) BOOL continuousSpellCheckingEnabled NS_SWIFT_NAME(isContinuousSpellCheckingEnabled);
/// Whether a change of the document background color is allowed. Kept.
@property BOOL allowsDocumentBackgroundColorChange;
/// Whether straight quotes are replaced as typed. Kept.
@property (getter=isAutomaticQuoteSubstitutionEnabled) BOOL automaticQuoteSubstitutionEnabled NS_SWIFT_NAME(isAutomaticQuoteSubstitutionEnabled);
/// The index of the insertion point nearest the point of the view.
- (NSUInteger)characterIndexForInsertionAtPoint:(NSPoint)point;
/// Aligns the range.
- (void)setAlignment:(NSTextAlignment)alignment range:(NSRange)range;


/// Editing and movement commands, as the responder chain sends them.
- (void)moveLeft:(nullable id)sender;
- (void)moveRight:(nullable id)sender;
- (void)moveBackward:(nullable id)sender;
- (void)moveForward:(nullable id)sender;
- (void)moveUp:(nullable id)sender;
- (void)moveDown:(nullable id)sender;
- (void)pageUp:(nullable id)sender;
- (void)pageDown:(nullable id)sender;
- (void)moveWordLeft:(nullable id)sender;
- (void)moveWordRight:(nullable id)sender;
- (void)moveWordBackward:(nullable id)sender;
- (void)moveWordForward:(nullable id)sender;
- (void)moveToLeftEndOfLine:(nullable id)sender;
- (void)moveToRightEndOfLine:(nullable id)sender;
- (void)moveToBeginningOfLine:(nullable id)sender;
- (void)moveToEndOfLine:(nullable id)sender;
- (void)moveToBeginningOfParagraph:(nullable id)sender;
- (void)moveToEndOfParagraph:(nullable id)sender;
- (void)moveToBeginningOfDocument:(nullable id)sender;
- (void)moveToEndOfDocument:(nullable id)sender;
- (void)moveLeftAndModifySelection:(nullable id)sender;
- (void)moveRightAndModifySelection:(nullable id)sender;
- (void)moveBackwardAndModifySelection:(nullable id)sender;
- (void)moveForwardAndModifySelection:(nullable id)sender;
- (void)moveUpAndModifySelection:(nullable id)sender;
- (void)moveDownAndModifySelection:(nullable id)sender;
- (void)moveWordLeftAndModifySelection:(nullable id)sender;
- (void)moveWordRightAndModifySelection:(nullable id)sender;
- (void)moveWordBackwardAndModifySelection:(nullable id)sender;
- (void)moveWordForwardAndModifySelection:(nullable id)sender;
- (void)moveToLeftEndOfLineAndModifySelection:(nullable id)sender;
- (void)moveToRightEndOfLineAndModifySelection:(nullable id)sender;
- (void)moveToBeginningOfLineAndModifySelection:(nullable id)sender;
- (void)moveToEndOfLineAndModifySelection:(nullable id)sender;
- (void)moveToBeginningOfDocumentAndModifySelection:(nullable id)sender;
- (void)moveToEndOfDocumentAndModifySelection:(nullable id)sender;
- (void)deleteBackward:(nullable id)sender;
- (void)deleteForward:(nullable id)sender;
- (void)deleteWordBackward:(nullable id)sender;
- (void)deleteWordForward:(nullable id)sender;
- (void)deleteToBeginningOfLine:(nullable id)sender;
- (void)deleteToEndOfLine:(nullable id)sender;
- (void)insertNewline:(nullable id)sender;
- (void)insertTab:(nullable id)sender;
- (void)insertBacktab:(nullable id)sender;
- (void)insertNewlineIgnoringFieldEditor:(nullable id)sender;
- (void)insertTabIgnoringFieldEditor:(nullable id)sender;
- (void)selectAll:(nullable id)sender;
- (void)insertText:(id)insertString;

@end

NS_ASSUME_NONNULL_END
