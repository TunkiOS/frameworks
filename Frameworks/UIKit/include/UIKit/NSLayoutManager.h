#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

NS_ASSUME_NONNULL_BEGIN

/// How a line under or through text is drawn: its style in the low byte, its pattern in the next, and whether it skips spaces.
typedef NS_OPTIONS(NSInteger, NSUnderlineStyle) {
    /// No line.
    NSUnderlineStyleNone = 0x00,
    /// One thin line.
    NSUnderlineStyleSingle NS_SWIFT_NAME(single) = 0x01,
    /// One thick line.
    NSUnderlineStyleThick NS_SWIFT_NAME(thick) API_AVAILABLE(macos(10.0), ios(7.0), tvos(9.0), watchos(2.0), visionos(1.0)) = 0x02,
    /// Two thin lines.
    NSUnderlineStyleDouble NS_SWIFT_NAME(double) API_AVAILABLE(macos(10.0), ios(7.0), tvos(9.0), watchos(2.0), visionos(1.0)) = 0x09,
    /// An unbroken line.
    NSUnderlineStylePatternSolid API_AVAILABLE(macos(10.0), ios(7.0), tvos(9.0), watchos(2.0), visionos(1.0)) = 0x0000,
    /// A dotted line.
    NSUnderlineStylePatternDot API_AVAILABLE(macos(10.0), ios(7.0), tvos(9.0), watchos(2.0), visionos(1.0)) = 0x0100,
    /// A dashed line.
    NSUnderlineStylePatternDash API_AVAILABLE(macos(10.0), ios(7.0), tvos(9.0), watchos(2.0), visionos(1.0)) = 0x0200,
    /// Dashes and dots in turn.
    NSUnderlineStylePatternDashDot API_AVAILABLE(macos(10.0), ios(7.0), tvos(9.0), watchos(2.0), visionos(1.0)) = 0x0300,
    /// A dash and two dots in turn.
    NSUnderlineStylePatternDashDotDot API_AVAILABLE(macos(10.0), ios(7.0), tvos(9.0), watchos(2.0), visionos(1.0)) = 0x0400,
    /// Only under words, not the spaces between them.
    NSUnderlineStyleByWord API_AVAILABLE(macos(10.0), ios(7.0), tvos(9.0), watchos(2.0), visionos(1.0)) = 0x8000,
} API_AVAILABLE(macos(10.0), ios(6.0), tvos(9.0), watchos(2.0), visionos(1.0));

/// The older name of an unbroken line's pattern.
static const NSUnderlineStyle NSUnderlinePatternSolid API_DEPRECATED_WITH_REPLACEMENT("NSUnderlineStylePatternSolid", macos(10.0, API_TO_BE_DEPRECATED), ios(7.0, API_TO_BE_DEPRECATED), watchos(2.0, API_TO_BE_DEPRECATED), tvos(9.0, API_TO_BE_DEPRECATED), visionos(1.0, 1.0)) = NSUnderlineStylePatternSolid;
/// The older name of the dotted pattern.
static const NSUnderlineStyle NSUnderlinePatternDot API_DEPRECATED_WITH_REPLACEMENT("NSUnderlineStylePatternDot", macos(10.0, API_TO_BE_DEPRECATED), ios(7.0, API_TO_BE_DEPRECATED), watchos(2.0, API_TO_BE_DEPRECATED), tvos(9.0, API_TO_BE_DEPRECATED), visionos(1.0, 1.0)) = NSUnderlineStylePatternDot;
/// The older name of the dashed pattern.
static const NSUnderlineStyle NSUnderlinePatternDash API_DEPRECATED_WITH_REPLACEMENT("NSUnderlineStylePatternDash", macos(10.0, API_TO_BE_DEPRECATED), ios(7.0, API_TO_BE_DEPRECATED), watchos(2.0, API_TO_BE_DEPRECATED), tvos(9.0, API_TO_BE_DEPRECATED), visionos(1.0, 1.0)) = NSUnderlineStylePatternDash;
/// The older name of the dash-dot pattern.
static const NSUnderlineStyle NSUnderlinePatternDashDot API_DEPRECATED_WITH_REPLACEMENT("NSUnderlineStylePatternDashDot", macos(10.0, API_TO_BE_DEPRECATED), ios(7.0, API_TO_BE_DEPRECATED), watchos(2.0, API_TO_BE_DEPRECATED), tvos(9.0, API_TO_BE_DEPRECATED), visionos(1.0, 1.0)) = NSUnderlineStylePatternDashDot;
/// The older name of the dash-dot-dot pattern.
static const NSUnderlineStyle NSUnderlinePatternDashDotDot API_DEPRECATED_WITH_REPLACEMENT("NSUnderlineStylePatternDashDotDot", macos(10.0, API_TO_BE_DEPRECATED), ios(7.0, API_TO_BE_DEPRECATED), watchos(2.0, API_TO_BE_DEPRECATED), tvos(9.0, API_TO_BE_DEPRECATED), visionos(1.0, 1.0)) = NSUnderlineStylePatternDashDotDot;
/// The older name of underlining words only.
static const NSUnderlineStyle NSUnderlineByWord API_DEPRECATED_WITH_REPLACEMENT("NSUnderlineStyleByWord", macos(10.0, API_TO_BE_DEPRECATED), ios(7.0, API_TO_BE_DEPRECATED), watchos(2.0, API_TO_BE_DEPRECATED), tvos(9.0, API_TO_BE_DEPRECATED), visionos(1.0, 1.0)) = NSUnderlineStyleByWord;


@class NSLayoutManager;
@protocol NSLayoutManagerDelegate;
@class NSParagraphStyle, NSTextContainer, NSTextStorage, UIColor, UIFont;

/// Which way lines run in a container.
typedef NS_ENUM(NSInteger, NSTextLayoutOrientation) {
    /// Lines run across, from side to side.
    NSTextLayoutOrientationHorizontal = 0,
    /// Lines run down, from top to bottom.
    NSTextLayoutOrientationVertical = 1,
} API_AVAILABLE(macos(10.0), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(NSLayoutManager.TextLayoutOrientation);

/// An object that lays text out in a direction.
API_AVAILABLE(macos(10.0), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@protocol NSTextLayoutOrientationProvider
/// The direction its lines run.
@property (readonly, NS_NONATOMIC_IOSONLY) NSTextLayoutOrientation layoutOrientation API_AVAILABLE(macos(10.7), ios(7.0));
@end

/// What a glyph is, as the layout manager treats it.
typedef NS_OPTIONS(NSInteger, NSGlyphProperty) {
    /// A glyph that takes no space and is not drawn.
    NSGlyphPropertyNull = (1 << 0),
    /// A glyph standing for a control character.
    NSGlyphPropertyControlCharacter = (1 << 1),
    /// A glyph, such as a space, whose width may change when lines are justified.
    NSGlyphPropertyElastic = (1 << 2),
    /// A glyph that combines with the glyph before it, such as an accent.
    NSGlyphPropertyNonBaseCharacter = (1 << 3),
} API_AVAILABLE(macos(10.11), ios(7.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(NSLayoutManager.GlyphProperty);

/// What the layout manager does at a control character.
typedef NS_OPTIONS(NSInteger, NSControlCharacterAction) {
    /// The character takes no space.
    NSControlCharacterActionZeroAdvancement = (1 << 0),
    /// The character is treated as a space.
    NSControlCharacterActionWhitespace = (1 << 1),
    /// The character is treated as a tab.
    NSControlCharacterActionHorizontalTab = (1 << 2),
    /// The character ends the line.
    NSControlCharacterActionLineBreak = (1 << 3),
    /// The character ends the paragraph.
    NSControlCharacterActionParagraphBreak = (1 << 4),
    /// The character moves the text to the next container.
    NSControlCharacterActionContainerBreak = (1 << 5),
} API_AVAILABLE(macos(10.11), ios(7.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(NSLayoutManager.ControlCharacterAction);

/// Turns the text of a text storage into lines inside text containers. It
/// counts one glyph for each UTF-16 unit of the text, so glyph and character
/// indexes are the same. Layout is made when a position or size is asked for
/// and dropped when the text or a container changes. A line is as tall as its
/// tallest font asks (see `defaultLineHeightForFont:`), starts after the
/// container's padding and breaks at the container's width.
API_AVAILABLE(macos(10.0), ios(7.0)) API_UNAVAILABLE(watchos)
@interface NSLayoutManager : NSObject <NSSecureCoding>
/// Makes a layout manager with no text and no containers.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Reads a layout manager from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// The containers the text flows through, in order.
@property (readonly, NS_NONATOMIC_IOSONLY) NSArray<NSTextContainer *> *textContainers;
/// Adds a container after the others.
- (void)addTextContainer:(NSTextContainer *)container;
/// Adds a container at the position.
- (void)insertTextContainer:(NSTextContainer *)container atIndex:(NSUInteger)index;
/// Removes the container at the position; its text moves on to the next.
- (void)removeTextContainerAtIndex:(NSUInteger)index;
/// A container's size changed: its layout and those after it are dropped.
- (void)textContainerChangedGeometry:(NSTextContainer *)container;
/// The delegate, not retained.
@property (nullable, weak, NS_NONATOMIC_IOSONLY) id <NSLayoutManagerDelegate> delegate;
/// Whether invisible characters such as spaces are drawn with a mark. Kept; nothing is marked here.
@property (NS_NONATOMIC_IOSONLY) BOOL showsInvisibleCharacters;
/// Whether control characters are drawn with a mark. Kept; nothing is marked here.
@property (NS_NONATOMIC_IOSONLY) BOOL showsControlCharacters;
/// Whether the leading of the fonts counts in the height of a line. Yes to begin with.
@property (NS_NONATOMIC_IOSONLY) BOOL usesFontLeading;
/// Whether layout may skip text it does not need. Kept; layout here is always contiguous.
@property (NS_NONATOMIC_IOSONLY) BOOL allowsNonContiguousLayout API_AVAILABLE(macos(10.5), ios(7.0));
/// Whether layout has holes. Never.
@property (readonly, NS_NONATOMIC_IOSONLY) BOOL hasNonContiguousLayout API_AVAILABLE(macos(10.5), ios(7.0));
/// Whether layout is cut short for text that would take too long; no to begin with.
@property BOOL limitsLayoutForSuspiciousContents API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0)) API_UNAVAILABLE(watchos);
/// Whether words may be hyphenated at the end of a line. Kept.
@property BOOL usesDefaultHyphenation API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos);
/// Drops the layout of the characters, as the text changed there by `delta` units in length.
- (void)invalidateGlyphsForCharacterRange:(NSRange)charRange changeInLength:(NSInteger)delta actualCharacterRange:(nullable NSRangePointer)actualCharRange;
/// Drops the layout of the characters and what follows.
- (void)invalidateLayoutForCharacterRange:(NSRange)charRange actualCharacterRange:(nullable NSRangePointer)actualCharRange API_AVAILABLE(macos(10.5), ios(7.0));
/// Asks the text views that show the characters to redraw.
- (void)invalidateDisplayForCharacterRange:(NSRange)charRange;
/// Asks the text views that show the glyphs to redraw.
- (void)invalidateDisplayForGlyphRange:(NSRange)glyphRange;
/// The text storage changed: its edit is taken into the layout and the views are told.
- (void)processEditingForTextStorage:(NSTextStorage *)textStorage edited:(NSTextStorageEditActions)editMask range:(NSRange)newCharRange changeInLength:(NSInteger)delta invalidatedRange:(NSRange)invalidatedCharRange API_AVAILABLE(macos(10.11), ios(7.0));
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
- (void)ensureLayoutForBoundingRect:(CGRect)bounds inTextContainer:(NSTextContainer *)container;
/// Puts the glyphs, with their properties and characters, in place of the glyphs of the range.
- (void)setGlyphs:(const CGGlyph *)glyphs properties:(const NSGlyphProperty *)props characterIndexes:(const NSUInteger *)charIndexes font:(UIFont *)aFont forGlyphRange:(NSRange)glyphRange API_AVAILABLE(macos(10.11), ios(7.0));
/// The number of glyphs: one for each UTF-16 unit of the text.
@property (readonly, NS_NONATOMIC_IOSONLY) NSUInteger numberOfGlyphs;
/// The glyph at the index, and whether the index is within the glyphs; 0 outside.
- (CGGlyph)CGGlyphAtIndex:(NSUInteger)glyphIndex isValidIndex:(nullable BOOL *)isValidIndex API_AVAILABLE(macos(10.11), ios(7.0));
/// The glyph at the index: the font's glyph for its character unless one was set.
- (CGGlyph)CGGlyphAtIndex:(NSUInteger)glyphIndex API_AVAILABLE(macos(10.11), ios(7.0));
/// Whether the index is within the glyphs.
- (BOOL)isValidGlyphIndex:(NSUInteger)glyphIndex API_AVAILABLE(macosx(10.0), ios(7.0), tvos(9.0)) API_UNAVAILABLE(watchos);
/// The glyph's property: control character for tabs and line breaks, elastic for spaces, none otherwise.
- (NSGlyphProperty)propertyForGlyphAtIndex:(NSUInteger)glyphIndex API_AVAILABLE(macos(10.5), ios(7.0));
/// The index of the character a glyph stands for: the glyph's own index.
- (NSUInteger)characterIndexForGlyphAtIndex:(NSUInteger)glyphIndex;
/// The index of the glyph of a character: the character's own index.
- (NSUInteger)glyphIndexForCharacterAtIndex:(NSUInteger)charIndex;
/// Fills the buffers that are given with the glyphs of the range and returns how many there are.
- (NSUInteger)getGlyphsInRange:(NSRange)glyphRange glyphs:(nullable CGGlyph *)glyphBuffer properties:(nullable NSGlyphProperty *)props characterIndexes:(nullable NSUInteger *)charIndexBuffer bidiLevels:(nullable unsigned char *)bidiLevelBuffer API_AVAILABLE(macos(10.5), ios(7.0)) NS_SWIFT_NAME(getGlyphs(in:glyphs:properties:characterIndexes:bidiLevels:));
/// Records that the glyphs are laid out in the container, until layout is dropped.
- (void)setTextContainer:(NSTextContainer *)container forGlyphRange:(NSRange)glyphRange;
/// Records the rectangles of the line of the glyphs, until layout is dropped.
- (void)setLineFragmentRect:(CGRect)fragmentRect forGlyphRange:(NSRange)glyphRange usedRect:(CGRect)usedRect;
/// Records the rectangles of the extra line, until layout is dropped.
- (void)setExtraLineFragmentRect:(CGRect)fragmentRect usedRect:(CGRect)usedRect textContainer:(NSTextContainer *)container;
/// Records where the glyphs start in their line, until layout is dropped.
- (void)setLocation:(CGPoint)location forStartOfGlyphRange:(NSRange)glyphRange;
/// Sets whether the glyph is left undrawn.
- (void)setNotShownAttribute:(BOOL)flag forGlyphAtIndex:(NSUInteger)glyphIndex;
/// Sets whether the glyph reaches outside its line's rectangle.
- (void)setDrawsOutsideLineFragment:(BOOL)flag forGlyphAtIndex:(NSUInteger)glyphIndex;
/// Sets the size the attachment glyphs of the range take.
- (void)setAttachmentSize:(CGSize)attachmentSize forGlyphRange:(NSRange)glyphRange;
/// The index of the first character not yet laid out, and of its glyph.
- (void)getFirstUnlaidCharacterIndex:(nullable NSUInteger *)charIndex glyphIndex:(nullable NSUInteger *)glyphIndex;
/// The index of the first character not yet laid out.
- (NSUInteger)firstUnlaidCharacterIndex;
/// The index of the first glyph not yet laid out.
- (NSUInteger)firstUnlaidGlyphIndex;
/// The container the glyph is laid out in, and the range of glyphs in it that share its line, or nil.
- (nullable NSTextContainer *)textContainerForGlyphAtIndex:(NSUInteger)glyphIndex effectiveRange:(nullable NSRangePointer)effectiveGlyphRange NS_SWIFT_NAME(textContainer(forGlyphAt:effectiveRange:));
/// The same, with a choice of laying out first: when `flag` is yes, nothing is laid out for it.
- (nullable NSTextContainer *)textContainerForGlyphAtIndex:(NSUInteger)glyphIndex effectiveRange:(nullable NSRangePointer)effectiveGlyphRange withoutAdditionalLayout:(BOOL)flag API_AVAILABLE(macos(10.0), ios(9.0)) NS_SWIFT_NAME(textContainer(forGlyphAt:effectiveRange:withoutAdditionalLayout:));
/// The rectangle that holds all the lines laid out in the container, with the paddings.
- (CGRect)usedRectForTextContainer:(NSTextContainer *)container;
/// The rectangle of the line that holds the glyph: as wide as the container, and as tall as the line.
- (CGRect)lineFragmentRectForGlyphAtIndex:(NSUInteger)glyphIndex effectiveRange:(nullable NSRangePointer)effectiveGlyphRange NS_SWIFT_NAME(lineFragmentRect(forGlyphAt:effectiveRange:));
/// The same, with a choice of laying out first.
- (CGRect)lineFragmentRectForGlyphAtIndex:(NSUInteger)glyphIndex effectiveRange:(nullable NSRangePointer)effectiveGlyphRange withoutAdditionalLayout:(BOOL)flag API_AVAILABLE(macos(10.0), ios(9.0)) NS_SWIFT_NAME(lineFragmentRect(forGlyphAt:effectiveRange:withoutAdditionalLayout:));
/// The part of the line's rectangle its text takes, with the paddings.
- (CGRect)lineFragmentUsedRectForGlyphAtIndex:(NSUInteger)glyphIndex effectiveRange:(nullable NSRangePointer)effectiveGlyphRange NS_SWIFT_NAME(lineFragmentUsedRect(forGlyphAt:effectiveRange:));
/// The same, with a choice of laying out first.
- (CGRect)lineFragmentUsedRectForGlyphAtIndex:(NSUInteger)glyphIndex effectiveRange:(nullable NSRangePointer)effectiveGlyphRange withoutAdditionalLayout:(BOOL)flag API_AVAILABLE(macos(10.0), ios(9.0)) NS_SWIFT_NAME(lineFragmentUsedRect(forGlyphAt:effectiveRange:withoutAdditionalLayout:));
/// The rectangle of the empty line after the last one, when the text is empty or ends with a line break; empty otherwise.
@property (readonly, NS_NONATOMIC_IOSONLY) CGRect extraLineFragmentRect;
/// The part of that rectangle its text would take.
@property (readonly, NS_NONATOMIC_IOSONLY) CGRect extraLineFragmentUsedRect;
/// The container that holds the extra line, or nil.
@property (nullable, readonly, NS_NONATOMIC_IOSONLY) NSTextContainer *extraLineFragmentTextContainer;
/// Where the glyph sits in its line's rectangle: x from the start of the glyph, y at the baseline.
- (CGPoint)locationForGlyphAtIndex:(NSUInteger)glyphIndex NS_SWIFT_NAME(location(forGlyphAt:));
/// Whether the glyph is left undrawn: yes for tabs and line breaks unless set.
- (BOOL)notShownAttributeForGlyphAtIndex:(NSUInteger)glyphIndex NS_SWIFT_NAME(notShownAttribute(forGlyphAt:));
/// Whether the glyph reaches outside its line's rectangle; no unless set.
- (BOOL)drawsOutsideLineFragmentForGlyphAtIndex:(NSUInteger)glyphIndex NS_SWIFT_NAME(drawsOutsideLineFragment(forGlyphAt:));
/// The size set for an attachment glyph; (-1, -1) when none was.
- (CGSize)attachmentSizeForGlyphAtIndex:(NSUInteger)glyphIndex NS_SWIFT_NAME(attachmentSize(forGlyphAt:));
/// The glyphs an ellipsis stands for in the glyph's line; none, at NSNotFound, as lines here are not truncated.
- (NSRange)truncatedGlyphRangeInLineFragmentForGlyphAtIndex:(NSUInteger)glyphIndex API_AVAILABLE(macos(10.11), ios(7.0)) NS_SWIFT_NAME(truncatedGlyphRange(inLineFragmentForGlyphAt:));
/// The glyphs of the characters, which are the same range here. `actualCharRange` is set to the range itself.
- (NSRange)glyphRangeForCharacterRange:(NSRange)charRange actualCharacterRange:(nullable NSRangePointer)actualCharRange;
/// The characters of the glyphs.
- (NSRange)characterRangeForGlyphRange:(NSRange)glyphRange actualGlyphRange:(nullable NSRangePointer)actualGlyphRange;
/// The glyphs laid out in the container.
- (NSRange)glyphRangeForTextContainer:(NSTextContainer *)container;
/// The glyphs around the index up to a tab, a line break or the end of the line.
- (NSRange)rangeOfNominallySpacedGlyphsContainingIndex:(NSUInteger)glyphIndex;
/// The rectangle around the glyphs in the container: from the first glyph's left to the right edge of the container's text area on the lines before the last, plus the extra line when the range reaches the end.
- (CGRect)boundingRectForGlyphRange:(NSRange)glyphRange inTextContainer:(NSTextContainer *)container;
/// The glyphs in the lines that the rectangle touches.
- (NSRange)glyphRangeForBoundingRect:(CGRect)bounds inTextContainer:(NSTextContainer *)container;
/// The same, without laying out first.
- (NSRange)glyphRangeForBoundingRectWithoutAdditionalLayout:(CGRect)bounds inTextContainer:(NSTextContainer *)container;
/// The index of the glyph at the point in the container, and how far through the glyph the point is (0 at its left edge, 1 at its right).
- (NSUInteger)glyphIndexForPoint:(CGPoint)point inTextContainer:(NSTextContainer *)container fractionOfDistanceThroughGlyph:(nullable CGFloat *)partialFraction;
/// The index of the glyph at the point.
- (NSUInteger)glyphIndexForPoint:(CGPoint)point inTextContainer:(NSTextContainer *)container;
/// How far through the glyph under the point the point is, from 0 to 1.
- (CGFloat)fractionOfDistanceThroughGlyphForPoint:(CGPoint)point inTextContainer:(NSTextContainer *)container;
/// The index of the character nearest the point, and how far between the insertion points either side of it the point is.
- (NSUInteger)characterIndexForPoint:(CGPoint)point inTextContainer:(NSTextContainer *)container fractionOfDistanceBetweenInsertionPoints:(nullable CGFloat *)partialFraction;
/// The insertion points of the character's line, before each character and after the last, as positions in the container; returns how many.
- (NSUInteger)getLineFragmentInsertionPointsForCharacterAtIndex:(NSUInteger)charIndex alternatePositions:(BOOL)aFlag inDisplayOrder:(BOOL)dFlag positions:(nullable CGFloat *)positions characterIndexes:(nullable NSUInteger *)charIndexes NS_SWIFT_NAME(getLineFragmentInsertionPoints(forCharacterAt:alternatePositions:inDisplayOrder:positions:characterIndexes:));
/// Hands the block each line that holds glyphs of the range, top to bottom.
- (void)enumerateLineFragmentsForGlyphRange:(NSRange)glyphRange usingBlock:(void (^)(CGRect rect, CGRect usedRect, NSTextContainer *textContainer, NSRange glyphRange, BOOL *stop))block API_AVAILABLE(macos(10.11), ios(7.0));
/// Hands the block the rectangle around the glyphs on each of their lines, as a selection is drawn.
- (void)enumerateEnclosingRectsForGlyphRange:(NSRange)glyphRange withinSelectedGlyphRange:(NSRange)selectedRange inTextContainer:(NSTextContainer *)textContainer usingBlock:(void (^)(CGRect rect, BOOL *stop))block API_AVAILABLE(macos(10.11), ios(7.0));
/// Draws the backgrounds of the glyphs (the background color attribute), with the container's origin at the point.
- (void)drawBackgroundForGlyphRange:(NSRange)glyphsToShow atPoint:(CGPoint)origin;
/// Draws the glyphs, with the container's origin at the point.
- (void)drawGlyphsForGlyphRange:(NSRange)glyphsToShow atPoint:(CGPoint)origin;
/// Draws the glyphs at the positions with the font and the color of the attributes.
- (void)showCGGlyphs:(const CGGlyph *)glyphs positions:(const CGPoint *)positions count:(NSInteger)glyphCount font:(UIFont *)font textMatrix:(CGAffineTransform)textMatrix attributes:(NSDictionary<NSAttributedStringKey, id> *)attributes inContext:(CGContextRef)CGContext API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos);
/// Fills the rectangles with the color in the current graphics context.
- (void)fillBackgroundRectArray:(const CGRect *)rectArray count:(NSUInteger)rectCount forCharacterRange:(NSRange)charRange color:(UIColor *)color API_AVAILABLE(macos(10.6), ios(7.0));
/// Draws an underline of the style under the glyphs, below the baseline of their line.
- (void)drawUnderlineForGlyphRange:(NSRange)glyphRange underlineType:(NSUnderlineStyle)underlineVal baselineOffset:(CGFloat)baselineOffset lineFragmentRect:(CGRect)lineRect lineFragmentGlyphRange:(NSRange)lineGlyphRange containerOrigin:(CGPoint)containerOrigin;
/// Works out the baseline of the line and draws the underline.
- (void)underlineGlyphRange:(NSRange)glyphRange underlineType:(NSUnderlineStyle)underlineVal lineFragmentRect:(CGRect)lineRect lineFragmentGlyphRange:(NSRange)lineGlyphRange containerOrigin:(CGPoint)containerOrigin;
/// Draws a line of the style through the middle of the glyphs' x-height.
- (void)drawStrikethroughForGlyphRange:(NSRange)glyphRange strikethroughType:(NSUnderlineStyle)strikethroughVal baselineOffset:(CGFloat)baselineOffset lineFragmentRect:(CGRect)lineRect lineFragmentGlyphRange:(NSRange)lineGlyphRange containerOrigin:(CGPoint)containerOrigin;
/// Works out the baseline of the line and draws the strikethrough.
- (void)strikethroughGlyphRange:(NSRange)glyphRange strikethroughType:(NSUnderlineStyle)strikethroughVal lineFragmentRect:(CGRect)lineRect lineFragmentGlyphRange:(NSRange)lineGlyphRange containerOrigin:(CGPoint)containerOrigin;
@end

/// What a layout manager's delegate hears. Every method is optional.
API_UNAVAILABLE(watchos)
@protocol NSLayoutManagerDelegate <NSObject>
@optional
/// Lets the delegate change the glyphs made for a range of characters; returns how many glyphs it set itself, or 0 to keep the layout manager's.
- (NSUInteger)layoutManager:(NSLayoutManager *)layoutManager shouldGenerateGlyphs:(const CGGlyph *)glyphs properties:(const NSGlyphProperty *)props characterIndexes:(const NSUInteger *)charIndexes font:(UIFont *)aFont forGlyphRange:(NSRange)glyphRange API_AVAILABLE(macos(10.11), ios(7.0));
/// The space the delegate wants after the line that ends with the glyph.
- (CGFloat)layoutManager:(NSLayoutManager *)layoutManager lineSpacingAfterGlyphAtIndex:(NSUInteger)glyphIndex withProposedLineFragmentRect:(CGRect)rect API_AVAILABLE(macos(10.11), ios(7.0));
/// The space the delegate wants before the paragraph that starts with the glyph.
- (CGFloat)layoutManager:(NSLayoutManager *)layoutManager paragraphSpacingBeforeGlyphAtIndex:(NSUInteger)glyphIndex withProposedLineFragmentRect:(CGRect)rect API_AVAILABLE(macos(10.11), ios(7.0));
/// The space the delegate wants after the paragraph that ends with the glyph.
- (CGFloat)layoutManager:(NSLayoutManager *)layoutManager paragraphSpacingAfterGlyphAtIndex:(NSUInteger)glyphIndex withProposedLineFragmentRect:(CGRect)rect API_AVAILABLE(macos(10.11), ios(7.0));
/// Lets the delegate choose what is done at a control character.
- (NSControlCharacterAction)layoutManager:(NSLayoutManager *)layoutManager shouldUseAction:(NSControlCharacterAction)action forControlCharacterAtIndex:(NSUInteger)charIndex API_AVAILABLE(macos(10.11), ios(7.0));
/// Whether a line may break at a word boundary before the character.
- (BOOL)layoutManager:(NSLayoutManager *)layoutManager shouldBreakLineByWordBeforeCharacterAtIndex:(NSUInteger)charIndex API_AVAILABLE(macos(10.11), ios(7.0));
/// Whether a line may break with a hyphen before the character.
- (BOOL)layoutManager:(NSLayoutManager *)layoutManager shouldBreakLineByHyphenatingBeforeCharacterAtIndex:(NSUInteger)charIndex API_AVAILABLE(macos(10.11), ios(7.0));
/// Lets the delegate size the glyph drawn for a control character.
- (CGRect)layoutManager:(NSLayoutManager *)layoutManager boundingBoxForControlGlyphAtIndex:(NSUInteger)glyphIndex forTextContainer:(NSTextContainer *)textContainer proposedLineFragment:(CGRect)proposedRect glyphPosition:(CGPoint)glyphPosition characterIndex:(NSUInteger)charIndex API_AVAILABLE(macos(10.11), ios(7.0));
/// Lets the delegate change a line's rectangles and baseline; returns whether it did.
- (BOOL)layoutManager:(NSLayoutManager *)layoutManager shouldSetLineFragmentRect:(inout CGRect *)lineFragmentRect lineFragmentUsedRect:(inout CGRect *)lineFragmentUsedRect baselineOffset:(inout CGFloat *)baselineOffset inTextContainer:(NSTextContainer *)textContainer forGlyphRange:(NSRange)glyphRange API_AVAILABLE(macos(10.11), ios(9.0));
/// Layout was dropped.
- (void)layoutManagerDidInvalidateLayout:(NSLayoutManager *)sender API_AVAILABLE(macos(10.0), ios(7.0));
/// Layout of a container is done; `layoutFinishedFlag` is yes when the text ended in it.
- (void)layoutManager:(NSLayoutManager *)layoutManager didCompleteLayoutForTextContainer:(nullable NSTextContainer *)textContainer atEnd:(BOOL)layoutFinishedFlag API_AVAILABLE(macos(10.0), ios(7.0));
/// A container's size changed.
- (void)layoutManager:(NSLayoutManager *)layoutManager textContainer:(NSTextContainer *)textContainer didChangeGeometryFromSize:(CGSize)oldSize API_AVAILABLE(macos(10.11), ios(7.0));
@end
/// Older names for the control character actions.
enum { NSControlCharacterZeroAdvancementAction API_DEPRECATED_WITH_REPLACEMENT("NSControlCharacterActionZeroAdvancement", ios(7.0, 9.0)) API_UNAVAILABLE(visionos, watchos) = NSControlCharacterActionZeroAdvancement, NSControlCharacterWhitespaceAction API_DEPRECATED_WITH_REPLACEMENT("NSControlCharacterActionWhitespace", ios(7.0, 9.0)) API_UNAVAILABLE(visionos, watchos) = NSControlCharacterActionWhitespace, NSControlCharacterHorizontalTabAction API_DEPRECATED_WITH_REPLACEMENT("NSControlCharacterActionHorizontalTab", ios(7.0, 9.0)) API_UNAVAILABLE(visionos, watchos) = NSControlCharacterActionHorizontalTab, NSControlCharacterLineBreakAction API_DEPRECATED_WITH_REPLACEMENT("NSControlCharacterActionLineBreak", ios(7.0, 9.0)) API_UNAVAILABLE(visionos, watchos) = NSControlCharacterActionLineBreak, NSControlCharacterParagraphBreakAction API_DEPRECATED_WITH_REPLACEMENT("NSControlCharacterActionParagraphBreak", ios(7.0, 9.0)) API_UNAVAILABLE(visionos, watchos) = NSControlCharacterActionParagraphBreak, NSControlCharacterContainerBreakAction API_DEPRECATED_WITH_REPLACEMENT("NSControlCharacterActionContainerBreak", ios(7.0, 9.0)) API_UNAVAILABLE(visionos, watchos) = NSControlCharacterActionContainerBreak } API_UNAVAILABLE(watchos);

/// Members of the layout manager that are deprecated.
@interface NSLayoutManager (NSLayoutManagerDeprecated)
/// The glyph at the index, and whether the index is within the glyphs.
- (CGGlyph)glyphAtIndex:(NSUInteger)glyphIndex isValidIndex:(nullable BOOL *)isValidIndex API_UNAVAILABLE(watchos);
/// The glyph at the index.
- (CGGlyph)glyphAtIndex:(NSUInteger)glyphIndex API_UNAVAILABLE(watchos);
/// How eagerly words are hyphenated, from 0 to 1; 0 by default.
@property CGFloat hyphenationFactor API_DEPRECATED("Please use usesDefaultHyphenation or -[NSParagraphStyle hyphenationFactor] instead.", macos(10.0, 10.15), ios(7.0, 13.0), tvos(9.0, 13.0)) API_UNAVAILABLE(visionos, watchos) API_UNAVAILABLE(macCatalyst);
/// Draws the glyphs at the positions, in the graphics context.
- (void)showCGGlyphs:(const CGGlyph *)glyphs positions:(const CGPoint *)positions count:(NSUInteger)glyphCount font:(UIFont *)font matrix:(CGAffineTransform)textMatrix attributes:(NSDictionary<NSAttributedStringKey, id> *)attributes inContext:(CGContextRef)graphicsContext API_DEPRECATED_WITH_REPLACEMENT("showCGGlyphs:positions:count:font:textMatrix:attributes:inContext:", macos(10.7, 10.15), ios(7.0, 13.0), tvos(9.0, 13.0)) API_UNAVAILABLE(visionos, watchos) API_UNAVAILABLE(macCatalyst);
@end

@interface NSLayoutManager (UnretainedReferences)
/// The text, not retained.
@property (nullable, assign, NS_NONATOMIC_IOSONLY) NSTextStorage *textStorage API_AVAILABLE(macos(10.0), ios(7.0), tvos(9.0));
@end

NS_ASSUME_NONNULL_END
