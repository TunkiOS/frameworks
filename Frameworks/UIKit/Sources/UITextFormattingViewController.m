#import <UIKit/UIKit.h>

// The text formatting panel and its configuration. The panel is not
// available on Mac Catalyst, so these follow the documentation alone.

#pragma clang diagnostic ignored "-Wobjc-designated-initializers"

// The component keys. Their values are those of Constants.tsv.
UITextFormattingViewControllerComponentKey const UITextFormattingViewControllerFormattingStylesComponentKey = @"UITextFormattingViewControllerFormattingStylesComponent";
UITextFormattingViewControllerComponentKey const UITextFormattingViewControllerFontAttributesComponentKey = @"UITextFormattingViewControllerFontAttributesComponent";
UITextFormattingViewControllerComponentKey const UITextFormattingViewControllerFontPickerComponentKey = @"UITextFormattingViewControllerFontPickerComponent";
UITextFormattingViewControllerComponentKey const UITextFormattingViewControllerFontSizeComponentKey = @"UITextFormattingViewControllerFontSizeComponent";
UITextFormattingViewControllerComponentKey const UITextFormattingViewControllerFontPointSizeComponentKey = @"UITextFormattingViewControllerFontPointSizeComponent";
UITextFormattingViewControllerComponentKey const UITextFormattingViewControllerTextAlignmentComponentKey = @"UITextFormattingViewControllerTextAlignmentComponent";
UITextFormattingViewControllerComponentKey const UITextFormattingViewControllerTextAlignmentAndJustificationComponentKey = @"UITextFormattingViewControllerTextAlignmentAndJustificationComponent";
UITextFormattingViewControllerComponentKey const UITextFormattingViewControllerTextIndentationComponentKey = @"UITextFormattingViewControllerTextIndentationComponent";
UITextFormattingViewControllerComponentKey const UITextFormattingViewControllerLineHeightComponentKey = @"UITextFormattingViewControllerLineHeightComponent";
UITextFormattingViewControllerComponentKey const UITextFormattingViewControllerListStylesComponentKey = @"UITextFormattingViewControllerListStylesComponent";
UITextFormattingViewControllerComponentKey const UITextFormattingViewControllerTextColorComponentKey = @"UITextFormattingViewControllerTextColorComponent";
UITextFormattingViewControllerComponentKey const UITextFormattingViewControllerHighlightComponentKey = @"UITextFormattingViewControllerHighlightComponent";
UITextFormattingViewControllerComponentKey const UITextFormattingViewControllerHighlightPickerComponentKey = @"UITextFormattingViewControllerHighlightPickerComponent";

// The alignment, list and highlight names and the kinds of change, with the values of Constants.tsv too.
UITextFormattingViewControllerTextAlignment const UITextFormattingViewControllerTextAlignmentLeft = @"UITextFormattingViewControllerTextAlignmentLeft";
UITextFormattingViewControllerTextAlignment const UITextFormattingViewControllerTextAlignmentCenter = @"UITextFormattingViewControllerTextAlignmentCenter";
UITextFormattingViewControllerTextAlignment const UITextFormattingViewControllerTextAlignmentRight = @"UITextFormattingViewControllerTextAlignmentRight";
UITextFormattingViewControllerTextAlignment const UITextFormattingViewControllerTextAlignmentJustified = @"UITextFormattingViewControllerTextAlignmentJustified";
UITextFormattingViewControllerTextAlignment const UITextFormattingViewControllerTextAlignmentNatural = @"UITextFormattingViewControllerTextAlignmentNatural";
UITextFormattingViewControllerTextList const UITextFormattingViewControllerTextListDisc = @"UITextFormattingViewControllerTextListDisc";
UITextFormattingViewControllerTextList const UITextFormattingViewControllerTextListHyphen = @"UITextFormattingViewControllerTextListHyphen";
UITextFormattingViewControllerTextList const UITextFormattingViewControllerTextListDecimal = @"UITextFormattingViewControllerTextListDecimal";
UITextFormattingViewControllerTextList const UITextFormattingViewControllerTextListOther = @"UITextFormattingViewControllerTextListOther";
UITextFormattingViewControllerHighlight const UITextFormattingViewControllerHighlightDefault = @"UITextFormattingViewControllerHighlightDefault";
UITextFormattingViewControllerHighlight const UITextFormattingViewControllerHighlightPurple = @"UITextFormattingViewControllerHighlightPurple";
UITextFormattingViewControllerHighlight const UITextFormattingViewControllerHighlightPink = @"UITextFormattingViewControllerHighlightPink";
UITextFormattingViewControllerHighlight const UITextFormattingViewControllerHighlightOrange = @"UITextFormattingViewControllerHighlightOrange";
UITextFormattingViewControllerHighlight const UITextFormattingViewControllerHighlightMint = @"UITextFormattingViewControllerHighlightMint";
UITextFormattingViewControllerHighlight const UITextFormattingViewControllerHighlightBlue = @"UITextFormattingViewControllerHighlightBlue";
UITextFormattingViewControllerChangeType const UITextFormattingViewControllerUndefinedChangeType = @"UITextFormattingViewControllerUndefinedChange";
UITextFormattingViewControllerChangeType const UITextFormattingViewControllerSetBoldChangeType = @"UITextFormattingViewControllerSetBoldChange";
UITextFormattingViewControllerChangeType const UITextFormattingViewControllerRemoveBoldChangeType = @"UITextFormattingViewControllerRemoveBoldChange";
UITextFormattingViewControllerChangeType const UITextFormattingViewControllerSetItalicChangeType = @"UITextFormattingViewControllerSetItalicChange";
UITextFormattingViewControllerChangeType const UITextFormattingViewControllerRemoveItalicChangeType = @"UITextFormattingViewControllerRemoveItalicChange";
UITextFormattingViewControllerChangeType const UITextFormattingViewControllerSetUnderlineChangeType = @"UITextFormattingViewControllerSetUnderlineChange";
UITextFormattingViewControllerChangeType const UITextFormattingViewControllerRemoveUnderlineChangeType = @"UITextFormattingViewControllerRemoveUnderlineChange";
UITextFormattingViewControllerChangeType const UITextFormattingViewControllerSetStrikethroughChangeType = @"UITextFormattingViewControllerSetStrikethroughChange";
UITextFormattingViewControllerChangeType const UITextFormattingViewControllerRemoveStrikethroughChangeType = @"UITextFormattingViewControllerRemoveStrikethroughChange";
UITextFormattingViewControllerChangeType const UITextFormattingViewControllerFontChangeType = @"UITextFormattingViewControllerFontChange";
UITextFormattingViewControllerChangeType const UITextFormattingViewControllerFontSizeChangeType = @"UITextFormattingViewControllerFontSizeChange";
UITextFormattingViewControllerChangeType const UITextFormattingViewControllerIncreaseFontSizeChangeType = @"UITextFormattingViewControllerIncreaseFontSizeChange";
UITextFormattingViewControllerChangeType const UITextFormattingViewControllerDecreaseFontSizeChangeType = @"UITextFormattingViewControllerDecreaseFontSizeChange";
UITextFormattingViewControllerChangeType const UITextFormattingViewControllerTextColorChangeType = @"UITextFormattingViewControllerTextColorChange";
UITextFormattingViewControllerChangeType const UITextFormattingViewControllerLineHeightPointSizeChangeType = @"UITextFormattingViewControllerLineHeightPointSizeChange";
UITextFormattingViewControllerChangeType const UITextFormattingViewControllerIncreaseIndentationChangeType = @"UITextFormattingViewControllerIncreaseIndentationChange";
UITextFormattingViewControllerChangeType const UITextFormattingViewControllerDecreaseIndentationChangeType = @"UITextFormattingViewControllerDecreaseIndentationChange";
UITextFormattingViewControllerChangeType const UITextFormattingViewControllerFormattingStyleChangeType = @"UITextFormattingViewControllerFormattingStyleChange";
UITextFormattingViewControllerChangeType const UITextFormattingViewControllerTextListChangeType = @"UITextFormattingViewControllerTextListChange";
UITextFormattingViewControllerChangeType const UITextFormattingViewControllerTextAlignmentChangeType = @"UITextFormattingViewControllerTextAlignmentChange";
UITextFormattingViewControllerChangeType const UITextFormattingViewControllerHighlightChangeType = @"UITextFormattingViewControllerHighlightChange";

@implementation UITextFormattingViewControllerComponent

- (instancetype)initWithComponentKey:(UITextFormattingViewControllerComponentKey)componentKey preferredSize:(UITextFormattingViewControllerComponentSize)preferredSize {
    if ((self = [super init])) {
        _componentKey = [componentKey copy];
        _preferredSize = preferredSize;
    }
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    NSString *key = [coder decodeObjectOfClass:NSString.class forKey:@"componentKey"];
    if (key == nil) return nil;
    return [self initWithComponentKey:key preferredSize:[coder decodeIntegerForKey:@"preferredSize"]];
}

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:_componentKey forKey:@"componentKey"];
    [coder encodeInteger:_preferredSize forKey:@"preferredSize"];
}

+ (BOOL)supportsSecureCoding { return YES; }

- (id)copyWithZone:(NSZone *)zone { return self; }

- (BOOL)isEqual:(id)object {
    if (![object isKindOfClass:UITextFormattingViewControllerComponent.class]) return NO;
    UITextFormattingViewControllerComponent *other = object;
    return [_componentKey isEqual:other.componentKey] && _preferredSize == other.preferredSize;
}

- (NSUInteger)hash { return _componentKey.hash ^ (NSUInteger)_preferredSize; }

@end

@implementation UITextFormattingViewControllerComponentGroup

- (instancetype)initWithComponents:(NSArray<UITextFormattingViewControllerComponent *> *)components {
    if ((self = [super init])) _components = [components copy];
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    NSArray *components = [coder decodeArrayOfObjectsOfClass:UITextFormattingViewControllerComponent.class forKey:@"components"];
    return [self initWithComponents:components ?: @[]];
}

- (void)encodeWithCoder:(NSCoder *)coder { [coder encodeObject:_components forKey:@"components"]; }

+ (BOOL)supportsSecureCoding { return YES; }

- (id)copyWithZone:(NSZone *)zone { return self; }

- (BOOL)isEqual:(id)object {
    return [object isKindOfClass:UITextFormattingViewControllerComponentGroup.class] && [_components isEqual:[object components]];
}

- (NSUInteger)hash { return _components.hash; }

@end

@implementation UITextFormattingViewControllerFormattingStyle

- (instancetype)initWithStyleKey:(NSString *)styleKey title:(NSString *)string attributes:(NSDictionary<NSAttributedStringKey, id> *)attributes {
    if ((self = [super init])) {
        _styleKey = [styleKey copy];
        _title = [string copy];
        _attributes = [attributes copy];
    }
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    NSString *key = [coder decodeObjectOfClass:NSString.class forKey:@"styleKey"];
    NSString *title = [coder decodeObjectOfClass:NSString.class forKey:@"title"];
    NSDictionary *attributes = [coder decodeObjectOfClasses:[NSSet setWithObjects:NSDictionary.class, NSString.class, NSNumber.class, UIFont.class, UIColor.class, NSParagraphStyle.class, NSShadow.class, nil] forKey:@"attributes"];
    if (key == nil || title == nil) return nil;
    return [self initWithStyleKey:key title:title attributes:attributes ?: @{}];
}

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:_styleKey forKey:@"styleKey"];
    [coder encodeObject:_title forKey:@"title"];
    [coder encodeObject:_attributes forKey:@"attributes"];
}

+ (BOOL)supportsSecureCoding { return YES; }

- (id)copyWithZone:(NSZone *)zone { return self; }

- (BOOL)isEqual:(id)object {
    if (![object isKindOfClass:UITextFormattingViewControllerFormattingStyle.class]) return NO;
    UITextFormattingViewControllerFormattingStyle *other = object;
    return [_styleKey isEqual:other.styleKey] && [_title isEqual:other.title] && [_attributes isEqual:other.attributes];
}

- (NSUInteger)hash { return _styleKey.hash; }

@end

/// A component of a key at the automatic size. Unavailable where its class is.
API_UNAVAILABLE(macCatalyst)
static UITextFormattingViewControllerComponent *UIKitCompatComponent(UITextFormattingViewControllerComponentKey key) {
    return [[UITextFormattingViewControllerComponent alloc] initWithComponentKey:key preferredSize:UITextFormattingViewControllerComponentSizeAutomatic];
}

/// A group of components of keys. Unavailable where its class is.
API_UNAVAILABLE(macCatalyst)
static UITextFormattingViewControllerComponentGroup *UIKitCompatGroup(NSArray<NSString *> *keys) {
    NSMutableArray *components = [NSMutableArray array];
    for (NSString *key in keys) [components addObject:UIKitCompatComponent(key)];
    return [[UITextFormattingViewControllerComponentGroup alloc] initWithComponents:components];
}

@implementation UITextFormattingViewControllerConfiguration

- (instancetype)init {
    return [self initWithGroups:@[
        UIKitCompatGroup(@[ UITextFormattingViewControllerFormattingStylesComponentKey ]),
        UIKitCompatGroup(@[ UITextFormattingViewControllerFontAttributesComponentKey ]),
        UIKitCompatGroup(@[ UITextFormattingViewControllerFontPickerComponentKey, UITextFormattingViewControllerFontPointSizeComponentKey, UITextFormattingViewControllerTextColorComponentKey ]),
        UIKitCompatGroup(@[ UITextFormattingViewControllerTextAlignmentAndJustificationComponentKey, UITextFormattingViewControllerListStylesComponentKey ]),
    ]];
}

- (instancetype)initWithGroups:(NSArray<UITextFormattingViewControllerComponentGroup *> *)groups {
    if ((self = [super init])) _groups = [groups copy];
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    NSArray *groups = [coder decodeArrayOfObjectsOfClass:UITextFormattingViewControllerComponentGroup.class forKey:@"groups"];
    if (!(self = [self initWithGroups:groups ?: @[]])) return nil;
    _formattingStyles = [coder decodeArrayOfObjectsOfClass:UITextFormattingViewControllerFormattingStyle.class forKey:@"formattingStyles"];
    return self;
}

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:_groups forKey:@"groups"];
    [coder encodeObject:_formattingStyles forKey:@"formattingStyles"];
}

+ (BOOL)supportsSecureCoding { return YES; }

- (id)copyWithZone:(NSZone *)zone {
    UITextFormattingViewControllerConfiguration *copy = [[UITextFormattingViewControllerConfiguration alloc] initWithGroups:_groups];
    copy.formattingStyles = _formattingStyles;
    copy.fontPickerConfiguration = _fontPickerConfiguration;
    return copy;
}

@end

/// The alignment key of a paragraph alignment. Unavailable where the keys are.
API_UNAVAILABLE(macCatalyst)
static NSString *UIKitCompatAlignmentKey(NSTextAlignment alignment) {
    switch (alignment) {
        case NSTextAlignmentLeft: return UITextFormattingViewControllerTextAlignmentLeft;
        case NSTextAlignmentCenter: return UITextFormattingViewControllerTextAlignmentCenter;
        case NSTextAlignmentRight: return UITextFormattingViewControllerTextAlignmentRight;
        case NSTextAlignmentJustified: return UITextFormattingViewControllerTextAlignmentJustified;
        default: return UITextFormattingViewControllerTextAlignmentNatural;
    }
}

@implementation UITextFormattingViewControllerChangeValue

- (instancetype)initWithCoder:(NSCoder *)coder {
    NSString *type = [coder decodeObjectOfClass:NSString.class forKey:@"changeType"];
    if (type == nil || !(self = [super init])) return nil;
    _changeType = [type copy];
    _formattingStyleKey = [[coder decodeObjectOfClass:NSString.class forKey:@"formattingStyleKey"] copy];
    _font = [coder decodeObjectOfClass:UIFont.class forKey:@"font"];
    _color = [coder decodeObjectOfClass:UIColor.class forKey:@"color"];
    _numberValue = [coder decodeObjectOfClass:NSNumber.class forKey:@"numberValue"];
    _textList = [[coder decodeObjectOfClass:NSString.class forKey:@"textList"] copy];
    _textAlignment = [coder decodeIntegerForKey:@"textAlignment"];
    _highlight = [[coder decodeObjectOfClass:NSString.class forKey:@"highlight"] copy];
    return self;
}

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:_changeType forKey:@"changeType"];
    [coder encodeObject:_formattingStyleKey forKey:@"formattingStyleKey"];
    [coder encodeObject:_font forKey:@"font"];
    [coder encodeObject:_color forKey:@"color"];
    [coder encodeObject:_numberValue forKey:@"numberValue"];
    [coder encodeObject:_textList forKey:@"textList"];
    [coder encodeInteger:_textAlignment forKey:@"textAlignment"];
    [coder encodeObject:_highlight forKey:@"highlight"];
}

+ (BOOL)supportsSecureCoding { return YES; }

// A change has no setters, so a copy is the change itself.
- (id)copyWithZone:(NSZone *)zone { return self; }

@end

@implementation UITextFormattingViewControllerFormattingDescriptor

- (instancetype)init {
    if ((self = [super init])) {
        _textAlignments = [NSSet set];
        _textLists = [NSSet set];
        _highlights = [NSSet set];
    }
    return self;
}

- (instancetype)initWithAttributes:(NSDictionary<NSAttributedStringKey, id> *)attributes {
    return [self initWithString:[[NSAttributedString alloc] initWithString:@" " attributes:attributes] range:NSMakeRange(0, 1)];
}

- (instancetype)initWithString:(NSAttributedString *)string range:(NSRange)range {
    if (!(self = [self init])) return nil;
    NSMutableOrderedSet *fonts = [NSMutableOrderedSet orderedSet];
    NSMutableOrderedSet *colors = [NSMutableOrderedSet orderedSet];
    NSMutableSet *alignments = [NSMutableSet set];
    NSMutableSet *lists = [NSMutableSet set];
    __block CGFloat lineHeight = 0;
    __block BOOL underline = NO, strikethrough = NO;
    [string enumerateAttributesInRange:range options:0 usingBlock:^(NSDictionary<NSAttributedStringKey, id> *attributes, NSRange run, BOOL *stop) {
        if (attributes[NSFontAttributeName] != nil) [fonts addObject:attributes[NSFontAttributeName]];
        if (attributes[NSForegroundColorAttributeName] != nil) [colors addObject:attributes[NSForegroundColorAttributeName]];
        if ([attributes[NSUnderlineStyleAttributeName] integerValue] != 0) underline = YES;
        if ([attributes[NSStrikethroughStyleAttributeName] integerValue] != 0) strikethrough = YES;
        NSParagraphStyle *paragraph = attributes[NSParagraphStyleAttributeName];
        [alignments addObject:UIKitCompatAlignmentKey(paragraph != nil ? paragraph.alignment : NSTextAlignmentNatural)];
        if (paragraph.textLists.count > 0) [lists addObject:UITextFormattingViewControllerTextListOther];
        if (paragraph.minimumLineHeight > 0) lineHeight = paragraph.minimumLineHeight;
    }];
    _fonts = fonts.count > 0 ? fonts.array : nil;
    _textColors = colors.count > 0 ? colors.array : nil;
    _lineHeight = lineHeight;
    _underlinePresent = underline;
    _strikethroughPresent = strikethrough;
    _textAlignments = alignments;
    _textLists = lists;
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    if (!(self = [self init])) return nil;
    _fonts = [coder decodeArrayOfObjectsOfClass:UIFont.class forKey:@"fonts"];
    _textColors = [coder decodeArrayOfObjectsOfClass:UIColor.class forKey:@"textColors"];
    _lineHeight = [coder decodeDoubleForKey:@"lineHeight"];
    _underlinePresent = [coder decodeBoolForKey:@"underlinePresent"];
    _strikethroughPresent = [coder decodeBoolForKey:@"strikethroughPresent"];
    NSSet *strings = [NSSet setWithObjects:NSSet.class, NSString.class, nil];
    _textAlignments = [coder decodeObjectOfClasses:strings forKey:@"textAlignments"] ?: [NSSet set];
    _textLists = [coder decodeObjectOfClasses:strings forKey:@"textLists"] ?: [NSSet set];
    _highlights = [coder decodeObjectOfClasses:strings forKey:@"highlights"] ?: [NSSet set];
    _formattingStyleKey = [coder decodeObjectOfClass:NSString.class forKey:@"formattingStyleKey"];
    return self;
}

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:_fonts forKey:@"fonts"];
    [coder encodeObject:_textColors forKey:@"textColors"];
    [coder encodeDouble:_lineHeight forKey:@"lineHeight"];
    [coder encodeBool:_underlinePresent forKey:@"underlinePresent"];
    [coder encodeBool:_strikethroughPresent forKey:@"strikethroughPresent"];
    [coder encodeObject:_textAlignments forKey:@"textAlignments"];
    [coder encodeObject:_textLists forKey:@"textLists"];
    [coder encodeObject:_highlights forKey:@"highlights"];
    [coder encodeObject:_formattingStyleKey forKey:@"formattingStyleKey"];
}

+ (BOOL)supportsSecureCoding { return YES; }

- (id)copyWithZone:(NSZone *)zone {
    UITextFormattingViewControllerFormattingDescriptor *copy = [[UITextFormattingViewControllerFormattingDescriptor alloc] init];
    copy.fonts = _fonts;
    copy.textColors = _textColors;
    copy.lineHeight = _lineHeight;
    copy.underlinePresent = _underlinePresent;
    copy.strikethroughPresent = _strikethroughPresent;
    copy.textAlignments = _textAlignments;
    copy.textLists = _textLists;
    copy.highlights = _highlights;
    copy.formattingStyleKey = _formattingStyleKey;
    return copy;
}

@end

@implementation UITextFormattingViewController

- (instancetype)init {
    return [self initWithConfiguration:[[UITextFormattingViewControllerConfiguration alloc] init]];
}

- (instancetype)initWithConfiguration:(UITextFormattingViewControllerConfiguration *)configuration {
    if ((self = [super initWithNibName:nil bundle:nil])) _configuration = [configuration copy];
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super initWithCoder:coder])) _configuration = [[UITextFormattingViewControllerConfiguration alloc] init];
    return self;
}

@end
