#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSText.h>
#import <AppKit/NSView.h>
#import <AppKit/NSTextStorage.h>
#import <AppKit/NSTextContainer.h>
#import <AppKit/NSLayoutManager.h>
#import <AppKit/NSPasteboard.h>

NS_ASSUME_NONNULL_BEGIN

@class NSScrollView, NSRulerView, NSRulerMarker, NSTextRange, NSTextViewportLayoutController, NSTextLayoutFragment, NSCandidateListTouchBarItem, NSColorPanel;
@protocol QLPreviewItem, NSDraggingInfo;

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
/// Replaces the characters of the range with the text read from RTF data.
- (void)replaceCharactersInRange:(NSRange)range withRTF:(NSData *)rtfData;
/// Replaces the characters of the range with the text read from RTFD data.
- (void)replaceCharactersInRange:(NSRange)range withRTFD:(NSData *)rtfdData;
/// The text of the range as RTF data; nil for a range past the end.
- (nullable NSData *)RTFFromRange:(NSRange)range;
/// The text of the range as RTFD data, attachments included; nil for a range past the end.
- (nullable NSData *)RTFDFromRange:(NSRange)range;
/// Writes the whole text as an RTFD package at the path.
- (BOOL)writeRTFDToFile:(NSString *)path atomically:(BOOL)flag;
/// Replaces the whole text with the RTF or RTFD document at the path.
- (BOOL)readRTFDFromFile:(NSString *)path;
/// Puts the font of the selection on the font pasteboard.
- (void)copyFont:(nullable id)sender;
/// Puts the paragraph settings of the selection on the ruler pasteboard.
- (void)copyRuler:(nullable id)sender;
/// Gives the selection the font on the font pasteboard.
- (void)pasteFont:(nullable id)sender;
/// Gives the selected paragraphs the settings on the ruler pasteboard.
- (void)pasteRuler:(nullable id)sender;
/// Selects all the text.
- (void)selectAll:(nullable id)sender;
/// Lowers the selection one superscript level.
- (void)subscript:(nullable id)sender;
/// Raises the selection one superscript level.
- (void)superscript:(nullable id)sender;
/// Underlines the selection, or takes the underline off when it starts underlined.
- (void)underline:(nullable id)sender;
/// Puts the selection back on the baseline.
- (void)unscript:(nullable id)sender;
/// Shows the spelling panel.
- (void)showGuessPanel:(nullable id)sender;
/// Selects the next misspelled word after the selection, wrapping around.
- (void)checkSpelling:(nullable id)sender;
/// Shows or hides the ruler.
- (void)toggleRuler:(nullable id)sender;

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
@property (copy) NSColor *backgroundColor API_UNAVAILABLE(macCatalyst);
/// Whether the view is the editor of a field.
@property (getter=isFieldEditor) BOOL fieldEditor;
/// Whether the font panel changes the font here.
@property BOOL usesFontPanel;
/// Selects the range, clamped to the text, as the only selection.
- (void)setSelectedRange:(NSRange)charRange;
@end

/// Formatting commands, panels, the ruler's client and other editing services.
@interface NSTextView (NSTextViewEditingCommands)
/// Works the container origin out again; it follows the inset here, so nothing needs doing.
- (void)invalidateTextContainerOrigin;
/// Resizes the view toward the size, each way only if it resizes that way, kept between the minimum and maximum sizes.
- (void)setConstrainedFrameSize:(NSSize)desiredSize;
/// Sets the writing direction of every paragraph the range touches.
- (void)setBaseWritingDirection:(NSWritingDirection)writingDirection range:(NSRange)range;
/// Sets the kerning of the selection to none.
- (void)turnOffKerning:(nullable id)sender;
/// Narrows the kerning of the selection by a step of one seventy-fifth of the font size.
- (void)tightenKerning:(nullable id)sender;
/// Widens the kerning of the selection by a step of one seventy-fifth of the font size.
- (void)loosenKerning:(nullable id)sender;
/// Gives the selection the font's own kerning.
- (void)useStandardKerning:(nullable id)sender;
/// Turns ligatures off in the selection.
- (void)turnOffLigatures:(nullable id)sender;
/// Gives the selection the standard ligatures.
- (void)useStandardLigatures:(nullable id)sender;
/// Gives the selection every ligature the font has.
- (void)useAllLigatures:(nullable id)sender;
/// Raises the baseline of the selection by a point.
- (void)raiseBaseline:(nullable id)sender;
/// Lowers the baseline of the selection by a point.
- (void)lowerBaseline:(nullable id)sender;
/// Switches the selection between traditional and simplified character shapes.
- (void)toggleTraditionalCharacterShape:(nullable id)sender API_DEPRECATED("Use the traditional shaped characters encoded in the Unicode standard. Access the characters via the character palette.", macos(10.0,10.11));
/// Switches the selection between outlined and filled text.
- (void)outline:(nullable id)sender;
/// Runs a find command from a menu item; there is no find panel here, so nothing happens.
- (void)performFindPanelAction:(nullable id)sender;
/// Justifies the selected paragraphs.
- (void)alignJustified:(nullable id)sender;
/// Colors the selection with the color of the color panel that sent the message.
- (void)changeColor:(nullable id)sender;
/// Converts the attributes of the selection with the font manager that sent the message.
- (void)changeAttributes:(nullable id)sender;
/// Sets the background to the sender's color, when the view allows it.
- (void)changeDocumentBackgroundColor:(nullable id)sender;
/// Would show the spacing panel; there is none here.
- (void)orderFrontSpacingPanel:(nullable id)sender;
/// Would show the link panel; there is none here.
- (void)orderFrontLinkPanel:(nullable id)sender;
/// Would show the list panel; there is none here.
- (void)orderFrontListPanel:(nullable id)sender;
/// Would show the table panel; there is none here.
- (void)orderFrontTablePanel:(nullable id)sender;
/// A marker was moved on the ruler; the paragraph settings are not changed here.
- (void)rulerView:(NSRulerView *)ruler didMoveMarker:(NSRulerMarker *)marker NS_SWIFT_NAME(rulerView(_:didMove:));
/// A marker was taken off the ruler; the paragraph settings are not changed here.
- (void)rulerView:(NSRulerView *)ruler didRemoveMarker:(NSRulerMarker *)marker NS_SWIFT_NAME(rulerView(_:didRemove:));
/// A marker was put on the ruler; the paragraph settings are not changed here.
- (void)rulerView:(NSRulerView *)ruler didAddMarker:(NSRulerMarker *)marker NS_SWIFT_NAME(rulerView(_:didAdd:));
/// Whether a marker may move: when the text can be edited.
- (BOOL)rulerView:(NSRulerView *)ruler shouldMoveMarker:(NSRulerMarker *)marker NS_SWIFT_NAME(rulerView(_:shouldMove:));
/// Whether a marker may be added: when the text can be edited.
- (BOOL)rulerView:(NSRulerView *)ruler shouldAddMarker:(NSRulerMarker *)marker NS_SWIFT_NAME(rulerView(_:shouldAdd:));
/// Where a moved marker goes: the location when the ruler belongs to the view, 0 otherwise.
- (CGFloat)rulerView:(NSRulerView *)ruler willMoveMarker:(NSRulerMarker *)marker toLocation:(CGFloat)location NS_SWIFT_NAME(rulerView(_:willMove:toLocation:));
/// Whether a marker may be removed: always.
- (BOOL)rulerView:(NSRulerView *)ruler shouldRemoveMarker:(NSRulerMarker *)marker NS_SWIFT_NAME(rulerView(_:shouldRemove:));
/// Where an added marker goes: the location when the ruler belongs to the view, 0 otherwise.
- (CGFloat)rulerView:(NSRulerView *)ruler willAddMarker:(NSRulerMarker *)marker atLocation:(CGFloat)location NS_SWIFT_NAME(rulerView(_:willAdd:atLocation:));
/// A click in the ruler outside its markers; nothing happens here.
- (void)rulerView:(NSRulerView *)ruler handleMouseDown:(NSEvent *)event NS_SWIFT_NAME(rulerView(_:handleMouseDownWith:));
/// Marks the rectangle to be drawn again.
- (void)setNeedsDisplayInRect:(NSRect)rect avoidAdditionalLayout:(BOOL)flag NS_SWIFT_NAME(setNeedsDisplay(_:avoidAdditionalLayout:));
/// Registers the types that may be dropped while the view is in a window and editable, and none otherwise.
- (void)updateDragTypeRegistration;
/// Would speak the selection; there is no speech here.
- (void)startSpeaking:(nullable id)sender;
/// Would stop speaking.
- (void)stopSpeaking:(nullable id)sender;
/// Sets the layout orientation to the sender's tag.
- (void)changeLayoutOrientation:(nullable id)sender API_AVAILABLE(macos(10.7));
/// Text views keep their text storage.
@property (readonly, class) BOOL stronglyReferencesTextStorage API_AVAILABLE(macos(10.12));
/// Replaces the range after asking the delegate, giving the new text the typing attributes it lacks, and says whether it did.
- (BOOL)performValidatedReplacementInRange:(NSRange)range withAttributedString:(NSAttributedString *)attributedString API_AVAILABLE(macos(10.14));
@end

/// Word completion.
@interface NSTextView (NSCompletion)
/// Would show completions for the word before the insertion point; there is no completion list here.
- (void)complete:(nullable id)sender;
/// The part of the word before the insertion point, or a range with no location when there is none.
@property (readonly) NSRange rangeForUserCompletion;
/// The spell checker's completions for the partial word, as the delegate changes them, with the first one picked.
- (nullable NSArray<NSString *> *)completionsForPartialWordRange:(NSRange)charRange indexOfSelectedItem:(NSInteger *)index;
/// Puts the completion in place of the partial word and any earlier completion, selecting the part it adds.
- (void)insertCompletion:(NSString *)word forPartialWordRange:(NSRange)charRange movement:(NSInteger)movement isFinal:(BOOL)flag;
@end

/// Reading and writing the selection on pasteboards.
@interface NSTextView (NSPasteboard)
/// The types the selection can be written as: rich text and plain text, or plain text alone.
@property (readonly, copy) NSArray<NSPasteboardType> *writablePasteboardTypes;
/// Writes the selection to the pasteboard as one of the writable types.
- (BOOL)writeSelectionToPasteboard:(NSPasteboard *)pboard type:(NSPasteboardType)type;
/// Writes the selection as each type it can be written as, and says whether every type was one of the writable types.
- (BOOL)writeSelectionToPasteboard:(NSPasteboard *)pboard types:(NSArray<NSPasteboardType> *)types;
/// The first readable type among those available and allowed.
- (nullable NSPasteboardType)preferredPasteboardTypeFromArray:(NSArray<NSPasteboardType> *)availableTypes restrictedToTypesFromArray:(nullable NSArray<NSPasteboardType> *)allowedTypes;
/// Puts the pasteboard's data of the type in place of the selection.
- (BOOL)readSelectionFromPasteboard:(NSPasteboard *)pboard type:(NSPasteboardType)type;
/// Puts the pasteboard's text in place of the selection.
- (BOOL)readSelectionFromPasteboard:(NSPasteboard *)pboard;
/// Would register the types the view gives to and takes from services.
+ (void)registerForServices;
/// The view, when it can write the type it is to send and read the one it is to get back.
- (nullable id)validRequestorForSendType:(nullable NSPasteboardType)sendType returnType:(nullable NSPasteboardType)returnType;
/// Pastes the general pasteboard's text with the typing attributes.
- (void)pasteAsPlainText:(nullable id)sender;
/// Pastes the general pasteboard's text with its own attributes when it has any.
- (void)pasteAsRichText:(nullable id)sender;
@end

/// Dragging the selection and dropping on the view.
@interface NSTextView (NSDragging)
/// Would start dragging the selection; no drag starts here.
- (BOOL)dragSelectionWithEvent:(NSEvent *)event offset:(NSSize)mouseOffset slideBack:(BOOL)slideBack;
/// A picture of the selected text, and the point it is drawn from.
- (nullable NSImage *)dragImageForSelectionWithEvent:(NSEvent *)event origin:(nullable NSPointPointer)origin;
/// The types that may be dropped on the view.
@property (readonly, copy) NSArray<NSPasteboardType> *acceptableDragTypes;
/// Copy for a type that may be dropped on an editable view, nothing otherwise.
- (NSDragOperation)dragOperationForDraggingInfo:(id <NSDraggingInfo>)dragInfo type:(NSPasteboardType)type;
/// Tidies up after a drop; nothing is kept here.
- (void)cleanUpAfterDragOperation;
@end

/// Settings and state shared by the text views of one layout manager.
@interface NSTextView (NSSharing)
/// Redraws the insertion point.
- (void)updateInsertionPointStateAndRestartTimer:(BOOL)restartFlag;
/// Marks the characters as misspelled or ungrammatical, or clears the mark, with a temporary attribute.
- (void)setSpellingState:(NSInteger)value range:(NSRange)charRange API_AVAILABLE(macos(10.5));
/// Scrolls the range into view; no indicator is drawn here.
- (void)showFindIndicatorForRange:(NSRange)charRange API_AVAILABLE(macos(10.5));
/// Whether a button shows over the selection; yes to begin with.
@property BOOL usesRolloverButtonForSelection API_AVAILABLE(macos(10.10));
/// The locales whose input sources may be used, or nil for any.
@property (nullable, copy) NSArray<NSString *> *allowedInputSourceLocales API_AVAILABLE(macos(10.5));
/// Whether Writing Tools is working on the text; never here.
@property(nonatomic,readonly,getter=isWritingToolsActive) BOOL writingToolsActive API_AVAILABLE(macos(15.0));
/// How Writing Tools may work on the text: the default to begin with.
@property NSWritingToolsBehavior writingToolsBehavior API_AVAILABLE(macos(15.0));
/// What Writing Tools may give back; nothing in particular to begin with.
@property NSWritingToolsResultOptions allowedWritingToolsResultOptions API_AVAILABLE(macos(15.0));
@end

/// Smart insertion and deletion, text checking, and the viewport of the text.
@interface NSTextView (NSTextChecking)
/// With smart insertion and deletion on, the range of a whole word grown by the space before it, or after it when there is none before.
- (NSRange)smartDeleteRangeForProposedRange:(NSRange)proposedCharRange;
/// The spaces to put before and after pasted text so that it stands apart from the words around it.
- (void)smartInsertForString:(NSString *)pasteString replacingRange:(NSRange)charRangeToReplace beforeString:(NSString * _Nullable * _Nullable)beforeString afterString:(NSString * _Nullable * _Nullable)afterString;
/// A space when the text before the range ends in a word character, nil otherwise.
- (nullable NSString *)smartInsertBeforeStringForString:(NSString *)pasteString replacingRange:(NSRange)charRangeToReplace NS_SWIFT_NAME(smartInsert(beforeStringFor:replacing:));
/// A space when the text after the range starts with a word character, nil otherwise.
- (nullable NSString *)smartInsertAfterStringForString:(NSString *)pasteString replacingRange:(NSRange)charRangeToReplace NS_SWIFT_NAME(smartInsert(afterStringFor:replacing:));
/// Checks the range with the spell checker and handles the results.
- (void)checkTextInRange:(NSRange)range types:(NSTextCheckingTypes)checkingTypes options:(NSDictionary<NSTextCheckingOptionKey, id> *)options API_AVAILABLE(macos(10.6));
/// Marks misspellings and makes the replacements the view has turned on.
- (void)handleTextCheckingResults:(NSArray<NSTextCheckingResult *> *)results forRange:(NSRange)range types:(NSTextCheckingTypes)checkingTypes options:(NSDictionary<NSTextCheckingOptionKey, id> *)options orthography:(NSOrthography *)orthography wordCount:(NSInteger)wordCount NS_SWIFT_NAME(handleTextCheckingResults(_:forRange:types:options:orthography:wordCount:)) API_AVAILABLE(macos(10.6));
/// Shows the spell checker's substitutions panel.
- (void)orderFrontSubstitutionsPanel:(nullable id)sender API_AVAILABLE(macos(10.6));
/// Checks the selection for the kinds of checking turned on.
- (void)checkTextInSelection:(nullable id)sender API_AVAILABLE(macos(10.6));
/// Checks the whole text for the kinds of checking turned on.
- (void)checkTextInDocument:(nullable id)sender API_AVAILABLE(macos(10.6));
/// Whether inline predictions are offered; the default to begin with.
@property NSTextInputTraitType inlinePredictionType API_AVAILABLE(macos(14.0));
/// Whether math expressions are completed; the default to begin with.
@property NSTextInputTraitType mathExpressionCompletionType API_AVAILABLE(macos(15.0));
/// Keeps how views of the provider class are reused.
- (void)registerTextAttachmentViewProviderReusePolicy:(NSTextAttachmentViewProviderReusePolicy)policy forTextAttachmentViewProviderType:(Class)viewProviderType API_AVAILABLE(macos(27.0));
/// A layout fragment is laid out in the viewport; it is drawn with the view here.
- (void)textViewportLayoutController:(NSTextViewportLayoutController *)textViewportLayoutController configureRenderingSurfaceForTextLayoutFragment:(NSTextLayoutFragment *)textLayoutFragment API_AVAILABLE(macos(27.0)) NS_REQUIRES_SUPER;
/// The visible part of the view.
- (CGRect)viewportBoundsForTextViewportLayoutController:(NSTextViewportLayoutController *)textViewportLayoutController API_AVAILABLE(macos(27.0)) NS_REQUIRES_SUPER;
/// Viewport layout begins.
- (void)textViewportLayoutControllerWillLayout:(NSTextViewportLayoutController *)textViewportLayoutController API_AVAILABLE(macos(27.0)) NS_REQUIRES_SUPER;
/// Viewport layout ended; the view is redrawn.
- (void)textViewportLayoutControllerDidLayout:(NSTextViewportLayoutController *)textViewportLayoutController API_AVAILABLE(macos(27.0)) NS_REQUIRES_SUPER;
/// The viewport is to be laid out again; the view is redrawn.
- (void)textViewportLayoutControllerReceivedSetNeedsLayout:(NSTextViewportLayoutController *)textViewportLayoutController API_AVAILABLE(macos(27.0)) NS_REQUIRES_SUPER;
@end

/// Quick Look of attachments.
@interface NSTextView (NSQuickLookPreview)
/// Would show or hide the Quick Look panel; there is none here.
- (void)toggleQuickLookPreviewPanel:(nullable id)sender API_AVAILABLE(macos(10.7));
/// The items of the ranges Quick Look can show: the document URLs of their attachments, none here.
- (NSArray<id<QLPreviewItem>> *)quickLookPreviewableItemsInRanges:(NSArray<NSValue *> *)ranges API_AVAILABLE(macos(10.7));
/// Would bring the Quick Look panel up to date.
- (void)updateQuickLookPreviewPanel API_AVAILABLE(macos(10.7));
@end

/// Sharing the selection.
@interface NSTextView (NSTextView_SharingService)
/// Would show the sharing services for the selection; there is no picker here.
- (void)orderFrontSharingServicePicker:(nullable id)sender API_AVAILABLE(macos(10.8));
@end

/// The Touch Bar.
@interface NSTextView (NSTextView_TouchBar)
/// Whether completions are offered while typing; yes to begin with.
@property (getter=isAutomaticTextCompletionEnabled) BOOL automaticTextCompletionEnabled API_AVAILABLE(macos(10.12.2));
/// Switches completions while typing on or off.
- (void)toggleAutomaticTextCompletion:(nullable id)sender API_AVAILABLE(macos(10.12.2));
/// Whether the Touch Bar may show the character picker; yes to begin with.
@property BOOL allowsCharacterPickerTouchBarItem API_AVAILABLE(macos(10.12.2));
/// Would bring the Touch Bar items up to date.
- (void)updateTouchBarItemIdentifiers API_AVAILABLE(macos(10.12.2));
/// Would bring the text Touch Bar items up to date.
- (void)updateTextTouchBarItems API_AVAILABLE(macos(10.12.2));
/// Would bring the candidates up to date.
- (void)updateCandidates API_AVAILABLE(macos(10.12.2));
/// The candidate list item of the Touch Bar; none here.
@property (nullable, readonly, strong) NSCandidateListTouchBarItem *candidateListTouchBarItem API_AVAILABLE(macos(10.12.2));
@end

/// Highlighted text.
@interface NSTextView (NSTextView_TextHighlight)
/// The attributes highlighted text is drawn with: the accent color, with a fill color for its outline.
@property (copy) NSDictionary<NSAttributedStringKey, id> *textHighlightAttributes API_AVAILABLE(macos(15.0));
/// Would draw the highlight behind the range; highlighted text is drawn with its attributes here.
- (void)drawTextHighlightBackgroundForTextRange:(NSTextRange *)textRange origin:(NSPoint)origin API_AVAILABLE(macos(15.0));
/// Gives the selection the default highlight style and color scheme.
- (void)highlight:(nullable id)sender API_AVAILABLE(macos(15.0));
@end

/// Text views made ready for use, written in Objective-C so that each makes an instance of the class it is sent to.
@interface NSTextView (NSTextViewFactories)
/// A text view with an empty frame; its text is laid out by a layout manager whichever kind is asked for.
- (instancetype)initUsingTextLayoutManager:(BOOL)usingTextLayoutManager;
/// A text view made with initUsingTextLayoutManager:.
+ (instancetype)textViewUsingTextLayoutManager:(BOOL)usingTextLayoutManager;
/// A text view set up as a field editor.
+ (instancetype)fieldEditor API_AVAILABLE(macos(10.14));
/// A scroll view holding a rich text view that fills its width and grows down.
+ (NSScrollView *)scrollableDocumentContentTextView API_AVAILABLE(macos(10.14));
/// A scroll view holding a plain text view that fills its width and grows down.
+ (NSScrollView *)scrollablePlainDocumentContentTextView API_AVAILABLE(macos(10.14));
@end

/// Members the SDK deprecated before Swift could call them; written in Objective-C.
@interface NSTextView (NSTextViewDeprecated)
/// Switches the selected paragraphs to right to left, or back to left to right when they are already right to left.
- (void)toggleBaseWritingDirection:(nullable id)sender API_DEPRECATED("Use NSResponder's makeBaseWritingDirectionNatural:, makeBaseWritingDirectionLeftToRight:, and makeBaseWritingDirectionRightToLeft: instead", macos(10.3,10.6));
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
