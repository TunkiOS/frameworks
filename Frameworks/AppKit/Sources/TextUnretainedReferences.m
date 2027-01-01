#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

// Accessors of text classes' properties that the system declares weak or
// assign and whose type a Swift implementation cannot give exactly. Each
// reads what the Swift class keeps weakly, through the private selectors
// declared below, so none of them reads a freed object.

@interface NSWritingToolsCoordinator (UnretainedStorage)
@property (nullable, readonly, weak) NSView *_compatWritingToolsView;
@end

@implementation NSWritingToolsCoordinator (UnretainedReferences)
- (NSView *)view { return self._compatWritingToolsView; }
@end
@interface NSTextElement (UnretainedStorage)
@property (nullable, readonly, weak) NSTextElement *_compatParentElement;
@end

@implementation NSTextElement (UnretainedReferences)
- (NSTextElement *)parentElement { return self._compatParentElement; }
@end

@interface NSTextLayoutFragment (UnretainedStorage)
@property (nullable, readonly, weak) NSTextLayoutManager *_compatFragmentLayoutManager;
@end

@implementation NSTextLayoutFragment (UnretainedReferences)

/// None: a fragment is the layout of an element. QUIRK: `init` answers nil rather than stopping the program; observed on
/// macOS 27.0.1, pinned by TextKit2Tests. Swift cannot override an initializer that never fails with one that does, so it is here.
- (instancetype)init {
    return nil;
}
- (NSTextLayoutManager *)textLayoutManager { return self._compatFragmentLayoutManager; }
@end

@implementation NSTextListElement (UnretainedReferences)
- (NSTextListElement *)parentElement {
    id parent = [super parentElement];
    return [parent isKindOfClass:[NSTextListElement class]] ? parent : nil;
}
@end

@interface NSTypesetter (UnretainedStorage)
@property (nullable, weak) NSAttributedString *_compatTypesetterText;
@property (nullable, readonly, weak) NSLayoutManager *_compatTypesetterLayoutManager;
@property (nullable, readonly, weak) NSTextContainer *_compatTypesetterContainer;
@end

@implementation NSTypesetter (UnretainedReferences)
- (NSAttributedString *)attributedString { return self._compatTypesetterText; }
- (void)setAttributedString:(NSAttributedString *)attributedString { self._compatTypesetterText = attributedString; }
- (NSLayoutManager *)layoutManager { return self._compatTypesetterLayoutManager; }
- (NSArray<NSTextContainer *> *)textContainers { return self._compatTypesetterLayoutManager.textContainers; }
- (NSTextContainer *)currentTextContainer { return self._compatTypesetterContainer; }
@end

// The concrete typesetter's own entries: the line rectangle of its first
// versions, which hands on to the current container, and glyph access
// without bidirectional levels, which hands on to the layout manager.
@implementation NSATSTypesetter (NSPantherCompatibility)
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-implementations"
- (NSRect)lineFragmentRectForProposedRect:(NSRect)proposedRect remainingRect:(NSRectPointer)remainingRect {
    NSTextContainer *container = self.currentTextContainer;
    if (!container) {
        if (remainingRect) *remainingRect = NSZeroRect;
        return proposedRect;
    }
    NSWritingDirection direction = self.currentParagraphStyle.baseWritingDirection;
    return [container lineFragmentRectForProposedRect:proposedRect atIndex:0 writingDirection:direction remainingRect:remainingRect];
}
#pragma clang diagnostic pop
@end

@implementation NSATSTypesetter (NSGlyphStorageInterface)
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-implementations"
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
- (NSUInteger)getGlyphsInRange:(NSRange)glyphsRange glyphs:(NSGlyph *)glyphBuffer characterIndexes:(NSUInteger *)charIndexBuffer glyphInscriptions:(NSGlyphInscription *)inscribeBuffer elasticBits:(BOOL *)elasticBuffer {
    return [self.layoutManager getGlyphsInRange:glyphsRange glyphs:glyphBuffer characterIndexes:charIndexBuffer glyphInscriptions:inscribeBuffer elasticBits:elasticBuffer];
}
#pragma clang diagnostic pop
@end
#endif
