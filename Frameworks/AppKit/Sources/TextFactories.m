#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

// Factories written in Objective-C, so that Swift sees them as initializers
// as it does the system's, and so that each makes an instance of the class it
// is sent to where the class can have subclasses. The glyph info and font
// collection factories hand on to the Swift bodies behind the private
// selectors declared here.

NS_ASSUME_NONNULL_BEGIN

@interface NSGlyphInfo (FactoryBodies)
+ (nullable NSGlyphInfo *)_compatGlyphInfoWithCGGlyph:(CGGlyph)glyph forFont:(NSFont *)font baseString:(NSString *)string;
+ (nullable NSGlyphInfo *)_compatGlyphInfoWithGlyphName:(NSString *)glyphName forFont:(NSFont *)font baseString:(NSString *)string;
+ (nullable NSGlyphInfo *)_compatGlyphInfoWithGlyph:(NSGlyph)glyph forFont:(NSFont *)font baseString:(NSString *)string;
+ (nullable NSGlyphInfo *)_compatGlyphInfoWithCharacterIdentifier:(NSUInteger)cid collection:(NSCharacterCollection)characterCollection baseString:(NSString *)string;
@end

@implementation NSGlyphInfo (NSGlyphInfoFactories)

+ (nullable NSGlyphInfo *)glyphInfoWithCGGlyph:(CGGlyph)glyph forFont:(NSFont *)font baseString:(NSString *)string {
    return [NSGlyphInfo _compatGlyphInfoWithCGGlyph:glyph forFont:font baseString:string];
}

+ (nullable NSGlyphInfo *)glyphInfoWithGlyphName:(NSString *)glyphName forFont:(NSFont *)font baseString:(NSString *)string {
    return [NSGlyphInfo _compatGlyphInfoWithGlyphName:glyphName forFont:font baseString:string];
}

+ (nullable NSGlyphInfo *)glyphInfoWithGlyph:(NSGlyph)glyph forFont:(NSFont *)font baseString:(NSString *)string {
    return [NSGlyphInfo _compatGlyphInfoWithGlyph:glyph forFont:font baseString:string];
}

+ (nullable NSGlyphInfo *)glyphInfoWithCharacterIdentifier:(NSUInteger)cid collection:(NSCharacterCollection)characterCollection baseString:(NSString *)string {
    return [NSGlyphInfo _compatGlyphInfoWithCharacterIdentifier:cid collection:characterCollection baseString:string];
}

@end

@interface NSFontCollection (FactoryBodies)
+ (NSFontCollection *)_compatFontCollectionWithDescriptors:(NSArray<NSFontDescriptor *> *)queryDescriptors;
+ (nullable NSFontCollection *)_compatFontCollectionWithLocale:(NSLocale *)locale;
+ (nullable NSFontCollection *)_compatFontCollectionWithName:(NSFontCollectionName)name;
+ (nullable NSFontCollection *)_compatFontCollectionWithName:(NSFontCollectionName)name visibility:(NSFontCollectionVisibility)visibility;
@end

@interface NSMutableFontCollection (FactoryBodies)
+ (NSMutableFontCollection *)_compatMutableFontCollectionWithDescriptors:(NSArray<NSFontDescriptor *> *)queryDescriptors;
+ (NSMutableFontCollection *)_compatMutableFontCollectionWithLocale:(NSLocale *)locale;
+ (nullable NSMutableFontCollection *)_compatMutableFontCollectionWithName:(NSFontCollectionName)name visibility:(NSFontCollectionVisibility)visibility;
@end

@implementation NSFontCollection (NSFontCollectionFactories)

+ (NSFontCollection *)fontCollectionWithDescriptors:(NSArray<NSFontDescriptor *> *)queryDescriptors {
    return [NSFontCollection _compatFontCollectionWithDescriptors:queryDescriptors];
}

+ (nullable NSFontCollection *)fontCollectionWithLocale:(NSLocale *)locale {
    return [NSFontCollection _compatFontCollectionWithLocale:locale];
}

+ (nullable NSFontCollection *)fontCollectionWithName:(NSFontCollectionName)name {
    return [NSFontCollection _compatFontCollectionWithName:name];
}

+ (nullable NSFontCollection *)fontCollectionWithName:(NSFontCollectionName)name visibility:(NSFontCollectionVisibility)visibility {
    return [NSFontCollection _compatFontCollectionWithName:name visibility:visibility];
}

@end

@implementation NSMutableFontCollection (NSMutableFontCollectionFactories)

+ (NSMutableFontCollection *)fontCollectionWithDescriptors:(NSArray<NSFontDescriptor *> *)queryDescriptors {
    return [NSMutableFontCollection _compatMutableFontCollectionWithDescriptors:queryDescriptors];
}

+ (NSMutableFontCollection *)fontCollectionWithLocale:(NSLocale *)locale {
    return [NSMutableFontCollection _compatMutableFontCollectionWithLocale:locale];
}

+ (nullable NSMutableFontCollection *)fontCollectionWithName:(NSFontCollectionName)name {
    return [self fontCollectionWithName:name visibility:NSFontCollectionVisibilityProcess | NSFontCollectionVisibilityUser | NSFontCollectionVisibilityComputer];
}

+ (nullable NSMutableFontCollection *)fontCollectionWithName:(NSFontCollectionName)name visibility:(NSFontCollectionVisibility)visibility {
    return [NSMutableFontCollection _compatMutableFontCollectionWithName:name visibility:visibility];
}

@end

@implementation NSTextListElement (NSTextListElementFactories)

// QUIRK: empty contents are as none here, though not in the initializer. With no marker attributes and no children
// either, the system answers nil, though that is declared as never nil; here it is an item that stands for nothing.
// Observed on macOS 27.0.1, pinned by TextKit2Tests.
+ (instancetype)textListElementWithContents:(NSAttributedString *)contents markerAttributes:(nullable NSDictionary<NSAttributedStringKey, id> *)markerAttributes textList:(NSTextList *)textList childElements:(nullable NSArray<NSTextListElement *> *)children {
    return [[self alloc] initWithParentElement:nil textList:textList contents:contents.length > 0 ? contents : nil markerAttributes:markerAttributes childElements:children];
}

// An item holding the children; at a nesting level past zero, that many items
// with no contents go between, each holding the next, so the children sit one
// level further down for each. Observed on macOS 27.0.1, pinned by
// TextKit2Tests.
+ (nullable instancetype)textListElementWithChildElements:(NSArray<NSTextListElement *> *)children textList:(NSTextList *)textList nestingLevel:(NSInteger)nestingLevel {
    if (children.count == 0 || nestingLevel < 0) return nil;
    NSArray<NSTextListElement *> *inner = children;
    for (NSInteger level = 0; level < nestingLevel; level++) {
        inner = @[[[NSTextListElement alloc] initWithParentElement:nil textList:textList contents:nil markerAttributes:nil childElements:inner]];
    }
    return [[self alloc] initWithParentElement:nil textList:textList contents:nil markerAttributes:nil childElements:inner];
}

@end

@interface NSTextView (FactoryBodies)
- (void)_compatAdoptTextLayoutManager;
@end

@implementation NSTextView (NSTextViewFactories)

- (instancetype)initUsingTextLayoutManager:(BOOL)usingTextLayoutManager {
    self = [self initWithFrame:NSZeroRect];
    if (self != nil && usingTextLayoutManager) {
        [self _compatAdoptTextLayoutManager];
    }
    return self;
}

+ (instancetype)textViewUsingTextLayoutManager:(BOOL)usingTextLayoutManager {
    return [[self alloc] initUsingTextLayoutManager:usingTextLayoutManager];
}

+ (instancetype)fieldEditor {
    NSTextView *view = [[self alloc] initWithFrame:NSZeroRect];
    view.fieldEditor = YES;
    return view;
}

/// A scroll view with a vertical scroller holding a text view of this class that fills its width and grows down.
+ (NSScrollView *)_compatScrollableTextViewRich:(BOOL)rich {
    NSScrollView *scrollView = [[NSScrollView alloc] initWithFrame:NSZeroRect];
    scrollView.hasVerticalScroller = YES;
    NSTextView *view = [[self alloc] initWithFrame:NSZeroRect];
    view.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
    view.richText = rich;
    scrollView.documentView = view;
    return scrollView;
}

+ (NSScrollView *)scrollableDocumentContentTextView {
    return [self _compatScrollableTextViewRich:YES];
}

+ (NSScrollView *)scrollablePlainDocumentContentTextView {
    return [self _compatScrollableTextViewRich:NO];
}

@end

@interface NSFont (FactoryBodies)
+ (nullable NSFont *)_compatFontWithName:(NSString *)fontName matrix:(const CGFloat *)fontMatrix;
@end

@implementation NSFont (NSFontFactories)

+ (nullable NSFont *)fontWithName:(NSString *)fontName matrix:(const CGFloat *)fontMatrix {
    return [NSFont _compatFontWithName:fontName matrix:fontMatrix];
}

@end

NS_ASSUME_NONNULL_END

#endif
