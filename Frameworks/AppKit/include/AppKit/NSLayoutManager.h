#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSTextStorage.h>
#import <AppKit/NSTextContainer.h>

@class NSTypesetter;
@class NSTextView;
@class NSFont;

NS_ASSUME_NONNULL_BEGIN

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
/// The text view of the first container, not retained.
@property (nullable, readonly, assign) NSTextView *firstTextView;
/// The text view showing the start of the selection: the first container's.
@property (nullable, readonly, assign) NSTextView *textViewForBeginningOfSelection;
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

NS_ASSUME_NONNULL_END
