#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

// Text members the SDK deprecated before Swift could call them, or whose
// types Swift cannot name: the container's geometry by sweep and movement
// direction, which hands on to its size and its current line rectangle
// method, the text field's title with a mnemonic, the text view's switch
// of writing direction, its Quick Look items, whose protocol Swift cannot
// name here, and the spell checker's guesses for a word and forgetting.

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-implementations"

@implementation NSTextContainer (NSTextContainerDeprecated)

- (NSRect)lineFragmentRectForProposedRect:(NSRect)proposedRect sweepDirection:(NSLineSweepDirection)sweepDirection movementDirection:(NSLineMovementDirection)movementDirection remainingRect:(NSRectPointer)remainingRect {
    NSWritingDirection direction = sweepDirection == NSLineSweepLeft ? NSWritingDirectionRightToLeft : NSWritingDirectionLeftToRight;
    CGRect remaining = CGRectZero;
    CGRect fragment = [self lineFragmentRectForProposedRect:proposedRect atIndex:0 writingDirection:direction remainingRect:&remaining];
    if (remainingRect) *remainingRect = remaining;
    return fragment;
}

- (BOOL)containsPoint:(NSPoint)point {
    CGSize size = self.size;
    return NSPointInRect(point, NSMakeRect(0, 0, size.width, size.height));
}

@end

@implementation NSTextField (NSTextFieldDeprecated)

// QUIRK: the string is kept whole, ampersands and all (observed on macOS 27.0.1); pinned by
// TextKitMoreTests.
- (void)setTitleWithMnemonic:(NSString *)stringWithAmpersand {
    self.stringValue = stringWithAmpersand ?: @"";
}

@end

#pragma clang diagnostic pop

@implementation NSTextView (NSTextViewDeprecated)

/// QUIRK: paragraphs that are right to left become left to right, and any others right to left; observed on macOS 27.0.1,
/// pinned by TextViewCommandTests.
- (void)toggleBaseWritingDirection:(nullable id)sender {
    NSRange range = self.rangeForUserParagraphAttributeChange;
    NSTextStorage *storage = self.textStorage;
    if (range.location == NSNotFound || storage.length == 0) return;
    NSParagraphStyle *style = [storage attribute:NSParagraphStyleAttributeName atIndex:MIN(range.location, storage.length - 1) effectiveRange:NULL];
    BOOL rightToLeft = style.baseWritingDirection == NSWritingDirectionRightToLeft;
    [self setBaseWritingDirection:rightToLeft ? NSWritingDirectionLeftToRight : NSWritingDirectionRightToLeft range:range];
}

@end

@implementation NSTextView (NSQuickLookPreview)

- (void)toggleQuickLookPreviewPanel:(nullable id)sender {
}

- (NSArray<id<QLPreviewItem>> *)quickLookPreviewableItemsInRanges:(NSArray<NSValue *> *)ranges {
    return @[];
}

- (void)updateQuickLookPreviewPanel {
}

@end

@implementation NSSpellChecker (NSDeprecated)

- (null_unspecified NSArray *)guessesForWord:(null_unspecified NSString *)word {
    if (word == nil) return @[];
    return [self guessesForWordRange:NSMakeRange(0, word.length) inString:word language:nil inSpellDocumentWithTag:0] ?: @[];
}

- (void)forgetWord:(null_unspecified NSString *)word {
    if (word != nil) [self unlearnWord:word];
}

@end

#endif
