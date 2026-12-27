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

/// Whether two values are equal, or both missing.
static BOOL UIKitCompatSame(id one, id other) { return one == other || [one isEqual:other]; }

/// The objects of a class, or nil, an archive has under a key. Unlike decodeArrayOfObjectsOfClass:forKey:, this reads
/// archives that do not require secure coding too.
static NSArray *UIKitCompatDecodeArray(NSCoder *coder, Class type, NSString *key) {
    NSArray *read = [coder decodeObjectOfClasses:[NSSet setWithObjects:NSArray.class, type, nil] forKey:key];
    return [read isKindOfClass:NSArray.class] ? read : nil;
}

@implementation UITextFormattingViewControllerComponent

- (instancetype)initWithComponentKey:(UITextFormattingViewControllerComponentKey)componentKey preferredSize:(UITextFormattingViewControllerComponentSize)preferredSize {
    if ((self = [super init])) {
        _componentKey = [componentKey copy];
        _preferredSize = preferredSize;
    }
    return self;
}

// The archive keys of this class and those below are the system's, read from its archives on Mac Catalyst 27.0. What was
// never given a value reads back as nil rather than failing the whole archive. Pinned by runFormattingArchiveTests.
- (instancetype)initWithCoder:(NSCoder *)coder {
    return [self initWithComponentKey:[coder decodeObjectOfClass:NSString.class forKey:@"_ComponentKey"] preferredSize:[coder decodeIntegerForKey:@"_PreferredSize"]];
}

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:_componentKey forKey:@"_ComponentKey"];
    [coder encodeInteger:_preferredSize forKey:@"_PreferredSize"];
}

+ (BOOL)supportsSecureCoding { return YES; }

// QUIRK: copies of components, groups, styles and changes are other objects, though none can be changed; observed on Mac
// Catalyst 27.0, pinned by runFormattingArchiveTests.
- (id)copyWithZone:(NSZone *)zone {
    return [[UITextFormattingViewControllerComponent alloc] initWithComponentKey:_componentKey preferredSize:_preferredSize];
}

- (BOOL)isEqual:(id)object {
    if (![object isKindOfClass:UITextFormattingViewControllerComponent.class]) return NO;
    UITextFormattingViewControllerComponent *other = object;
    return UIKitCompatSame(_componentKey, other.componentKey) && _preferredSize == other.preferredSize;
}

- (NSUInteger)hash { return _componentKey.hash ^ (NSUInteger)_preferredSize; }

@end

@implementation UITextFormattingViewControllerComponentGroup {
    /// Tells the group, and its copies and archives, from other groups; nil for one made with init.
    NSString *_identifier;
}

- (instancetype)initWithComponents:(NSArray<UITextFormattingViewControllerComponent *> *)components {
    if ((self = [super init])) {
        _components = [components copy];
        _identifier = NSUUID.UUID.UUIDString;
    }
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super init])) {
        _components = [UIKitCompatDecodeArray(coder, UITextFormattingViewControllerComponent.class, @"_Components") copy];
        _identifier = [[coder decodeObjectOfClass:NSString.class forKey:@"_Identifier"] copy];
    }
    return self;
}

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:_components forKey:@"_Components"];
    [coder encodeObject:_identifier forKey:@"_Identifier"];
}

+ (BOOL)supportsSecureCoding { return YES; }

- (id)copyWithZone:(NSZone *)zone {
    UITextFormattingViewControllerComponentGroup *copy = [[UITextFormattingViewControllerComponentGroup alloc] init];
    copy->_components = _components;
    copy->_identifier = _identifier;
    return copy;
}

// QUIRK: a group is equal to its copy, and not to another group of the same components; observed on Mac Catalyst 27.0,
// pinned by runFormattingArchiveTests.
- (BOOL)isEqual:(id)object {
    if (object == self) return YES;
    if (![object isKindOfClass:UITextFormattingViewControllerComponentGroup.class]) return NO;
    return [_identifier isEqual:((UITextFormattingViewControllerComponentGroup *)object)->_identifier];
}

- (NSUInteger)hash { return _identifier.hash; }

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
    NSData *archived = [coder decodeObjectOfClass:NSData.class forKey:@"_AttributesData"];
    NSDictionary *attributes = @{};
    if (archived != nil) {
        NSSet *classes = [NSSet setWithObjects:NSDictionary.class, NSString.class, NSNumber.class, UIFont.class, UIColor.class, NSParagraphStyle.class, NSShadow.class, nil];
        attributes = [NSKeyedUnarchiver unarchivedObjectOfClasses:classes fromData:archived error:NULL] ?: @{};
    }
    return [self initWithStyleKey:[coder decodeObjectOfClass:NSString.class forKey:@"_StyleKey"] title:[coder decodeObjectOfClass:NSString.class forKey:@"_Title"] attributes:attributes];
}

// QUIRK: the attributes are an archive of their own; observed on Mac Catalyst 27.0, pinned by runFormattingArchiveTests.
// There a style with a font or a color is read back without any attribute; here they are read back.

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:_styleKey forKey:@"_StyleKey"];
    [coder encodeObject:_title forKey:@"_Title"];
    if (_attributes != nil) [coder encodeObject:[NSKeyedArchiver archivedDataWithRootObject:_attributes requiringSecureCoding:NO error:NULL] forKey:@"_AttributesData"];
}

+ (BOOL)supportsSecureCoding { return YES; }

- (id)copyWithZone:(NSZone *)zone {
    return [[UITextFormattingViewControllerFormattingStyle alloc] initWithStyleKey:_styleKey title:_title attributes:_attributes];
}

- (BOOL)isEqual:(id)object {
    if (![object isKindOfClass:UITextFormattingViewControllerFormattingStyle.class]) return NO;
    UITextFormattingViewControllerFormattingStyle *other = object;
    return UIKitCompatSame(_styleKey, other.styleKey) && UIKitCompatSame(_title, other.title) && UIKitCompatSame(_attributes, other.attributes);
}

- (NSUInteger)hash { return _styleKey.hash; }

@end

/// A group of components, given as their keys and sizes in turn. Unavailable where its class is.
API_UNAVAILABLE(macCatalyst)
static UITextFormattingViewControllerComponentGroup *UIKitCompatGroup(NSArray *keysAndSizes) {
    NSMutableArray *components = [NSMutableArray array];
    for (NSUInteger i = 0; i + 1 < keysAndSizes.count; i += 2) {
        [components addObject:[[UITextFormattingViewControllerComponent alloc] initWithComponentKey:keysAndSizes[i] preferredSize:[keysAndSizes[i + 1] integerValue]]];
    }
    return [[UITextFormattingViewControllerComponentGroup alloc] initWithComponents:components];
}

/// A font picker's configuration, in the archive of a formatting configuration.
///
/// QUIRK: it can be archived, though its header does not say so, and loses its language test; observed on Mac Catalyst
/// 27.0, whose keys these are, and pinned by runFormattingArchiveTests.
@interface UIFontPickerViewControllerConfiguration (UIKitCompatCoding) <NSSecureCoding>
@end

@implementation UIFontPickerViewControllerConfiguration (UIKitCompatCoding)

- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [self init])) {
        self.includeFaces = [coder decodeBoolForKey:@"IncludesFaces"];
        self.displayUsingSystemFont = [coder decodeBoolForKey:@"DisplaySystemFont"];
        self.filteredTraits = (UIFontDescriptorSymbolicTraits)[coder decodeIntegerForKey:@"FilteredTraits"];
    }
    return self;
}

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeBool:self.includeFaces forKey:@"IncludesFaces"];
    [coder encodeBool:self.displayUsingSystemFont forKey:@"DisplaySystemFont"];
    [coder encodeInteger:self.filteredTraits forKey:@"FilteredTraits"];
}

+ (BOOL)supportsSecureCoding { return YES; }

@end

@implementation UITextFormattingViewControllerConfiguration

// QUIRK: the components, their sizes and their order were observed on Mac Catalyst 27.0, pinned by runFormattingArchiveTests.
- (instancetype)init {
    return [self initWithGroups:@[
        UIKitCompatGroup(@[ UITextFormattingViewControllerFormattingStylesComponentKey, @(UITextFormattingViewControllerComponentSizeExtraLarge) ]),
        UIKitCompatGroup(@[
            UITextFormattingViewControllerFontAttributesComponentKey, @(UITextFormattingViewControllerComponentSizeExtraLarge),
            UITextFormattingViewControllerTextColorComponentKey, @(UITextFormattingViewControllerComponentSizeMini),
            UITextFormattingViewControllerFontPickerComponentKey, @(UITextFormattingViewControllerComponentSizeRegular),
            UITextFormattingViewControllerFontSizeComponentKey, @(UITextFormattingViewControllerComponentSizeSmall),
            UITextFormattingViewControllerHighlightComponentKey, @(UITextFormattingViewControllerComponentSizeMini),
            UITextFormattingViewControllerTextAlignmentComponentKey, @(UITextFormattingViewControllerComponentSizeRegular),
            UITextFormattingViewControllerListStylesComponentKey, @(UITextFormattingViewControllerComponentSizeRegular),
        ]),
    ]];
}

- (instancetype)initWithGroups:(NSArray<UITextFormattingViewControllerComponentGroup *> *)groups {
    if ((self = [super init])) _groups = [groups copy];
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    NSArray *groups = UIKitCompatDecodeArray(coder, UITextFormattingViewControllerComponentGroup.class, @"_Groups");
    if (!(self = [self initWithGroups:groups ?: @[]])) return nil;
    _formattingStyles = [UIKitCompatDecodeArray(coder, UITextFormattingViewControllerFormattingStyle.class, @"_FormattingStyles") copy];
    _fontPickerConfiguration = [[coder decodeObjectOfClass:UIFontPickerViewControllerConfiguration.class forKey:@"_FontPickerConfiguration"] copy];
    return self;
}

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:_groups forKey:@"_Groups"];
    [coder encodeObject:_formattingStyles forKey:@"_FormattingStyles"];
    [coder encodeObject:_fontPickerConfiguration forKey:@"_FontPickerConfiguration"];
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
    if (!(self = [super init])) return nil;
    _changeType = [[coder decodeObjectOfClass:NSString.class forKey:@"_ChangeType"] copy];
    _formattingStyleKey = [[coder decodeObjectOfClass:NSString.class forKey:@"_FormattingStyleKey"] copy];
    _font = [coder decodeObjectOfClass:UIFont.class forKey:@"_Font"];
    _color = [coder decodeObjectOfClass:UIColor.class forKey:@"_Color"];
    _numberValue = [coder decodeObjectOfClass:NSNumber.class forKey:@"_NumberValue"];
    _textList = [[coder decodeObjectOfClass:NSString.class forKey:@"_TextList"] copy];
    _textAlignment = [coder decodeIntegerForKey:@"_TextAlignment"];
    _highlight = [[coder decodeObjectOfClass:NSString.class forKey:@"_Highlight"] copy];
    return self;
}

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:_changeType forKey:@"_ChangeType"];
    [coder encodeObject:_formattingStyleKey forKey:@"_FormattingStyleKey"];
    [coder encodeObject:_font forKey:@"_Font"];
    [coder encodeObject:_color forKey:@"_Color"];
    [coder encodeObject:_numberValue forKey:@"_NumberValue"];
    [coder encodeObject:_textList forKey:@"_TextList"];
    [coder encodeInteger:_textAlignment forKey:@"_TextAlignment"];
    [coder encodeObject:_highlight forKey:@"_Highlight"];
}

+ (BOOL)supportsSecureCoding { return YES; }

- (id)copyWithZone:(NSZone *)zone {
    UITextFormattingViewControllerChangeValue *copy = [[UITextFormattingViewControllerChangeValue alloc] init];
    copy->_changeType = _changeType;
    copy->_formattingStyleKey = _formattingStyleKey;
    copy->_font = _font;
    copy->_color = _color;
    copy->_numberValue = _numberValue;
    copy->_textList = _textList;
    copy->_textAlignment = _textAlignment;
    copy->_highlight = _highlight;
    return copy;
}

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
    _fonts = UIKitCompatDecodeArray(coder, UIFont.class, @"_Fonts");
    _textColors = UIKitCompatDecodeArray(coder, UIColor.class, @"_TextColors");
    _lineHeight = [coder decodeDoubleForKey:@"_LineHeight"];
    _underlinePresent = [coder decodeBoolForKey:@"_UnderlinePresent"];
    _strikethroughPresent = [coder decodeBoolForKey:@"_StrikethroughPresent"];
    NSSet *strings = [NSSet setWithObjects:NSSet.class, NSString.class, nil];
    _textAlignments = [coder decodeObjectOfClasses:strings forKey:@"_TextAlignments"] ?: [NSSet set];
    _textLists = [coder decodeObjectOfClasses:strings forKey:@"_TextLists"] ?: [NSSet set];
    _highlights = [coder decodeObjectOfClasses:strings forKey:@"_Highlights"] ?: [NSSet set];
    _formattingStyleKey = [coder decodeObjectOfClass:NSString.class forKey:@"_FormattingStyleKey"];
    return self;
}

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:_fonts forKey:@"_Fonts"];
    [coder encodeObject:_textColors forKey:@"_TextColors"];
    [coder encodeDouble:_lineHeight forKey:@"_LineHeight"];
    [coder encodeBool:_underlinePresent forKey:@"_UnderlinePresent"];
    [coder encodeBool:_strikethroughPresent forKey:@"_StrikethroughPresent"];
    [coder encodeObject:_textAlignments forKey:@"_TextAlignments"];
    [coder encodeObject:_textLists forKey:@"_TextLists"];
    [coder encodeObject:_highlights forKey:@"_Highlights"];
    [coder encodeObject:_formattingStyleKey forKey:@"_FormattingStyleKey"];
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
