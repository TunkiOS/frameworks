#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSText.h>
#import <AppKit/NSView.h>
#import <AppKit/NSTextStorage.h>
#import <AppKit/NSTextContainer.h>
#import <AppKit/NSLayoutManager.h>
#import <AppKit/NSPasteboard.h>

NS_ASSUME_NONNULL_BEGIN

@class NSScrollView;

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
/// A text view with an empty frame.
- (instancetype)init;
/// The characters.
@property (copy) NSString *string;
/// Replaces the characters of the range.
- (void)replaceCharactersInRange:(NSRange)range withString:(NSString *)string;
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
@property (copy, nullable) NSColor *backgroundColor API_UNAVAILABLE(macCatalyst);
/// Whether a ruler shows. Never here.
@property (readonly, getter=isRulerVisible) BOOL rulerVisible NS_SWIFT_NAME(isRulerVisible);
/// The selected range; its length is zero for an insertion point.
@property NSRange selectedRange;
/// Scrolls the range into view.
- (void)scrollRangeToVisible:(NSRange)range;
/// The font of the text, or of the first character.
@property (strong, nullable) NSFont *font;
/// The color of the text, or of the first character.
@property (copy, nullable) NSColor *textColor API_UNAVAILABLE(macCatalyst);
/// How lines sit between the edges.
@property NSTextAlignment alignment;
/// The direction of text.
@property NSWritingDirection baseWritingDirection;
/// Gives the characters of the range a color.
- (void)setTextColor:(nullable NSColor *)color range:(NSRange)range API_UNAVAILABLE(macCatalyst);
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
/// Replaces the selection with the text on the general pasteboard.
- (void)paste:(nullable id)sender;
/// Aligns the text to the left.
- (void)alignLeft:(nullable id)sender;
/// Aligns the text to the right.
- (void)alignRight:(nullable id)sender;
/// Centers the text.
- (void)alignCenter:(nullable id)sender;
/// Converts the font with the font manager that sent the message.
- (void)changeFont:(nullable id)sender;

@end

/// References the system declares as not retained (assign, unsafe_unretained or weak). Here each
/// reads nil once its object is gone, where an assign reference of the system would dangle.
@interface NSText (UnretainedReferences)

/// The delegate, not retained.
@property (nullable, assign) id<NSTextDelegate> delegate;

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
/// first responder: keys reach it through its input context as text or
/// commands, the movement and deletion commands, the mouse and the pasteboard
/// change the text and the selection, changes can be undone, and the
/// delegate and the notification center hear of it. Its height follows its
/// text when it resizes vertically, as it does in a scroll view. As a field
/// editor it ends editing on return and tab instead of typing them.
NS_SWIFT_UI_ACTOR
@interface NSTextView : NSText

/// Makes a text view with a container; the container's layout manager and text storage are the view's.
- (instancetype)initWithFrame:(NSRect)frameRect textContainer:(nullable NSTextContainer *)container NS_DESIGNATED_INITIALIZER;
- (instancetype)initWithFrame:(NSRect)frameRect;
- (nullable instancetype)initWithCoder:(NSCoder *)coder;
/// Gives the view another container, with its layout manager and text storage.
- (void)replaceTextContainer:(NSTextContainer *)newContainer;
/// The space kept around the container.
@property NSSize textContainerInset;
/// Where the container's top left is in the view.
@property (readonly) NSPoint textContainerOrigin;
/// Types over the range, or the selection when the range's location is NSNotFound.
- (void)insertText:(id)string replacementRange:(NSRange)replacementRange;
/// Whether the text may change in the range to the string; the delegate is asked.
- (BOOL)shouldChangeTextInRange:(NSRange)affectedCharRange replacementString:(nullable NSString *)replacementString;
/// Tells the delegate and observers the text changed.
- (void)didChangeText;
/// The selected ranges, sorted, those that touch joined; the first is the selected range.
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
@property (copy) NSColor *insertionPointColor API_UNAVAILABLE(macCatalyst);
/// The paragraph style new paragraphs get.
@property (copy, nullable) NSParagraphStyle *defaultParagraphStyle;
/// Whether changes register undo actions with the undo manager.
@property BOOL allowsUndo;
/// Whether a ruler may show.
@property BOOL usesRuler;
/// Whether the ruler shows; only when the view uses the ruler. The state is kept; there is no ruler view.
@property (getter=isRulerVisible) BOOL rulerVisible NS_SWIFT_NAME(isRulerVisible);
/// Whether the inspector bar shows. Kept.
@property BOOL usesInspectorBar;
/// Whether the text is checked as it is typed. Kept.
@property (getter=isContinuousSpellCheckingEnabled) BOOL continuousSpellCheckingEnabled NS_SWIFT_NAME(isContinuousSpellCheckingEnabled);
/// Whether grammar is checked. Kept.
@property (getter=isGrammarCheckingEnabled) BOOL grammarCheckingEnabled NS_SWIFT_NAME(isGrammarCheckingEnabled);
/// Whether hyphens are replaced as typed. Kept.
@property (getter=isAutomaticDashSubstitutionEnabled) BOOL automaticDashSubstitutionEnabled NS_SWIFT_NAME(isAutomaticDashSubstitutionEnabled);
/// Whether text replacements are made as typed. Kept.
@property (getter=isAutomaticTextReplacementEnabled) BOOL automaticTextReplacementEnabled NS_SWIFT_NAME(isAutomaticTextReplacementEnabled);
/// Whether spelling is corrected as typed. Kept.
@property (getter=isAutomaticSpellingCorrectionEnabled) BOOL automaticSpellingCorrectionEnabled NS_SWIFT_NAME(isAutomaticSpellingCorrectionEnabled);
/// Whether links are detected as typed. Kept.
@property (getter=isAutomaticLinkDetectionEnabled) BOOL automaticLinkDetectionEnabled NS_SWIFT_NAME(isAutomaticLinkDetectionEnabled);
/// Whether data is detected as typed. Kept.
@property (getter=isAutomaticDataDetectionEnabled) BOOL automaticDataDetectionEnabled NS_SWIFT_NAME(isAutomaticDataDetectionEnabled);
/// Whether spaces are adjusted around pasted and deleted words. Kept.
@property BOOL smartInsertDeleteEnabled;
/// Whether links show their address as a tool tip. Kept.
@property BOOL displaysLinkToolTips;
/// Whether glyph information is accepted in marked text. Kept.
@property BOOL acceptsGlyphInfo;
/// Whether images in the text can be edited. Kept.
@property BOOL allowsImageEditing;
/// Whether the find bar is used. Kept.
@property BOOL usesFindBar;
/// Whether the find panel is used. Kept.
@property BOOL usesFindPanel;
/// Whether searching happens as the search text is typed. Kept.
@property (getter=isIncrementalSearchingEnabled) BOOL incrementalSearchingEnabled NS_SWIFT_NAME(isIncrementalSearchingEnabled);
/// The kinds of checking done as text is typed. Kept.
@property NSTextCheckingTypes enabledTextCheckingTypes;
/// The unit a mouse selection extends by.
@property NSSelectionGranularity selectionGranularity;
/// The tag of the view's document in the shared spell checker.
@property (readonly) NSInteger spellCheckerDocumentTag;
- (void)toggleContinuousSpellChecking:(nullable id)sender;
- (void)toggleGrammarChecking:(nullable id)sender;
- (void)toggleAutomaticQuoteSubstitution:(nullable id)sender;
- (void)toggleAutomaticDashSubstitution:(nullable id)sender;
- (void)toggleAutomaticTextReplacement:(nullable id)sender;
- (void)toggleAutomaticSpellingCorrection:(nullable id)sender;
- (void)toggleAutomaticLinkDetection:(nullable id)sender;
- (void)toggleAutomaticDataDetection:(nullable id)sender;
- (void)toggleSmartInsertDelete:(nullable id)sender;
/// Selects the next misspelled word after the selection, wrapping around.
- (void)checkSpelling:(nullable id)sender;
/// Ignores the selected word in this view's document.
- (void)ignoreSpelling:(nullable id)sender;
/// The look of marked text.
@property (copy, nullable) NSDictionary<NSAttributedStringKey, id> *markedTextAttributes;

/// Asks about changing each range to its string.
- (BOOL)shouldChangeTextInRanges:(NSArray<NSValue *> *)affectedRanges replacementStrings:(nullable NSArray<NSString *> *)replacementStrings;
/// The ranges typing would change, or nil when the view is not editable.
@property (readonly, copy, nullable) NSArray<NSValue *> *rangesForUserTextChange;
/// The ranges a font or color change applies to.
@property (readonly, copy, nullable) NSArray<NSValue *> *rangesForUserCharacterAttributeChange;
/// The paragraphs a paragraph style change applies to.
@property (readonly, copy, nullable) NSArray<NSValue *> *rangesForUserParagraphAttributeChange;
/// The first range typing would change.
@property (readonly) NSRange rangeForUserTextChange;
/// The first range a font or color change applies to.
@property (readonly) NSRange rangeForUserCharacterAttributeChange;
/// The first paragraph range a paragraph change applies to.
@property (readonly) NSRange rangeForUserParagraphAttributeChange;
/// Ends the gathering of typing into one undo action.
- (void)breakUndoCoalescing;
/// Whether typing is being gathered into one undo action.
@property (readonly, getter=isCoalescingUndo) BOOL coalescingUndo NS_SWIFT_NAME(isCoalescingUndo);
/// The range a selection of the proposed range covers at a granularity.
- (NSRange)selectionRangeForProposedRange:(NSRange)proposedCharRange granularity:(NSSelectionGranularity)granularity;
/// Follows a link: the delegate is told.
- (void)clickedOnLink:(id)link atIndex:(NSUInteger)charIndex;
/// Whether the insertion point is drawn.
@property (readonly) BOOL shouldDrawInsertionPoint;
/// Draws the insertion point.
- (void)drawInsertionPointInRect:(NSRect)rect color:(NSColor *)color turnedOn:(BOOL)flag API_UNAVAILABLE(macCatalyst);
/// Draws the background.
- (void)drawViewBackgroundInRect:(NSRect)rect;
/// Shows or hides the ruler.
- (void)toggleRuler:(nullable id)sender;
/// Brings the ruler up to date.
- (void)updateRuler;
/// Tells the font manager the font of the selection.
- (void)updateFontPanel;

/// Runs a command; the delegate may take it first.
- (void)doCommandBySelector:(SEL)selector;
/// Puts composed text over the marked text or the selection.
- (void)setMarkedText:(id)string selectedRange:(NSRange)selectedRange replacementRange:(NSRange)replacementRange;
/// Keeps the composed text and ends composing.
- (void)unmarkText;
/// The range of the composed text, or an empty range at the selection.
- (NSRange)markedRange;
/// Whether text is being composed.
- (BOOL)hasMarkedText;
/// The text of the range, as much as there is.
- (nullable NSAttributedString *)attributedSubstringForProposedRange:(NSRange)range actualRange:(nullable NSRangePointer)actualRange;
/// The attributes marked text may have.
- (NSArray<NSAttributedStringKey> *)validAttributesForMarkedText;
/// The screen rectangle of the first line of the range.
- (NSRect)firstRectForCharacterRange:(NSRange)range actualRange:(nullable NSRangePointer)actualRange;
/// The character at a point on the screen, or NSNotFound.
- (NSUInteger)characterIndexForPoint:(NSPoint)point;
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
- (void)pageUpAndModifySelection:(nullable id)sender;
- (void)pageDownAndModifySelection:(nullable id)sender;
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
- (void)moveToBeginningOfParagraphAndModifySelection:(nullable id)sender;
- (void)moveToEndOfParagraphAndModifySelection:(nullable id)sender;
- (void)deleteToEndOfParagraph:(nullable id)sender;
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


/// Which way lines run: horizontal unless set; text is laid out horizontally here either way.
@property (readonly) NSTextLayoutOrientation layoutOrientation;
/// Sets which way lines run, and redraws.
- (void)setLayoutOrientation:(NSTextLayoutOrientation)orientation;
/// Whether colors are changed to suit a dark appearance; no by default.
@property BOOL usesAdaptiveColorMappingForDarkAppearance;
/// The pasteboard types the view reads when pasting: plain text.
@property (readonly, copy) NSArray<NSPasteboardType> *readablePasteboardTypes;
/// A scroll view holding a text view that resizes with it and scrolls vertically.
+ (NSScrollView *)scrollableTextView;
@end

/// The settings of a text that a text view declares again with its own types.
/// They are the text's: NSText keeps and answers them, and a text view's
/// selection is its own.
@interface NSTextView (NSTextViewTextSettings)
/// The delegate, which hears of edits and selection changes.
@property (weak, nullable) id<NSTextViewDelegate> delegate;
/// Whether the user may change the text.
@property (getter=isEditable) BOOL editable;
/// Whether the user may select the text.
@property (getter=isSelectable) BOOL selectable;
/// Whether the text may have more than one font and color; turning it off turns off pictures too.
@property (getter=isRichText) BOOL richText;
/// Whether pictures may be put in the text; turning it on makes the text rich.
@property BOOL importsGraphics;
/// Whether the background is filled.
@property BOOL drawsBackground;
/// The background color.
@property (copy) NSColor *backgroundColor;
/// Whether the view is the editor of a field.
@property (getter=isFieldEditor) BOOL fieldEditor;
/// Whether the font panel changes the font here.
@property BOOL usesFontPanel;
/// Selects the range, clamped to the text, as the only selection.
- (void)setSelectedRange:(NSRange)charRange;
@end

/// References the system declares as not retained (assign, unsafe_unretained or weak). Here each
/// reads nil once its object is gone, where an assign reference of the system would dangle.
@interface NSTextView (UnretainedReferences)

/// The container the text flows into.
@property (nullable, assign) NSTextContainer *textContainer;
/// The layout manager of the container.
@property (nullable, readonly, assign) NSLayoutManager *layoutManager;
/// The text of the layout manager.
@property (nullable, readonly, assign) NSTextStorage *textStorage;
/// The TextKit 2 layout manager of the container, if it has one.
@property (nullable, readonly, weak) NSTextLayoutManager *textLayoutManager;
/// The content storage of that layout manager, if it has one.
@property (nullable, readonly, weak) NSTextContentStorage *textContentStorage;

@end

NS_ASSUME_NONNULL_END
