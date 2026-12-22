#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

NS_ASSUME_NONNULL_BEGIN

@class NSFont, NSTextTab, NSLayoutManager, NSTextContainer, NSParagraphStyle;

/// The object a layout manager lays lines out with. Programs subclass it
/// and give it to their layout managers. Layout managers here lay out text
/// themselves; a typesetter works out lines for whole paragraphs when asked,
/// and reaches the glyphs and the recorded layout through the layout manager.
@interface NSTypesetter : NSObject
/// Whether the leading of fonts is added between lines; yes by default.
@property BOOL usesFontLeading;
/// The behavior version followed; the 10.4 behavior by default.
@property NSTypesetterBehavior typesetterBehavior;
/// How eagerly words are hyphenated, from 0 (never) to 1; 0 by default.
@property float hyphenationFactor;
/// The space left empty at each end of a line; 0 by default.
@property CGFloat lineFragmentPadding;
/// Whether text is ordered by the Unicode bidirectional algorithm; yes by default.
@property BOOL bidiProcessingEnabled;
/// The shared concrete typesetter.
@property (class, readonly, strong) __kindof NSTypesetter *sharedSystemTypesetter NS_SWIFT_NAME(sharedSystemTypesetter);
/// The shared concrete typesetter, whatever the behavior.
+ (id)sharedSystemTypesetterForBehavior:(NSTypesetterBehavior)behavior;
/// The 10.4 behavior.
@property (class, readonly) NSTypesetterBehavior defaultTypesetterBehavior;
/// The font to lay out in place of the font: the font itself, as screen fonts are not substituted.
- (nonnull NSFont *)substituteFontForFont:(nonnull NSFont *)originalFont NS_SWIFT_NAME(substituteFont(for:));
/// The first tab stop of the current paragraph past the location and no further than the maximum, whichever the direction; nil when there is none.
- (nullable NSTextTab *)textTabForGlyphLocation:(CGFloat)glyphLocation writingDirection:(NSWritingDirection)direction maxLocation:(CGFloat)maxLocation;
/// Sets the glyphs of the paragraph being laid out and of its separator.
- (void)setParagraphGlyphRange:(NSRange)paragraphRange separatorGlyphRange:(NSRange)paragraphSeparatorRange;
/// The glyphs of the paragraph being laid out, its separator left out.
@property(readonly) NSRange paragraphGlyphRange;
/// The glyphs of the paragraph's separator; empty at the end of the text.
@property(readonly) NSRange paragraphSeparatorGlyphRange;
/// The characters of the paragraph being laid out, its separator left out.
@property(readonly) NSRange paragraphCharacterRange;
/// The characters of the paragraph's separator.
@property(readonly) NSRange paragraphSeparatorCharacterRange;
/// Lays the paragraph out in lines from the origin, moves the origin below its last line and gives the glyph after its separator.
- (NSUInteger)layoutParagraphAtPoint:(nonnull NSPointPointer)lineFragmentOrigin;
/// Called as a paragraph's layout begins; does nothing here.
- (void)beginParagraph;
/// Called as a paragraph's layout ends; does nothing here.
- (void)endParagraph;
/// Called as a line begins; does nothing here.
- (void)beginLineWithGlyphAtIndex:(NSUInteger)glyphIndex NS_SWIFT_NAME(beginLine(withGlyphAt:));
/// Called as a line ends; does nothing here.
- (void)endLineWithGlyphRange:(NSRange)lineGlyphRange;
/// The line spacing of the glyph's paragraph.
- (CGFloat)lineSpacingAfterGlyphAtIndex:(NSUInteger)glyphIndex withProposedLineFragmentRect:(NSRect)rect NS_SWIFT_NAME(lineSpacing(afterGlyphAt:withProposedLineFragmentRect:));
/// The space before the glyph's paragraph.
- (CGFloat)paragraphSpacingBeforeGlyphAtIndex:(NSUInteger)glyphIndex withProposedLineFragmentRect:(NSRect)rect NS_SWIFT_NAME(paragraphSpacing(beforeGlyphAt:withProposedLineFragmentRect:));
/// The space after the glyph's paragraph.
- (CGFloat)paragraphSpacingAfterGlyphAtIndex:(NSUInteger)glyphIndex withProposedLineFragmentRect:(NSRect)rect NS_SWIFT_NAME(paragraphSpacing(afterGlyphAt:withProposedLineFragmentRect:));
/// The rectangles of a line holding only a paragraph separator: the container's width and the font's line height, and a used width of the padding at both ends.
- (void)getLineFragmentRect:(nonnull NSRectPointer)lineFragmentRect usedRect:(nonnull NSRectPointer)lineFragmentUsedRect forParagraphSeparatorGlyphRange:(NSRange)paragraphSeparatorGlyphRange atProposedOrigin:(NSPoint)lineOrigin;
/// The attributes the empty line after a final paragraph separator is laid out with: those of the last character, its font at least.
@property(readonly, copy) NSDictionary<NSAttributedStringKey,id> * _Nonnull attributesForExtraLineFragment;
/// The paragraph style of the paragraph being laid out.
@property(readonly, copy, nullable) NSParagraphStyle *currentParagraphStyle;
/// Marks glyphs to be laid out again whatever their neighbors; nothing is kept here.
- (void)setHardInvalidation:(BOOL)flag forGlyphRange:(NSRange)glyphRange;
/// Lays out the paragraph from the glyph to its separator, whatever the number of lines, and gives the glyph after it.
- (void)layoutGlyphsInLayoutManager:(nonnull NSLayoutManager *)layoutManager startingAtGlyphIndex:(NSUInteger)startGlyphIndex maxNumberOfLineFragments:(NSUInteger)maxNumLines nextGlyphIndex:(nonnull NSUInteger *)nextGlyph;
/// Lays out the paragraph from the start of the range to its separator, whatever the number of lines, and gives the characters laid out.
- (NSRange)layoutCharactersInRange:(NSRange)characterRange forLayoutManager:(nonnull NSLayoutManager *)layoutManager maximumNumberOfLineFragments:(NSUInteger)maxNumLines API_AVAILABLE(macos(10.5));
/// The change to glyph spacing for printing; none.
+ (NSSize)printingAdjustmentInLayoutManager:(nonnull NSLayoutManager *)layoutMgr forNominallySpacedGlyphRange:(NSRange)nominallySpacedGlyphsRange packedGlyphs:(nonnull const unsigned char *)packedGlyphs count:(NSUInteger)packedGlyphsCount;
/// How far the baseline sits above the bottom of the glyph's line: the font's line height less its baseline offset.
- (CGFloat)baselineOffsetInLayoutManager:(nonnull NSLayoutManager *)layoutMgr glyphIndex:(NSUInteger)glyphIndex;
@end

/// References the system declares as not retained (assign). Here each reads nil once its object is gone.
@interface NSTypesetter (UnretainedReferences)
/// The text being laid out, not retained.
@property(assign, nullable) NSAttributedString *attributedString;
/// The layout manager being laid out for, not retained.
@property(readonly, assign, nullable) NSLayoutManager *layoutManager;
/// The layout manager's containers.
@property(readonly, assign, nullable) NSArray<NSTextContainer *> *textContainers;
/// The container the paragraph being laid out goes in.
@property(readonly, assign, nullable) NSTextContainer *currentTextContainer;
@end

/// Points a subclass may override to change layout as it happens.
@interface NSTypesetter (NSLayoutPhaseInterface)
/// Called before a line's rectangles are recorded, to change them; does nothing here.
- (void)willSetLineFragmentRect:(nonnull NSRectPointer)lineRect forGlyphRange:(NSRange)glyphRange usedRect:(nonnull NSRectPointer)usedRect baselineOffset:(nonnull CGFloat *)baselineOffset;
/// Whether a line may break by word before the character; yes.
- (BOOL)shouldBreakLineByWordBeforeCharacterAtIndex:(NSUInteger)charIndex NS_SWIFT_NAME(shouldBreakLine(byWordBeforeCharacterAt:));
/// Whether a line may break with a hyphen before the character; yes.
- (BOOL)shouldBreakLineByHyphenatingBeforeCharacterAtIndex:(NSUInteger)charIndex NS_SWIFT_NAME(shouldBreakLine(byHyphenatingBeforeCharacterAt:));
/// The hyphenation factor of the glyph's paragraph, or the typesetter's when the paragraph has none.
- (float)hyphenationFactorForGlyphAtIndex:(NSUInteger)glyphIndex NS_SWIFT_NAME(hyphenationFactor(forGlyphAt:));
/// The hyphen drawn at a break: U+2010.
- (UTF32Char)hyphenCharacterForGlyphAtIndex:(NSUInteger)glyphIndex NS_SWIFT_NAME(hyphenCharacter(forGlyphAt:));
/// The space a control glyph takes; none.
- (NSRect)boundingBoxForControlGlyphAtIndex:(NSUInteger)glyphIndex forTextContainer:(nonnull NSTextContainer *)textContainer proposedLineFragment:(NSRect)proposedRect glyphPosition:(NSPoint)glyphPosition characterIndex:(NSUInteger)charIndex NS_SWIFT_NAME(boundingBox(forControlGlyphAt:for:proposedLineFragment:glyphPosition:characterIndex:));
@end

/// The typesetter's access to the glyphs and layout it records, through the layout manager.
@interface NSTypesetter (NSGlyphStorageInterface)
/// The characters of the glyphs, from the layout manager.
- (NSRange)characterRangeForGlyphRange:(NSRange)glyphRange actualGlyphRange:(nullable NSRangePointer)actualGlyphRange;
/// The glyphs of the characters, from the layout manager.
- (NSRange)glyphRangeForCharacterRange:(NSRange)charRange actualCharacterRange:(nullable NSRangePointer)actualCharRange;
/// The rectangles of a line from a proposed one: cut to the current container, with the paragraph spacing before and after and the line spacing added to its height; the used rectangle leaves the spacing before and after out.
- (void)getLineFragmentRect:(null_unspecified NSRectPointer)lineFragmentRect usedRect:(null_unspecified NSRectPointer)lineFragmentUsedRect remainingRect:(null_unspecified NSRectPointer)remainingRect forStartingGlyphAtIndex:(NSUInteger)startingGlyphIndex proposedRect:(NSRect)proposedRect lineSpacing:(CGFloat)lineSpacing paragraphSpacingBefore:(CGFloat)paragraphSpacingBefore paragraphSpacingAfter:(CGFloat)paragraphSpacingAfter;
/// Records a line's rectangles in the layout manager.
- (void)setLineFragmentRect:(NSRect)fragmentRect forGlyphRange:(NSRange)glyphRange usedRect:(NSRect)usedRect baselineOffset:(CGFloat)baselineOffset;
/// Hides or shows the glyphs in the layout manager.
- (void)setNotShownAttribute:(BOOL)flag forGlyphRange:(NSRange)glyphRange;
/// Marks the glyphs in the layout manager as drawing outside their line.
- (void)setDrawsOutsideLineFragment:(BOOL)flag forGlyphRange:(NSRange)glyphRange;
/// Places the run of glyphs in the layout manager; the advancements are not kept.
- (void)setLocation:(NSPoint)location withAdvancements:(null_unspecified const CGFloat *)advancements forStartOfGlyphRange:(NSRange)glyphRange;
/// Records the size of an attachment in the layout manager.
- (void)setAttachmentSize:(NSSize)attachmentSize forGlyphRange:(NSRange)glyphRange;
/// Records the bidirectional levels of the glyphs; nothing is kept here.
- (void)setBidiLevels:(null_unspecified const uint8_t *)levels forGlyphRange:(NSRange)glyphRange;
@end

/// The older control character and glyph access.
@interface NSTypesetter (NSTypesetter_Deprecated)
/// What a control character does to layout: tabs, line and paragraph breaks and container breaks, and no advance for anything else.
- (NSTypesetterControlCharacterAction)actionForControlCharacterAtIndex:(NSUInteger)charIndex;
/// Copies glyphs and what goes with them from the layout manager.
- (NSUInteger)getGlyphsInRange:(NSRange)glyphsRange glyphs:(null_unspecified NSGlyph *)glyphBuffer characterIndexes:(null_unspecified NSUInteger *)charIndexBuffer glyphInscriptions:(null_unspecified NSGlyphInscription *)inscribeBuffer elasticBits:(null_unspecified BOOL *)elasticBuffer bidiLevels:(null_unspecified unsigned char *)bidiLevelBuffer API_DEPRECATED("", macos(10.3,10.13)) NS_SWIFT_NAME(getGlyphs(in:glyphs:characterIndexes:glyphInscriptions:elasticBits:bidiLevels:));
/// Replaces the glyphs one for one in the layout manager.
- (void)substituteGlyphsInRange:(NSRange)glyphRange withGlyphs:(null_unspecified NSGlyph *)glyphs API_DEPRECATED("", macos(10.3,10.13));
/// Inserts a glyph in the layout manager.
- (void)insertGlyph:(NSGlyph)glyph atGlyphIndex:(NSUInteger)glyphIndex characterIndex:(NSUInteger)characterIndex API_DEPRECATED("", macos(10.3,10.13));
/// Removes glyphs from the layout manager.
- (void)deleteGlyphsInRange:(NSRange)glyphRange API_DEPRECATED("", macos(10.3,10.13));
@end

/// The concrete typesetter, one shared by every layout manager that is given no other.
@interface NSATSTypesetter : NSTypesetter
/// The shared typesetter, made the first time it is asked for.
@property (class, readonly, strong) NSATSTypesetter *sharedTypesetter;
@end

/// The line rectangle of the earliest versions of the typesetter, written in Objective-C as Swift cannot call it.
@interface NSATSTypesetter (NSPantherCompatibility)
/// The part of the proposed rectangle the current container leaves for text, swept by the paragraph's writing direction.
- (NSRect)lineFragmentRectForProposedRect:(NSRect)proposedRect remainingRect:(null_unspecified NSRectPointer)remainingRect API_DEPRECATED("", macos(10.3,10.4));
@end

/// The members the concrete typesetter declares again; it inherits them.
@interface NSATSTypesetter (NSPrimitiveInterface)
@property BOOL usesFontLeading;
@property NSTypesetterBehavior typesetterBehavior;
@property float hyphenationFactor;
@property CGFloat lineFragmentPadding;
- (nonnull NSFont *)substituteFontForFont:(nonnull NSFont *)originalFont NS_SWIFT_NAME(substituteFont(for:));
- (nullable NSTextTab *)textTabForGlyphLocation:(CGFloat)glyphLocation writingDirection:(NSWritingDirection)direction maxLocation:(CGFloat)maxLocation;
@property BOOL bidiProcessingEnabled;
@property(assign, nullable) NSAttributedString *attributedString;
- (void)setParagraphGlyphRange:(NSRange)paragraphRange separatorGlyphRange:(NSRange)paragraphSeparatorRange;
@property(readonly) NSRange paragraphGlyphRange;
@property(readonly) NSRange paragraphSeparatorGlyphRange;
- (NSUInteger)layoutParagraphAtPoint:(nonnull NSPoint *)lineFragmentOrigin;
- (CGFloat)lineSpacingAfterGlyphAtIndex:(NSUInteger)glyphIndex withProposedLineFragmentRect:(NSRect)rect NS_SWIFT_NAME(lineSpacing(afterGlyphAt:withProposedLineFragmentRect:));
- (CGFloat)paragraphSpacingBeforeGlyphAtIndex:(NSUInteger)glyphIndex withProposedLineFragmentRect:(NSRect)rect NS_SWIFT_NAME(paragraphSpacing(beforeGlyphAt:withProposedLineFragmentRect:));
- (CGFloat)paragraphSpacingAfterGlyphAtIndex:(NSUInteger)glyphIndex withProposedLineFragmentRect:(NSRect)rect NS_SWIFT_NAME(paragraphSpacing(afterGlyphAt:withProposedLineFragmentRect:));
@property(readonly, assign, nullable) NSLayoutManager *layoutManager;
@property(readonly, assign, nullable) NSTextContainer *currentTextContainer;
- (void)setHardInvalidation:(BOOL)flag forGlyphRange:(NSRange)glyphRange;
- (void)getLineFragmentRect:(nonnull NSRect *)lineFragmentRect usedRect:(nonnull NSRect *)lineFragmentUsedRect forParagraphSeparatorGlyphRange:(NSRange)paragraphSeparatorGlyphRange atProposedOrigin:(NSPoint)lineOrigin;
@end

/// The layout points the concrete typesetter declares again; it inherits them.
@interface NSATSTypesetter (NSLayoutPhaseInterface)
- (void)willSetLineFragmentRect:(nonnull NSRect *)lineRect forGlyphRange:(NSRange)glyphRange usedRect:(nonnull NSRect *)usedRect baselineOffset:(nonnull CGFloat *)baselineOffset;
- (BOOL)shouldBreakLineByWordBeforeCharacterAtIndex:(NSUInteger)charIndex NS_SWIFT_NAME(shouldBreakLine(byWordBeforeCharacterAt:));
- (BOOL)shouldBreakLineByHyphenatingBeforeCharacterAtIndex:(NSUInteger)charIndex NS_SWIFT_NAME(shouldBreakLine(byHyphenatingBeforeCharacterAt:));
- (float)hyphenationFactorForGlyphAtIndex:(NSUInteger)glyphIndex NS_SWIFT_NAME(hyphenationFactor(forGlyphAt:));
- (UTF32Char)hyphenCharacterForGlyphAtIndex:(NSUInteger)glyphIndex NS_SWIFT_NAME(hyphenCharacter(forGlyphAt:));
- (NSRect)boundingBoxForControlGlyphAtIndex:(NSUInteger)glyphIndex forTextContainer:(nonnull NSTextContainer *)textContainer proposedLineFragment:(NSRect)proposedRect glyphPosition:(NSPoint)glyphPosition characterIndex:(NSUInteger)charIndex NS_SWIFT_NAME(boundingBox(forControlGlyphAt:for:proposedLineFragment:glyphPosition:characterIndex:));
@end

/// The concrete typesetter's glyph access, without bidirectional levels.
@interface NSATSTypesetter (NSGlyphStorageInterface)
/// Copies glyphs and what goes with them from the layout manager.
- (NSUInteger)getGlyphsInRange:(NSRange)glyphsRange glyphs:(null_unspecified NSGlyph *)glyphBuffer characterIndexes:(null_unspecified NSUInteger *)charIndexBuffer glyphInscriptions:(null_unspecified NSGlyphInscription *)inscribeBuffer elasticBits:(null_unspecified BOOL *)elasticBuffer API_DEPRECATED("", macos(10.3,10.13));
@end

NS_ASSUME_NONNULL_END
