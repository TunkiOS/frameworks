#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSTextStorage.h>
#import <AppKit/NSTextContainer.h>

@class NSTypesetter;
@class NSTextView;
@class NSFont;
@class NSGlyphGenerator;
@class NSRulerMarker;
@class NSRulerView;
@class NSTextBlock;
@class NSCell;

NS_ASSUME_NONNULL_BEGIN

// Mac Catalyst has these from UIKit's headers, as with the SDK: they are declared here for macOS only.
#if !TARGET_OS_IPHONE

@protocol NSLayoutManagerDelegate;

/// Turns the text of a text storage into lines inside text containers. It
/// counts one glyph for each UTF-16 unit of the text, so glyph and character
/// indexes are the same. Layout is made when a position or size is asked for
/// and dropped when the text or a container changes. A line is as tall as its
/// tallest font asks (see `defaultLineHeightForFont:`), starts after the
/// container's padding and breaks at the container's width.
@interface NSLayoutManager : NSObject <NSSecureCoding>

/// Makes a layout manager with no text and no containers.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// Makes another text storage the text, and drops the layout.
- (void)replaceTextStorage:(NSTextStorage *)newTextStorage;
/// The containers the text flows through, in order.
@property (readonly) NSArray<NSTextContainer *> *textContainers;
/// Adds a container after the others.
- (void)addTextContainer:(NSTextContainer *)container;
/// Adds a container at the position.
- (void)insertTextContainer:(NSTextContainer *)container atIndex:(NSUInteger)index;
/// Removes the container at the position; its text moves on to the next.
- (void)removeTextContainerAtIndex:(NSUInteger)index;
/// A container's size changed: its layout and those after it are dropped.
- (void)textContainerChangedGeometry:(NSTextContainer *)container;
/// A container's text view changed.
- (void)textContainerChangedTextView:(NSTextContainer *)container;
/// The delegate, not retained.
@property (weak, nullable) id<NSLayoutManagerDelegate> delegate;
/// Whether invisible characters such as spaces are drawn with a mark. Kept; nothing is marked here.
@property BOOL showsInvisibleCharacters;
/// Whether control characters are drawn with a mark. Kept; nothing is marked here.
@property BOOL showsControlCharacters;
/// Whether words may be hyphenated at the end of a line. Kept.
@property BOOL usesDefaultHyphenation;
/// Whether the leading of the fonts counts in the height of a line. Yes to begin with.
@property BOOL usesFontLeading;
/// Whether layout may skip text it does not need. Kept; layout here is always contiguous.
@property BOOL allowsNonContiguousLayout;
/// Whether layout has holes. Never.
@property (readonly) BOOL hasNonContiguousLayout;
/// Whether layout runs in the background. Kept; layout here is made when asked for.
@property BOOL backgroundLayoutEnabled;

/// Drops the layout of the characters, as the text changed there by `delta` units in length.
- (void)invalidateGlyphsForCharacterRange:(NSRange)charRange changeInLength:(NSInteger)delta actualCharacterRange:(nullable NSRangePointer)actualCharRange;
/// Drops the layout of the characters and what follows.
- (void)invalidateLayoutForCharacterRange:(NSRange)charRange actualCharacterRange:(nullable NSRangePointer)actualCharRange;
/// Asks the text views that show the characters to redraw.
- (void)invalidateDisplayForCharacterRange:(NSRange)charRange;
/// Asks the text views that show the glyphs to redraw.
- (void)invalidateDisplayForGlyphRange:(NSRange)glyphRange;
/// The text storage changed: its edit is taken into the layout and the views are told.
- (void)processEditingForTextStorage:(NSTextStorage *)textStorage edited:(NSTextStorageEditActions)editMask range:(NSRange)newCharRange changeInLength:(NSInteger)delta invalidatedRange:(NSRange)invalidatedCharRange;
/// Makes glyphs for the characters. Nothing to do here.
- (void)ensureGlyphsForCharacterRange:(NSRange)charRange;
/// Makes glyphs. Nothing to do here.
- (void)ensureGlyphsForGlyphRange:(NSRange)glyphRange;
/// Lays out the characters.
- (void)ensureLayoutForCharacterRange:(NSRange)charRange;
/// Lays out the glyphs.
- (void)ensureLayoutForGlyphRange:(NSRange)glyphRange;
/// Lays out the text up to the end of the container.
- (void)ensureLayoutForTextContainer:(NSTextContainer *)container;
/// Lays out the text up to the bottom of the rectangle.
- (void)ensureLayoutForBoundingRect:(NSRect)bounds inTextContainer:(NSTextContainer *)container;

/// The number of glyphs: one for each UTF-16 unit of the text.
@property (readonly) NSUInteger numberOfGlyphs;
/// The index of the character a glyph stands for: the glyph's own index.
- (NSUInteger)characterIndexForGlyphAtIndex:(NSUInteger)glyphIndex;
/// The index of the glyph of a character: the character's own index.
- (NSUInteger)glyphIndexForCharacterAtIndex:(NSUInteger)charIndex;
/// Whether the index is within the glyphs.
- (BOOL)isValidGlyphIndex:(NSUInteger)glyphIndex;
/// The index of the first character not yet laid out, and of its glyph.
- (void)getFirstUnlaidCharacterIndex:(nullable NSUInteger *)charIndex glyphIndex:(nullable NSUInteger *)glyphIndex;
/// The index of the first character not yet laid out.
- (NSUInteger)firstUnlaidCharacterIndex;
/// The index of the first glyph not yet laid out.
- (NSUInteger)firstUnlaidGlyphIndex;

/// The container the glyph is laid out in, and the range of glyphs in it that share its line, or nil.
- (nullable NSTextContainer *)textContainerForGlyphAtIndex:(NSUInteger)glyphIndex effectiveRange:(nullable NSRangePointer)effectiveGlyphRange NS_SWIFT_NAME(textContainer(forGlyphAt:effectiveRange:));
/// The same, with a choice of laying out first: when `flag` is yes, nothing is laid out for it.
- (nullable NSTextContainer *)textContainerForGlyphAtIndex:(NSUInteger)glyphIndex effectiveRange:(nullable NSRangePointer)effectiveGlyphRange withoutAdditionalLayout:(BOOL)flag NS_SWIFT_NAME(textContainer(forGlyphAt:effectiveRange:withoutAdditionalLayout:));
/// The rectangle that holds all the lines laid out in the container, with the paddings.
- (NSRect)usedRectForTextContainer:(NSTextContainer *)container;
/// The rectangle of the line that holds the glyph: as wide as the container, and as tall as the line.
- (NSRect)lineFragmentRectForGlyphAtIndex:(NSUInteger)glyphIndex effectiveRange:(nullable NSRangePointer)effectiveGlyphRange NS_SWIFT_NAME(lineFragmentRect(forGlyphAt:effectiveRange:));
/// The same, with a choice of laying out first.
- (NSRect)lineFragmentRectForGlyphAtIndex:(NSUInteger)glyphIndex effectiveRange:(nullable NSRangePointer)effectiveGlyphRange withoutAdditionalLayout:(BOOL)flag NS_SWIFT_NAME(lineFragmentRect(forGlyphAt:effectiveRange:withoutAdditionalLayout:));
/// The part of the line's rectangle its text takes, with the paddings.
- (NSRect)lineFragmentUsedRectForGlyphAtIndex:(NSUInteger)glyphIndex effectiveRange:(nullable NSRangePointer)effectiveGlyphRange NS_SWIFT_NAME(lineFragmentUsedRect(forGlyphAt:effectiveRange:));
/// The same, with a choice of laying out first.
- (NSRect)lineFragmentUsedRectForGlyphAtIndex:(NSUInteger)glyphIndex effectiveRange:(nullable NSRangePointer)effectiveGlyphRange withoutAdditionalLayout:(BOOL)flag NS_SWIFT_NAME(lineFragmentUsedRect(forGlyphAt:effectiveRange:withoutAdditionalLayout:));
/// The rectangle of the empty line after the last one, when the text is empty or ends with a line break; empty otherwise.
@property (readonly) NSRect extraLineFragmentRect;
/// The part of that rectangle its text would take.
@property (readonly) NSRect extraLineFragmentUsedRect;
/// The container that holds the extra line, or nil.
@property (readonly, nullable) NSTextContainer *extraLineFragmentTextContainer;
/// Where the glyph sits in its line's rectangle: x from the start of the glyph, y at the baseline.
- (NSPoint)locationForGlyphAtIndex:(NSUInteger)glyphIndex NS_SWIFT_NAME(location(forGlyphAt:));
/// The glyphs of the characters, which are the same range here. `actualCharRange` is set to the range itself.
- (NSRange)glyphRangeForCharacterRange:(NSRange)charRange actualCharacterRange:(nullable NSRangePointer)actualCharRange;
/// The characters of the glyphs.
- (NSRange)characterRangeForGlyphRange:(NSRange)glyphRange actualGlyphRange:(nullable NSRangePointer)actualGlyphRange;
/// The glyphs laid out in the container.
- (NSRange)glyphRangeForTextContainer:(NSTextContainer *)container;
/// The rectangle around the glyphs in the container: from the first glyph's left to the right edge of the container's text area on the lines before the last, plus the extra line when the range reaches the end.
- (NSRect)boundingRectForGlyphRange:(NSRange)glyphRange inTextContainer:(NSTextContainer *)container;
/// The glyphs in the lines that the rectangle touches.
- (NSRange)glyphRangeForBoundingRect:(NSRect)bounds inTextContainer:(NSTextContainer *)container;
/// The same, without laying out first.
- (NSRange)glyphRangeForBoundingRectWithoutAdditionalLayout:(NSRect)bounds inTextContainer:(NSTextContainer *)container;
/// The index of the glyph at the point in the container, and how far through the glyph the point is (0 at its left edge, 1 at its right).
- (NSUInteger)glyphIndexForPoint:(NSPoint)point inTextContainer:(NSTextContainer *)container fractionOfDistanceThroughGlyph:(nullable CGFloat *)partialFraction;
/// The index of the glyph at the point.
- (NSUInteger)glyphIndexForPoint:(NSPoint)point inTextContainer:(NSTextContainer *)container;
/// The index of the character nearest the point, and how far between the insertion points either side of it the point is.
- (NSUInteger)characterIndexForPoint:(NSPoint)point inTextContainer:(NSTextContainer *)container fractionOfDistanceBetweenInsertionPoints:(nullable CGFloat *)partialFraction;
/// Draws the backgrounds of the glyphs (the background color attribute), with the container's origin at the point.
- (void)drawBackgroundForGlyphRange:(NSRange)glyphsToShow atPoint:(NSPoint)origin;
/// Draws the glyphs, with the container's origin at the point.
- (void)drawGlyphsForGlyphRange:(NSRange)glyphsToShow atPoint:(NSPoint)origin;
/// The height of a line of the font, by the rule of this layout manager.
- (CGFloat)defaultLineHeightForFont:(NSFont *)theFont;
/// The distance from the top of a line of the font to its baseline.
- (CGFloat)defaultBaselineOffsetForFont:(NSFont *)theFont;


/// How attachments' images are scaled to fit; not scaled by default.
@property NSImageScaling defaultAttachmentScaling;
/// The typesetter given to the layout manager, the shared one by default; it keeps settings, the layout manager lays out.
@property (strong) __kindof NSTypesetter *typesetter;
/// The typesetter behavior followed: the 10.4 behavior by default.
@property NSTypesetterBehavior typesetterBehavior;
/// Whether screen fonts are used; no by default, and the same as printer fonts here.
@property BOOL usesScreenFonts;
/// The font to lay out with in place of the font: the font itself.
- (NSFont *)substituteFontForFont:(NSFont *)originalFont;
/// A glyph's attribute: 0 for every glyph, as glyphs here are neither elastic nor embedded.
- (NSInteger)intAttribute:(NSInteger)attributeTag forGlyphAtIndex:(NSUInteger)glyphIndex;
/// How eagerly words are hyphenated, from 0 to 1; 0 by default.
@property float hyphenationFactor;
@end

/// References the system declares as not retained (assign, unsafe_unretained or weak). Here each
/// reads nil once its object is gone, where an assign reference of the system would dangle.
@interface NSLayoutManager (UnretainedReferences)

/// The text, not retained.
@property (nullable, assign) NSTextStorage *textStorage;
/// The text view of the first container, not retained.
@property (nullable, readonly, assign) NSTextView *firstTextView;
/// The text view showing the start of the selection: the first container's.
@property (nullable, readonly, assign) NSTextView *textViewForBeginningOfSelection;

@end

/// Glyphs one by one, the layout a typesetter records, temporary attributes,
/// text blocks, rulers and the drawing of glyphs and their decorations.
@interface NSLayoutManager (NSLayoutManagerGlyphsAndDrawing)
/// Whether layout is cut short for text that would take too long; no to begin with.
@property BOOL limitsLayoutForSuspiciousContents API_UNAVAILABLE(macCatalyst);
/// Puts the glyphs, with their properties and characters, in place of the glyphs of the range.
- (void)setGlyphs:(nonnull const CGGlyph *)glyphs properties:(nonnull const NSGlyphProperty *)props characterIndexes:(nonnull const NSUInteger *)charIndexes font:(nonnull NSFont *)aFont forGlyphRange:(NSRange)glyphRange API_UNAVAILABLE(macCatalyst);
/// The glyph at the index, and whether the index is within the glyphs; 0 outside.
- (CGGlyph)CGGlyphAtIndex:(NSUInteger)glyphIndex isValidIndex:(nullable BOOL *)isValidIndex API_UNAVAILABLE(macCatalyst);
/// The glyph at the index: the font's glyph for its character unless one was set.
- (CGGlyph)CGGlyphAtIndex:(NSUInteger)glyphIndex API_UNAVAILABLE(macCatalyst);
/// The glyph's property: control character for tabs and line breaks, elastic for spaces, none otherwise.
- (NSGlyphProperty)propertyForGlyphAtIndex:(NSUInteger)glyphIndex API_UNAVAILABLE(macCatalyst);
/// Fills the buffers that are given with the glyphs of the range and returns how many there are.
- (NSUInteger)getGlyphsInRange:(NSRange)glyphRange glyphs:(nullable CGGlyph *)glyphBuffer properties:(nullable NSGlyphProperty *)props characterIndexes:(nullable NSUInteger *)charIndexBuffer bidiLevels:(nullable unsigned char *)bidiLevelBuffer NS_SWIFT_NAME(getGlyphs(in:glyphs:properties:characterIndexes:bidiLevels:)) API_UNAVAILABLE(macCatalyst);
/// Records that the glyphs are laid out in the container, until layout is dropped.
- (void)setTextContainer:(nonnull NSTextContainer *)container forGlyphRange:(NSRange)glyphRange API_UNAVAILABLE(macCatalyst);
/// Records the rectangles of the line of the glyphs, until layout is dropped.
- (void)setLineFragmentRect:(NSRect)fragmentRect forGlyphRange:(NSRange)glyphRange usedRect:(NSRect)usedRect API_UNAVAILABLE(macCatalyst);
/// Records the rectangles of the extra line, until layout is dropped.
- (void)setExtraLineFragmentRect:(NSRect)fragmentRect usedRect:(NSRect)usedRect textContainer:(nonnull NSTextContainer *)container API_UNAVAILABLE(macCatalyst);
/// Records where the glyphs start in their line, until layout is dropped.
- (void)setLocation:(NSPoint)location forStartOfGlyphRange:(NSRange)glyphRange API_UNAVAILABLE(macCatalyst);
/// Sets whether the glyph is left undrawn.
- (void)setNotShownAttribute:(BOOL)flag forGlyphAtIndex:(NSUInteger)glyphIndex API_UNAVAILABLE(macCatalyst);
/// Sets whether the glyph reaches outside its line's rectangle.
- (void)setDrawsOutsideLineFragment:(BOOL)flag forGlyphAtIndex:(NSUInteger)glyphIndex API_UNAVAILABLE(macCatalyst);
/// Sets the size the attachment glyphs of the range take.
- (void)setAttachmentSize:(NSSize)attachmentSize forGlyphRange:(NSRange)glyphRange API_UNAVAILABLE(macCatalyst);
/// Whether the glyph is left undrawn: yes for tabs and line breaks unless set.
- (BOOL)notShownAttributeForGlyphAtIndex:(NSUInteger)glyphIndex NS_SWIFT_NAME(notShownAttribute(forGlyphAt:)) API_UNAVAILABLE(macCatalyst);
/// Whether the glyph reaches outside its line's rectangle; no unless set.
- (BOOL)drawsOutsideLineFragmentForGlyphAtIndex:(NSUInteger)glyphIndex NS_SWIFT_NAME(drawsOutsideLineFragment(forGlyphAt:)) API_UNAVAILABLE(macCatalyst);
/// The size set for an attachment glyph; (-1, -1) when none was.
- (NSSize)attachmentSizeForGlyphAtIndex:(NSUInteger)glyphIndex NS_SWIFT_NAME(attachmentSize(forGlyphAt:)) API_UNAVAILABLE(macCatalyst);
/// The glyphs an ellipsis stands for in the glyph's line; none, at NSNotFound, as lines here are not truncated.
- (NSRange)truncatedGlyphRangeInLineFragmentForGlyphAtIndex:(NSUInteger)glyphIndex NS_SWIFT_NAME(truncatedGlyphRange(inLineFragmentForGlyphAt:)) API_UNAVAILABLE(macCatalyst);
/// The glyphs around the index up to a tab, a line break or the end of the line.
- (NSRange)rangeOfNominallySpacedGlyphsContainingIndex:(NSUInteger)glyphIndex API_UNAVAILABLE(macCatalyst);
/// How far through the glyph under the point the point is, from 0 to 1.
- (CGFloat)fractionOfDistanceThroughGlyphForPoint:(NSPoint)point inTextContainer:(nonnull NSTextContainer *)container API_UNAVAILABLE(macCatalyst);
/// The insertion points of the character's line, before each character and after the last, as positions in the container; returns how many.
- (NSUInteger)getLineFragmentInsertionPointsForCharacterAtIndex:(NSUInteger)charIndex alternatePositions:(BOOL)aFlag inDisplayOrder:(BOOL)dFlag positions:(nullable CGFloat *)positions characterIndexes:(nullable NSUInteger *)charIndexes NS_SWIFT_NAME(getLineFragmentInsertionPoints(forCharacterAt:alternatePositions:inDisplayOrder:positions:characterIndexes:)) API_UNAVAILABLE(macCatalyst);
/// Hands the block each line that holds glyphs of the range, top to bottom.
- (void)enumerateLineFragmentsForGlyphRange:(NSRange)glyphRange usingBlock:(nonnull void (^)(NSRect, NSRect, NSTextContainer * _Nonnull __strong, NSRange, BOOL * _Nonnull))block API_UNAVAILABLE(macCatalyst);
/// Hands the block the rectangle around the glyphs on each of their lines, as a selection is drawn.
- (void)enumerateEnclosingRectsForGlyphRange:(NSRange)glyphRange withinSelectedGlyphRange:(NSRange)selectedRange inTextContainer:(nonnull NSTextContainer *)textContainer usingBlock:(nonnull void (^)(NSRect, BOOL * _Nonnull))block API_UNAVAILABLE(macCatalyst);
/// Draws the glyphs at the positions with the font and the color of the attributes.
- (void)showCGGlyphs:(nonnull const CGGlyph *)glyphs positions:(nonnull const CGPoint *)positions count:(NSInteger)glyphCount font:(nonnull NSFont *)font textMatrix:(CGAffineTransform)textMatrix attributes:(nonnull NSDictionary<NSAttributedStringKey,id> *)attributes inContext:(nonnull CGContextRef)CGContext API_UNAVAILABLE(macCatalyst);
/// Fills the rectangles with the color in the current graphics context.
- (void)fillBackgroundRectArray:(nonnull const NSRect *)rectArray count:(NSUInteger)rectCount forCharacterRange:(NSRange)charRange color:(nonnull NSColor *)color API_UNAVAILABLE(macCatalyst);
/// Draws an underline of the style under the glyphs, below the baseline of their line.
- (void)drawUnderlineForGlyphRange:(NSRange)glyphRange underlineType:(NSUnderlineStyle)underlineVal baselineOffset:(CGFloat)baselineOffset lineFragmentRect:(NSRect)lineRect lineFragmentGlyphRange:(NSRange)lineGlyphRange containerOrigin:(NSPoint)containerOrigin API_UNAVAILABLE(macCatalyst);
/// Works out the baseline of the line and draws the underline.
- (void)underlineGlyphRange:(NSRange)glyphRange underlineType:(NSUnderlineStyle)underlineVal lineFragmentRect:(NSRect)lineRect lineFragmentGlyphRange:(NSRange)lineGlyphRange containerOrigin:(NSPoint)containerOrigin API_UNAVAILABLE(macCatalyst);
/// Draws a line of the style through the middle of the glyphs' x-height.
- (void)drawStrikethroughForGlyphRange:(NSRange)glyphRange strikethroughType:(NSUnderlineStyle)strikethroughVal baselineOffset:(CGFloat)baselineOffset lineFragmentRect:(NSRect)lineRect lineFragmentGlyphRange:(NSRange)lineGlyphRange containerOrigin:(NSPoint)containerOrigin API_UNAVAILABLE(macCatalyst);
/// Works out the baseline of the line and draws the strikethrough.
- (void)strikethroughGlyphRange:(NSRange)glyphRange strikethroughType:(NSUnderlineStyle)strikethroughVal lineFragmentRect:(NSRect)lineRect lineFragmentGlyphRange:(NSRange)lineGlyphRange containerOrigin:(NSPoint)containerOrigin API_UNAVAILABLE(macCatalyst);
/// Draws the attachment's cell in the rectangle.
- (void)showAttachmentCell:(nonnull NSCell *)cell inRect:(NSRect)rect characterIndex:(NSUInteger)attachmentIndex API_UNAVAILABLE(macCatalyst);
/// Records the rectangle the block's text is laid out in for the glyphs.
- (void)setLayoutRect:(NSRect)rect forTextBlock:(nonnull NSTextBlock *)block glyphRange:(NSRange)glyphRange API_UNAVAILABLE(macCatalyst);
/// Records the rectangle the block takes with its padding, border and margins for the glyphs.
- (void)setBoundsRect:(NSRect)rect forTextBlock:(nonnull NSTextBlock *)block glyphRange:(NSRange)glyphRange API_UNAVAILABLE(macCatalyst);
/// The layout rectangle recorded for the block and glyphs; zero when none was.
- (NSRect)layoutRectForTextBlock:(nonnull NSTextBlock *)block glyphRange:(NSRange)glyphRange API_UNAVAILABLE(macCatalyst);
/// The bounds rectangle recorded for the block and glyphs; zero when none was.
- (NSRect)boundsRectForTextBlock:(nonnull NSTextBlock *)block glyphRange:(NSRange)glyphRange API_UNAVAILABLE(macCatalyst);
/// The layout rectangle recorded for the block over the glyph, and the glyphs it was recorded for.
- (NSRect)layoutRectForTextBlock:(nonnull NSTextBlock *)block atIndex:(NSUInteger)glyphIndex effectiveRange:(nullable NSRangePointer)effectiveGlyphRange API_UNAVAILABLE(macCatalyst);
/// The bounds rectangle recorded for the block over the glyph, and the glyphs it was recorded for.
- (NSRect)boundsRectForTextBlock:(nonnull NSTextBlock *)block atIndex:(NSUInteger)glyphIndex effectiveRange:(nullable NSRangePointer)effectiveGlyphRange API_UNAVAILABLE(macCatalyst);
/// The temporary attributes of the character and the run they hold over.
- (nonnull NSDictionary<NSAttributedStringKey,id> *)temporaryAttributesAtCharacterIndex:(NSUInteger)charIndex effectiveRange:(nullable NSRangePointer)effectiveCharRange API_UNAVAILABLE(macCatalyst);
/// Gives the characters only these temporary attributes.
- (void)setTemporaryAttributes:(nonnull NSDictionary<NSAttributedStringKey,id> *)attrs forCharacterRange:(NSRange)charRange API_UNAVAILABLE(macCatalyst);
/// Adds temporary attributes to the characters.
- (void)addTemporaryAttributes:(nonnull NSDictionary<NSAttributedStringKey,id> *)attrs forCharacterRange:(NSRange)charRange API_UNAVAILABLE(macCatalyst);
/// Removes a temporary attribute from the characters.
- (void)removeTemporaryAttribute:(nonnull NSAttributedStringKey)attrName forCharacterRange:(NSRange)charRange API_UNAVAILABLE(macCatalyst);
/// One temporary attribute of the character and the run it holds over.
- (nullable id)temporaryAttribute:(nonnull NSAttributedStringKey)attrName atCharacterIndex:(NSUInteger)location effectiveRange:(nullable NSRangePointer)range API_UNAVAILABLE(macCatalyst);
/// One temporary attribute of the character and the longest run within the limit it holds over.
- (nullable id)temporaryAttribute:(nonnull NSAttributedStringKey)attrName atCharacterIndex:(NSUInteger)location longestEffectiveRange:(nullable NSRangePointer)range inRange:(NSRange)rangeLimit API_UNAVAILABLE(macCatalyst);
/// The temporary attributes of the character and the longest run within the limit they hold over.
- (nonnull NSDictionary<NSAttributedStringKey,id> *)temporaryAttributesAtCharacterIndex:(NSUInteger)location longestEffectiveRange:(nullable NSRangePointer)range inRange:(NSRange)rangeLimit API_UNAVAILABLE(macCatalyst);
/// Adds one temporary attribute to the characters.
- (void)addTemporaryAttribute:(nonnull NSAttributedStringKey)attrName value:(nonnull id)value forCharacterRange:(NSRange)charRange API_UNAVAILABLE(macCatalyst);
/// The markers for the paragraph style on a text view's ruler: the head, tail and first-line indents, then one for each tab stop.
- (nonnull NSArray<NSRulerMarker *> *)rulerMarkersForTextView:(nonnull NSTextView *)view paragraphStyle:(nonnull NSParagraphStyle *)style ruler:(nonnull NSRulerView *)ruler API_UNAVAILABLE(macCatalyst);
/// The view of controls shown above a text view's ruler.
- (nullable __kindof NSView *)rulerAccessoryViewForTextView:(nonnull NSTextView *)view paragraphStyle:(nonnull NSParagraphStyle *)style ruler:(nonnull NSRulerView *)ruler enabled:(BOOL)isEnabled API_UNAVAILABLE(macCatalyst);
/// Whether the window's first responder is a text view of this layout manager.
- (BOOL)layoutManagerOwnsFirstResponderInWindow:(nonnull NSWindow *)window API_UNAVAILABLE(macCatalyst);
/// The glyph at the index, and whether the index is within the glyphs.
- (NSGlyph)glyphAtIndex:(NSUInteger)glyphIndex isValidIndex:(nullable BOOL *)isValidIndex API_UNAVAILABLE(macCatalyst);
/// The glyph at the index.
- (NSGlyph)glyphAtIndex:(NSUInteger)glyphIndex API_UNAVAILABLE(macCatalyst);
/// The rectangles around the characters on each of their lines; the array stays valid until the next call.
- (nullable NSRectArray)rectArrayForCharacterRange:(NSRange)charRange withinSelectedCharacterRange:(NSRange)selCharRange inTextContainer:(nonnull NSTextContainer *)container rectCount:(nonnull NSUInteger *)rectCount API_UNAVAILABLE(macCatalyst);
/// The rectangles around the glyphs on each of their lines; the array stays valid until the next call.
- (nullable NSRectArray)rectArrayForGlyphRange:(NSRange)glyphRange withinSelectedGlyphRange:(NSRange)selGlyphRange inTextContainer:(nonnull NSTextContainer *)container rectCount:(nonnull NSUInteger *)rectCount API_UNAVAILABLE(macCatalyst);
/// Inserts glyphs for the character at the glyph index.
- (void)insertGlyphs:(nonnull const NSGlyph *)glyphs length:(NSUInteger)length forStartingGlyphAtIndex:(NSUInteger)glyphIndex characterIndex:(NSUInteger)charIndex API_UNAVAILABLE(macCatalyst);
/// Inserts one glyph for the character at the glyph index.
- (void)insertGlyph:(NSGlyph)glyph atGlyphIndex:(NSUInteger)glyphIndex characterIndex:(NSUInteger)charIndex API_UNAVAILABLE(macCatalyst);
/// Puts another glyph at the index.
- (void)replaceGlyphAtIndex:(NSUInteger)glyphIndex withGlyph:(NSGlyph)newGlyph API_UNAVAILABLE(macCatalyst);
/// Removes the glyphs.
- (void)deleteGlyphsInRange:(NSRange)glyphRange API_UNAVAILABLE(macCatalyst);
/// Sets the character a glyph stands for.
- (void)setCharacterIndex:(NSUInteger)charIndex forGlyphAtIndex:(NSUInteger)glyphIndex API_UNAVAILABLE(macCatalyst);
/// Sets a glyph attribute; only whether it is non-zero is kept.
- (void)setIntAttribute:(NSInteger)attributeTag value:(NSInteger)val forGlyphAtIndex:(NSUInteger)glyphIndex API_UNAVAILABLE(macCatalyst);
/// Makes the glyphs be generated again when layout is next dropped.
- (void)invalidateGlyphsOnLayoutInvalidationForGlyphRange:(NSRange)glyphRange NS_SWIFT_NAME(invalidateGlyphs(onLayoutInvalidationForGlyphRange:)) API_UNAVAILABLE(macCatalyst);
/// Fills the buffers that are given with the glyphs of the range and returns how many there are.
- (NSUInteger)getGlyphsInRange:(NSRange)glyphRange glyphs:(nullable NSGlyph *)glyphBuffer characterIndexes:(nullable NSUInteger *)charIndexBuffer glyphInscriptions:(nullable NSGlyphInscription *)inscribeBuffer elasticBits:(nullable BOOL *)elasticBuffer NS_SWIFT_NAME(getGlyphs(in:glyphs:characterIndexes:glyphInscriptions:elasticBits:)) API_UNAVAILABLE(macCatalyst);
/// Fills the buffers that are given with the glyphs of the range and returns how many there are.
- (NSUInteger)getGlyphsInRange:(NSRange)glyphRange glyphs:(nullable NSGlyph *)glyphBuffer characterIndexes:(nullable NSUInteger *)charIndexBuffer glyphInscriptions:(nullable NSGlyphInscription *)inscribeBuffer elasticBits:(nullable BOOL *)elasticBuffer bidiLevels:(nullable unsigned char *)bidiLevelBuffer NS_SWIFT_NAME(getGlyphs(in:glyphs:characterIndexes:glyphInscriptions:elasticBits:bidiLevels:)) API_UNAVAILABLE(macCatalyst);
/// Fills the buffer with the glyphs of the range and returns how many there are.
- (NSUInteger)getGlyphs:(nullable NSGlyph *)glyphArray range:(NSRange)glyphRange API_UNAVAILABLE(macCatalyst);
/// Drops the layout of the characters; the softness makes no difference here.
- (void)invalidateLayoutForCharacterRange:(NSRange)charRange isSoft:(BOOL)flag actualCharacterRange:(nullable NSRangePointer)actualCharRange API_UNAVAILABLE(macCatalyst);
/// Takes an edit of the text, as processEditingForTextStorage: does.
- (void)textStorage:(nonnull NSTextStorage *)str edited:(NSTextStorageEditedOptions)editedMask range:(NSRange)newCharRange changeInLength:(NSInteger)delta invalidatedRange:(NSRange)invalidatedCharRange API_UNAVAILABLE(macCatalyst);
/// Records where each run of glyphs starts in its line, until layout is dropped.
- (void)setLocations:(nonnull NSPointArray)locations startingGlyphIndexes:(nonnull NSUInteger *)glyphIndexes count:(NSUInteger)count forGlyphRange:(NSRange)glyphRange API_UNAVAILABLE(macCatalyst);
/// Draws glyphs packed two bytes each, high byte first, from the point.
- (void)showPackedGlyphs:(nonnull char *)glyphs length:(NSUInteger)glyphLen glyphRange:(NSRange)glyphRange atPoint:(NSPoint)point font:(nonnull NSFont *)font color:(nonnull NSColor *)color printingAdjustment:(NSSize)printingAdjustment API_UNAVAILABLE(macCatalyst);
/// Draws the glyphs at the positions, in the graphics context.
- (void)showCGGlyphs:(nonnull const CGGlyph *)glyphs positions:(nonnull const NSPoint *)positions count:(NSUInteger)glyphCount font:(nonnull NSFont *)font matrix:(nonnull NSAffineTransform *)textMatrix attributes:(nonnull NSDictionary<NSAttributedStringKey,id> *)attributes inContext:(nonnull NSGraphicsContext *)graphicsContext API_UNAVAILABLE(macCatalyst);
/// The glyph generator; the shared one unless set.
@property(strong) NSGlyphGenerator * _Nonnull glyphGenerator API_UNAVAILABLE(macCatalyst);

@end

/// What a layout manager's delegate hears. Every method is optional.
@protocol NSLayoutManagerDelegate <NSObject>
@optional
/// Layout was dropped.
- (void)layoutManagerDidInvalidateLayout:(NSLayoutManager *)sender;
/// Layout of a container is done; `layoutFinishedFlag` is yes when the text ended in it.
- (void)layoutManager:(NSLayoutManager *)layoutManager didCompleteLayoutForTextContainer:(nullable NSTextContainer *)textContainer atEnd:(BOOL)layoutFinishedFlag;
/// A container's size changed.
- (void)layoutManager:(NSLayoutManager *)layoutManager textContainer:(NSTextContainer *)textContainer didChangeGeometryFromSize:(NSSize)oldSize;
@optional
- (NSUInteger)layoutManager:(nonnull NSLayoutManager *)layoutManager shouldGenerateGlyphs:(nonnull const CGGlyph *)glyphs properties:(nonnull const NSGlyphProperty *)props characterIndexes:(nonnull const NSUInteger *)charIndexes font:(nonnull NSFont *)aFont forGlyphRange:(NSRange)glyphRange;
- (CGFloat)layoutManager:(nonnull NSLayoutManager *)layoutManager lineSpacingAfterGlyphAtIndex:(NSUInteger)glyphIndex withProposedLineFragmentRect:(NSRect)rect;
- (CGFloat)layoutManager:(nonnull NSLayoutManager *)layoutManager paragraphSpacingBeforeGlyphAtIndex:(NSUInteger)glyphIndex withProposedLineFragmentRect:(NSRect)rect;
- (CGFloat)layoutManager:(nonnull NSLayoutManager *)layoutManager paragraphSpacingAfterGlyphAtIndex:(NSUInteger)glyphIndex withProposedLineFragmentRect:(NSRect)rect;
- (NSControlCharacterAction)layoutManager:(nonnull NSLayoutManager *)layoutManager shouldUseAction:(NSControlCharacterAction)action forControlCharacterAtIndex:(NSUInteger)charIndex;
- (BOOL)layoutManager:(nonnull NSLayoutManager *)layoutManager shouldBreakLineByWordBeforeCharacterAtIndex:(NSUInteger)charIndex;
- (BOOL)layoutManager:(nonnull NSLayoutManager *)layoutManager shouldBreakLineByHyphenatingBeforeCharacterAtIndex:(NSUInteger)charIndex;
- (NSRect)layoutManager:(nonnull NSLayoutManager *)layoutManager boundingBoxForControlGlyphAtIndex:(NSUInteger)glyphIndex forTextContainer:(nonnull NSTextContainer *)textContainer proposedLineFragment:(NSRect)proposedRect glyphPosition:(NSPoint)glyphPosition characterIndex:(NSUInteger)charIndex;
- (BOOL)layoutManager:(nonnull NSLayoutManager *)layoutManager shouldSetLineFragmentRect:(inout nonnull NSRect *)lineFragmentRect lineFragmentUsedRect:(inout nonnull NSRect *)lineFragmentUsedRect baselineOffset:(inout nonnull CGFloat *)baselineOffset inTextContainer:(nonnull NSTextContainer *)textContainer forGlyphRange:(NSRange)glyphRange;
- (nullable NSDictionary<NSAttributedStringKey,id> *)layoutManager:(nonnull NSLayoutManager *)layoutManager shouldUseTemporaryAttributes:(nonnull NSDictionary<NSAttributedStringKey,id> *)attrs forDrawingToScreen:(BOOL)toScreen atCharacterIndex:(NSUInteger)charIndex effectiveRange:(nullable NSRangePointer)effectiveCharRange;
@end

#endif

NS_ASSUME_NONNULL_END
