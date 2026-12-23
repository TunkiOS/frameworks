#import "Internal.h"

/// The bits of an annotation's flags, and of a form field's.
enum { FlagPrint = 1 << 2, FlagNoView = 1 << 5 };
enum {
    FieldReadOnly = 1 << 0, FieldMultiline = 1 << 12, FieldPassword = 1 << 13, FieldNoToggleToOff = 1 << 14, FieldRadio = 1 << 15,
    FieldPushButton = 1 << 16, FieldCombo = 1 << 17, FieldComb = 1 << 24, FieldRadiosInUnison = 1 << 25
};

/// A key with the slash that names have.
static NSString *Key(NSString *key) { return [key hasPrefix:@"/"] ? key : [@"/" stringByAppendingString:key]; }

NSColor *PDFColorWithComponents(NSArray<NSNumber *> *c) {
    switch (c.count) {
    case 1: return [NSColor colorWithGenericGamma22White:c[0].doubleValue alpha:1];
    case 3: return [NSColor colorWithSRGBRed:c[0].doubleValue green:c[1].doubleValue blue:c[2].doubleValue alpha:1];
    case 4: return [NSColor colorWithDeviceCyan:c[0].doubleValue magenta:c[1].doubleValue yellow:c[2].doubleValue black:c[3].doubleValue alpha:1];
    default: return nil;
    }
}
static NSArray<NSNumber *> *Components(NSColor *color) {
    NSColor *gray = color.type == NSColorTypeComponentBased && color.colorSpace.colorSpaceModel == NSColorSpaceModelGray ? color : nil;
    if (gray) return @[@(gray.whiteComponent)];
    NSColor *rgb = [color colorUsingColorSpace:NSColorSpace.sRGBColorSpace];
    return rgb ? @[@(rgb.redComponent), @(rgb.greenComponent), @(rgb.blueComponent)] : @[@0];
}

/// The kinds of a value that a key can have. Keys that a program makes up can have any.
static BOOL IsValid(id value, NSString *key) {
    static NSDictionary<NSString *, Class> *classes;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        classes = @{
            @"/Contents": NSString.class, @"/T": NSString.class, @"/NM": NSString.class, @"/TU": NSString.class, @"/DA": NSString.class,
            @"/Subtype": NSString.class, @"/FT": NSString.class, @"/Name": NSString.class, @"/AS": NSString.class, @"/H": NSString.class,
            @"/F": NSNumber.class, @"/Ff": NSNumber.class, @"/Q": NSNumber.class, @"/MaxLen": NSNumber.class, @"/Open": NSNumber.class,
            @"/Rect": NSValue.class, @"/C": NSColor.class, @"/IC": NSColor.class, @"/M": NSDate.class, @"/Border": PDFBorder.class,
            @"/BS": PDFBorder.class, @"/A": PDFAction.class, @"/Dest": PDFDestination.class, @"/MK": PDFAppearanceCharacteristics.class,
            @"/L": NSArray.class, @"/LE": NSArray.class, @"/InkList": NSArray.class, @"/QuadPoints": NSArray.class, @"/Opt": NSArray.class,
        };
    });
    Class expected = classes[key];
    return value && (!expected || [value isKindOfClass:expected]);
}

@implementation PDFAnnotation {
    /// The values by key. Points and paths are relative to the bounds here, and to the page for the program.
    NSMutableDictionary<NSString *, id> *_values;
    __weak PDFPage *_page;
    PDFAnnotation *_popup;
    NSString *_onState;
    BOOL _hasAppearance;
}

+ (NSString *)defaultType { return nil; }

- (instancetype)init { return [self initWithBounds:NSZeroRect]; }
- (instancetype)initWithBounds:(NSRect)bounds { return [self initWithBounds:bounds forType:(id _Nonnull)self.class.defaultType withProperties:nil]; }
- (instancetype)initWithBounds:(NSRect)bounds forType:(PDFAnnotationSubtype)type withProperties:(NSDictionary *)properties {
    if (!(self = [super init])) return nil;
    _values = [NSMutableDictionary new];
    _values[@"/Rect"] = [NSValue valueWithRect:bounds];
    _values[@"/F"] = @(FlagPrint);
    _values[@"/M"] = [NSDate date];
    if (type) [self setType:type];
    [self fillIn];
    [properties enumerateKeysAndObjectsUsingBlock:^(NSString *key, id value, BOOL *stop) { [self setValue:value forAnnotationKey:(PDFAnnotationKey)key]; }];
    return self;
}
- (instancetype)initWithDictionary:(NSDictionary *)dictionary forPage:(PDFPage *)page {
    NSValue *rect = dictionary[@"/Rect"] ?: dictionary[@"Rect"];
    NSString *type = dictionary[@"/Subtype"] ?: dictionary[@"Subtype"] ?: self.class.defaultType;
    if ((self = [self initWithBounds:rect ? rect.rectValue : NSZeroRect forType:(id _Nonnull)type withProperties:dictionary])) _page = page;
    return self;
}
- (instancetype)initWithFileValues:(NSDictionary<NSString *, id> *)values hasAppearance:(BOOL)hasAppearance {
    if (!(self = [super init])) return nil;
    _values = [NSMutableDictionary new];
    _values[@"/Rect"] = values[@"/Rect"] ?: [NSValue valueWithRect:NSZeroRect];
    _values[@"/F"] = @0;
    [values enumerateKeysAndObjectsUsingBlock:^(NSString *key, id value, BOOL *stop) { [self setValue:value forAnnotationKey:(PDFAnnotationKey)key]; }];
    _hasAppearance = hasAppearance;
    return self;
}

/// What a new annotation has, by its type.
// QUIRK: which annotations have which color, a border and the person's name. Observed on macOS 27.0, and pinned by the public
// tests ("new annotations").
- (void)fillIn {
    NSString *type = self.type;
    BOOL isMarkup = [@[@"Highlight", @"Underline", @"StrikeOut"] containsObject:type ?: @""];
    BOOL isDrawn = [@[@"Line", @"Square", @"Circle", @"Ink"] containsObject:type ?: @""];
    BOOL isFreeText = [type isEqual:@"FreeText"];
    if (isMarkup || isDrawn || isFreeText || [@[@"Text", @"Stamp"] containsObject:type ?: @""]) {
        _values[@"/C"] = PDFColorWithComponents(isMarkup || isFreeText ? @[@1, @1, @0] : @[@0]);
        _values[@"/T"] = NSFullUserName();
    }
    if (isDrawn) _values[@"/Border"] = [PDFBorder new];
    if (isFreeText) _values[@"/DA"] = [self appearanceWithFont:nil color:nil];
    NSSize size = self.bounds.size;
    if ([type isEqual:@"Line"]) {
        _values[@"/L"] = @[@0.5, @0.5, @(size.width - 0.5), @(size.height - 0.5)];
        _values[@"/LE"] = @[PDFAnnotationLineEndingStyleNone, PDFAnnotationLineEndingStyleNone];
    }
    if (isMarkup) {
        _values[@"/QuadPoints"] = @[[NSValue valueWithPoint:NSMakePoint(0, size.height)], [NSValue valueWithPoint:NSMakePoint(size.width, size.height)],
                                    [NSValue valueWithPoint:NSZeroPoint], [NSValue valueWithPoint:NSMakePoint(size.width, 0)]];
    }
}

- (id)copyWithZone:(NSZone *)zone {
    PDFAnnotation *copy = [[self.class allocWithZone:zone] initWithFileValues:@{} hasAppearance:_hasAppearance];
    [copy->_values removeAllObjects];
    [_values enumerateKeysAndObjectsUsingBlock:^(NSString *key, id value, BOOL *stop) {
        copy->_values[key] = [value conformsToProtocol:@protocol(NSCopying)] ? [value copy] : value;
    }];
    copy->_onState = _onState;
    return copy;
}
/// Actions and destinations can't be archived.
- (void)encodeWithCoder:(NSCoder *)coder {
    NSMutableDictionary *values = [NSMutableDictionary new];
    [_values enumerateKeysAndObjectsUsingBlock:^(NSString *key, id value, BOOL *stop) {
        if ([value conformsToProtocol:@protocol(NSCoding)]) values[key] = value;
    }];
    [coder encodeObject:values forKey:@"values"];
    [coder encodeObject:_onState forKey:@"onState"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [self initWithFileValues:@{} hasAppearance:NO])) {
        NSSet *classes = [NSSet setWithObjects:NSDictionary.class, NSArray.class, NSString.class, NSNumber.class, NSValue.class, NSDate.class, NSColor.class,
                                               PDFBorder.class, NSBezierPath.class, nil];
        NSDictionary *values = [coder decodeObjectOfClasses:classes forKey:@"values"];
        if ([values isKindOfClass:NSDictionary.class]) [_values addEntriesFromDictionary:values];
        _onState = [[coder decodeObjectOfClass:NSString.class forKey:@"onState"] copy];
    }
    return self;
}
- (NSString *)description {
    NSRect b = self.bounds;
    return [NSString stringWithFormat:@"Type: '%@', Bounds: (%g, %g) [%g, %g]", _values[@"/Subtype"], b.origin.x, b.origin.y, b.size.width, b.size.height];
}

#pragma mark Values

/// The points of a key, moved by the bounds' origin.
- (id)moved:(id)value forKey:(NSString *)key back:(BOOL)back {
    NSPoint origin = [_values[@"/Rect"] rectValue].origin;
    if (back) origin = NSMakePoint(-origin.x, -origin.y);
    NSMutableArray *result = [NSMutableArray new];
    if ([key isEqual:@"/L"]) {
        [value enumerateObjectsUsingBlock:^(NSNumber *number, NSUInteger i, BOOL *stop) { [result addObject:@(number.doubleValue + (i % 2 ? origin.y : origin.x))]; }];
    } else if ([key isEqual:@"/QuadPoints"]) {
        for (NSValue *point in value) [result addObject:[NSValue valueWithPoint:NSMakePoint(point.pointValue.x + origin.x, point.pointValue.y + origin.y)]];
    } else if ([key isEqual:@"/InkList"]) {
        NSAffineTransform *move = [NSAffineTransform transform];
        [move translateXBy:origin.x yBy:origin.y];
        for (NSBezierPath *path in value) [result addObject:[move transformBezierPath:path]];
    } else {
        return value;
    }
    return result;
}
- (void)changed { [_page noteChange]; }
- (void)put:(id)value forKey:(NSString *)key {
    _values[key] = value;
    _hasAppearance = NO;
    [self changed];
}

- (NSDictionary *)annotationKeyValues {
    NSMutableDictionary *values = [_values mutableCopy];
    for (NSString *key in @[@"/L", @"/QuadPoints", @"/InkList"]) if (values[key]) values[key] = [self moved:values[key] forKey:key back:NO];
    return values;
}
- (id)valueForAnnotationKey:(PDFAnnotationKey)key {
    if ([Key(key) isEqual:@"/A"]) return self.action;
    return [self moved:_values[Key(key)] forKey:Key(key) back:NO];
}
- (BOOL)setValue:(id)value forAnnotationKey:(PDFAnnotationKey)givenKey {
    NSString *key = Key(givenKey);
    if ([key isEqual:@"/Popup"] && [value isKindOfClass:PDFAnnotation.class]) {
        self.popup = value;
        return YES;
    }
    if (!IsValid(value, key)) return NO;
    if ([key isEqual:@"/QuadPoints"] && [value count] % 4) return NO;
    if ([key isEqual:@"/L"] && [value count] != 4) return NO;
    if ([key isEqual:@"/Subtype"]) value = Key(value);
    [self put:[self moved:value forKey:key back:YES] forKey:key];
    return YES;
}
- (BOOL)setBoolean:(BOOL)value forAnnotationKey:(PDFAnnotationKey)key { return [self setValue:@(value) forAnnotationKey:key]; }
- (BOOL)setRect:(NSRect)value forAnnotationKey:(PDFAnnotationKey)key { return [self setValue:[NSValue valueWithRect:value] forAnnotationKey:key]; }
- (void)removeValueForAnnotationKey:(PDFAnnotationKey)key { [self put:nil forKey:Key(key)]; }

- (BOOL)bit:(NSInteger)bit ofKey:(NSString *)key { return ([_values[key] integerValue] & bit) != 0; }
- (void)setBit:(NSInteger)bit ofKey:(NSString *)key to:(BOOL)isOn {
    NSInteger bits = [_values[key] integerValue];
    [self put:@(isOn ? bits | bit : bits & ~bit) forKey:key];
}

#pragma mark Properties

- (PDFPage *)page { return _page; }
- (void)setPage:(PDFPage *)page { _page = page; }
- (NSString *)type {
    NSString *type = _values[@"/Subtype"];
    return [type hasPrefix:@"/"] ? [type substringFromIndex:1] : type;
}
- (void)setType:(NSString *)type { [self put:type ? Key(type) : nil forKey:@"/Subtype"]; }
- (NSRect)bounds { return [_values[@"/Rect"] rectValue]; }
- (void)setBounds:(NSRect)bounds { [self put:[NSValue valueWithRect:bounds] forKey:@"/Rect"]; }
- (BOOL)shouldDisplay { return ![self bit:FlagNoView ofKey:@"/F"]; }
- (void)setShouldDisplay:(BOOL)value { [self setBit:FlagNoView ofKey:@"/F" to:!value]; }
- (BOOL)shouldPrint { return [self bit:FlagPrint ofKey:@"/F"]; }
- (void)setShouldPrint:(BOOL)value { [self setBit:FlagPrint ofKey:@"/F" to:value]; }
- (NSDate *)modificationDate { return _values[@"/M"]; }
- (void)setModificationDate:(NSDate *)date { [self put:date forKey:@"/M"]; }
- (NSString *)userName { return _values[@"/T"]; }
- (void)setUserName:(NSString *)name { [self put:[name copy] forKey:@"/T"]; }
- (PDFAnnotation *)popup { return _popup; }
- (void)setPopup:(PDFAnnotation *)popup {
    _popup = popup;
    [self changed];
}
- (PDFBorder *)border { return _values[@"/Border"]; }
- (void)setBorder:(PDFBorder *)border { [self put:border forKey:@"/Border"]; }
- (NSColor *)color { return _values[@"/C"]; }
- (void)setColor:(NSColor *)color { [self put:color forKey:@"/C"]; }
- (NSString *)contents { return _values[@"/Contents"]; }
- (void)setContents:(NSString *)contents { [self put:[contents copy] forKey:@"/Contents"]; }
/// Going to a place is kept as the place, and is an action as well.
- (PDFAction *)action { return _values[@"/A"] ?: _values[@"/Dest"] ? [[PDFActionGoTo alloc] initWithDestination:_values[@"/Dest"]] : nil; }
- (void)setAction:(PDFAction *)action {
    _values[@"/Dest"] = nil;
    [self put:action forKey:@"/A"];
}
- (PDFAction *)mouseUpAction { return self.action; }
- (void)setMouseUpAction:(PDFAction *)action { self.action = action; }
- (PDFDestination *)destination {
    PDFAction *action = _values[@"/A"];
    return _values[@"/Dest"] ?: [action isKindOfClass:PDFActionGoTo.class] ? ((PDFActionGoTo *)action).destination : nil;
}
- (void)setDestination:(PDFDestination *)destination {
    _values[@"/A"] = nil;
    [self put:destination forKey:@"/Dest"];
}
- (NSURL *)URL {
    PDFAction *action = _values[@"/A"];
    return [action isKindOfClass:PDFActionURL.class] ? ((PDFActionURL *)action).URL : nil;
}
- (void)setURL:(NSURL *)url { self.action = url ? [[PDFActionURL alloc] initWithURL:url] : nil; }
- (NSString *)toolTip { return _values[@"/TU"]; }
- (BOOL)hasAppearanceStream { return _hasAppearance; }
- (void)removeAllAppearanceStreams {
    _hasAppearance = NO;
    [self changed];
}

/// The operators for a font and a color. What is nil stays as it is.
- (NSString *)appearanceWithFont:(NSFont *)font color:(NSColor *)color {
    font = font ?: self.font;
    return PDFAppearanceCopyText(font.fontName, font.pointSize, Components(color ?: self.fontColor));
}
- (NSFont *)font {
    double size = 13;
    NSString *text = _values[@"/DA"], *name = text ? PDFAppearanceCopyFont(text, &size) : nil;
    if (size <= 0) size = 12;
    return (name && ![name hasPrefix:@"."] ? [NSFont fontWithName:name size:size] : nil) ?: [NSFont systemFontOfSize:size];
}
- (void)setFont:(NSFont *)font { [self put:font ? [self appearanceWithFont:font color:nil] : nil forKey:@"/DA"]; }
- (NSColor *)fontColor {
    NSString *text = _values[@"/DA"];
    return PDFColorWithComponents(text ? PDFAppearanceCopyColor(text) : @[@0]);
}
- (void)setFontColor:(NSColor *)color { [self put:[self appearanceWithFont:nil color:color ?: NSColor.blackColor] forKey:@"/DA"]; }
- (NSColor *)interiorColor { return _values[@"/IC"]; }
- (void)setInteriorColor:(NSColor *)color { [self put:color forKey:@"/IC"]; }
- (NSTextAlignment)alignment {
    switch ([_values[@"/Q"] integerValue]) {
    case 1: return NSTextAlignmentCenter;
    case 2: return NSTextAlignmentRight;
    default: return NSTextAlignmentLeft;
    }
}
- (void)setAlignment:(NSTextAlignment)alignment { [self put:@(alignment == NSTextAlignmentCenter ? 1 : alignment == NSTextAlignmentRight ? 2 : 0) forKey:@"/Q"]; }

#pragma mark Lines

- (NSPoint)linePoint:(NSUInteger)index {
    NSArray<NSNumber *> *line = _values[@"/L"];
    return line.count == 4 ? NSMakePoint(line[index].doubleValue, line[index + 1].doubleValue) : NSZeroPoint;
}
- (void)setLinePoint:(NSUInteger)index to:(NSPoint)point {
    NSMutableArray *line = [_values[@"/L"] mutableCopy] ?: [@[@0, @0, @0, @0] mutableCopy];
    line[index] = @(point.x);
    line[index + 1] = @(point.y);
    [self put:line forKey:@"/L"];
}
- (NSPoint)startPoint { return [self linePoint:0]; }
- (void)setStartPoint:(NSPoint)point { [self setLinePoint:0 to:point]; }
- (NSPoint)endPoint { return [self linePoint:2]; }
- (void)setEndPoint:(NSPoint)point { [self setLinePoint:2 to:point]; }
static NSArray<NSString *> *LineStyles(void) {
    return @[PDFAnnotationLineEndingStyleNone, PDFAnnotationLineEndingStyleSquare, PDFAnnotationLineEndingStyleCircle, PDFAnnotationLineEndingStyleDiamond,
             PDFAnnotationLineEndingStyleOpenArrow, PDFAnnotationLineEndingStyleClosedArrow];
}
+ (PDFLineStyle)lineStyleFromName:(NSString *)name {
    NSUInteger index = [LineStyles() indexOfObject:name];
    return index == NSNotFound ? kPDFLineStyleNone : (PDFLineStyle)index;
}
+ (NSString *)nameForLineStyle:(PDFLineStyle)style { return LineStyles()[(NSUInteger)style < LineStyles().count ? (NSUInteger)style : 0]; }
- (PDFLineStyle)lineStyle:(NSUInteger)index {
    NSArray *styles = _values[@"/LE"];
    return styles.count == 2 ? [PDFAnnotation lineStyleFromName:styles[index]] : kPDFLineStyleNone;
}
- (void)setLineStyle:(NSUInteger)index to:(PDFLineStyle)style {
    NSMutableArray *styles = [_values[@"/LE"] mutableCopy];
    if (styles.count != 2) styles = [@[PDFAnnotationLineEndingStyleNone, PDFAnnotationLineEndingStyleNone] mutableCopy];
    styles[index] = [PDFAnnotation nameForLineStyle:style];
    [self put:styles forKey:@"/LE"];
}
- (PDFLineStyle)startLineStyle { return [self lineStyle:0]; }
- (void)setStartLineStyle:(PDFLineStyle)style { [self setLineStyle:0 to:style]; }
- (PDFLineStyle)endLineStyle { return [self lineStyle:1]; }
- (void)setEndLineStyle:(PDFLineStyle)style { [self setLineStyle:1 to:style]; }

#pragma mark Notes, marks and drawings

static NSArray<NSString *> *Icons(void) {
    return @[PDFAnnotationTextIconTypeComment, PDFAnnotationTextIconTypeKey, PDFAnnotationTextIconTypeNote, PDFAnnotationTextIconTypeHelp,
             PDFAnnotationTextIconTypeNewParagraph, PDFAnnotationTextIconTypeParagraph, PDFAnnotationTextIconTypeInsert];
}
- (PDFTextAnnotationIconType)iconType {
    NSUInteger index = [Icons() indexOfObject:_values[@"/Name"] ?: @""];
    return index == NSNotFound ? kPDFTextAnnotationIconNote : (PDFTextAnnotationIconType)index;
}
- (void)setIconType:(PDFTextAnnotationIconType)type { [self put:Icons()[(NSUInteger)type < Icons().count ? (NSUInteger)type : 2] forKey:@"/Name"]; }
- (NSString *)stampName {
    NSString *name = _values[@"/Name"];
    return [name hasPrefix:@"/"] ? [name substringFromIndex:1] : name;
}
- (void)setStampName:(NSString *)name { [self put:[name copy] forKey:@"/Name"]; }
- (BOOL)isOpen { return [_values[@"/Open"] boolValue]; }
- (void)setOpen:(BOOL)value { [self put:@(value) forKey:@"/Open"]; }
- (NSArray<NSValue *> *)quadrilateralPoints { return _values[@"/QuadPoints"]; }
/// Four points make a mark. Another number of them changes nothing.
- (void)setQuadrilateralPoints:(NSArray<NSValue *> *)points { if (points.count % 4 == 0) [self put:[points copy] forKey:@"/QuadPoints"]; }
- (PDFMarkupType)markupType {
    NSUInteger index = [@[@"Highlight", @"StrikeOut", @"Underline", @"Redact"] indexOfObject:self.type ?: @""];
    return index == NSNotFound ? kPDFMarkupTypeHighlight : (PDFMarkupType)index;
}
- (void)setMarkupType:(PDFMarkupType)type { self.type = @[@"Highlight", @"StrikeOut", @"Underline", @"Redact"][(NSUInteger)type & 3]; }
- (NSArray<NSBezierPath *> *)paths { return _values[@"/InkList"]; }
- (void)addBezierPath:(NSBezierPath *)path { [self put:[_values[@"/InkList"] ?: @[] arrayByAddingObject:path] forKey:@"/InkList"]; }
- (void)removeBezierPath:(NSBezierPath *)path {
    NSMutableArray *paths = [_values[@"/InkList"] mutableCopy];
    [paths removeObject:path];
    [self put:paths.count ? paths : nil forKey:@"/InkList"];
}

#pragma mark Form fields

- (PDFAnnotationWidgetSubtype)widgetFieldType { return _values[@"/FT"]; }
/// A field gets a name of its own when its kind is chosen.
- (void)setWidgetFieldType:(PDFAnnotationWidgetSubtype)type {
    static NSMutableDictionary<NSString *, NSNumber *> *counts;
    [self put:[type copy] forKey:@"/FT"];
    NSString *kind = type ? @{@"/Tx": @"text", @"/Btn": @"button", @"/Ch": @"choice"}[type] : nil;
    if (!kind) return;
    if (!_values[@"/T"]) {
        @synchronized(PDFAnnotation.class) {
            if (!counts) counts = [NSMutableDictionary new];
            NSInteger count = counts[kind].integerValue;
            counts[kind] = @(count + 1);
            _values[@"/T"] = [NSString stringWithFormat:@"%@%ld", kind, count];
        }
    }
    if ([type isEqual:@"/Ch"]) return;
    if (!_values[@"/DA"]) _values[@"/DA"] = [self appearanceWithFont:nil color:nil];
    if ([type isEqual:@"/Btn"]) {
        if (!_values[@"/C"]) _values[@"/C"] = PDFColorWithComponents(@[@0]);
        if (!_values[@"/V"]) _values[@"/V"] = @"Off";
        [self characteristics].controlType = self.widgetControlType;
    }
}
- (PDFAppearanceCharacteristics *)characteristics {
    if (!_values[@"/MK"]) _values[@"/MK"] = [PDFAppearanceCharacteristics new];
    return _values[@"/MK"];
}
- (BOOL)isKind:(NSString *)kind { return [_values[@"/FT"] isEqual:kind]; }
/// QUIRK: what isn't a button at all is a check box as well. Observed on macOS 27.0, and pinned by the public tests ("text
/// fields").
- (PDFWidgetControlType)widgetControlType {
    return [self bit:FieldPushButton ofKey:@"/Ff"] ? kPDFWidgetPushButtonControl : [self bit:FieldRadio ofKey:@"/Ff"] ? kPDFWidgetRadioButtonControl : kPDFWidgetCheckBoxControl;
}
- (void)setWidgetControlType:(PDFWidgetControlType)type {
    [self setBit:FieldPushButton ofKey:@"/Ff" to:type == kPDFWidgetPushButtonControl];
    [self setBit:FieldRadio ofKey:@"/Ff" to:type == kPDFWidgetRadioButtonControl];
    [self characteristics].controlType = type;
}
- (BOOL)isMultiline { return [self bit:FieldMultiline ofKey:@"/Ff"]; }
- (void)setMultiline:(BOOL)value { [self setBit:FieldMultiline ofKey:@"/Ff" to:value]; }
- (BOOL)isActivatableTextField { return [self isKind:@"/Tx"] && !self.isReadOnly; }
- (BOOL)isPasswordField { return [self isKind:@"/Tx"] && [self bit:FieldPassword ofKey:@"/Ff"]; }
- (BOOL)hasComb { return [self bit:FieldComb ofKey:@"/Ff"]; }
- (void)setComb:(BOOL)value { [self setBit:FieldComb ofKey:@"/Ff" to:value]; }
- (NSInteger)maximumLength { return [_values[@"/MaxLen"] integerValue]; }
- (void)setMaximumLength:(NSInteger)length { [self put:@(length) forKey:@"/MaxLen"]; }
- (NSString *)widgetStringValue { return [_values[@"/V"] isKindOfClass:NSString.class] ? _values[@"/V"] : nil; }
- (void)setWidgetStringValue:(NSString *)value { [self put:[value copy] forKey:@"/V"]; }
- (NSString *)widgetDefaultStringValue { return [_values[@"/DV"] isKindOfClass:NSString.class] ? _values[@"/DV"] : nil; }
- (void)setWidgetDefaultStringValue:(NSString *)value { [self put:[value copy] forKey:@"/DV"]; }
- (BOOL)allowsToggleToOff { return ![self bit:FieldNoToggleToOff ofKey:@"/Ff"]; }
- (void)setAllowsToggleToOff:(BOOL)value { [self setBit:FieldNoToggleToOff ofKey:@"/Ff" to:!value]; }
- (BOOL)radiosInUnison { return [self bit:FieldRadiosInUnison ofKey:@"/Ff"]; }
- (void)setRadiosInUnison:(BOOL)value { [self setBit:FieldRadiosInUnison ofKey:@"/Ff" to:value]; }
- (BOOL)isReadOnly { return [self bit:FieldReadOnly ofKey:@"/Ff"]; }
- (void)setReadOnly:(BOOL)value { [self setBit:FieldReadOnly ofKey:@"/Ff" to:value]; }
- (BOOL)isListChoice { return [self isKind:@"/Ch"] && ![self bit:FieldCombo ofKey:@"/Ff"]; }
- (void)setListChoice:(BOOL)value { [self setBit:FieldCombo ofKey:@"/Ff" to:!value]; }
/// An option is what is shown, or a pair of the value and what is shown.
- (NSArray<NSString *> *)optionsAt:(NSUInteger)position {
    NSArray *options = _values[@"/Opt"];
    NSMutableArray<NSString *> *result = [NSMutableArray new];
    for (id option in options) {
        id item = [option isKindOfClass:NSArray.class] ? ([option count] > position ? option[position] : @"") : option;
        [result addObject:[item description]];
    }
    return result;
}
- (void)setChoices:(NSArray<NSString *> *)choices values:(NSArray<NSString *> *)values {
    if (!values.count || !choices.count) return [self put:[choices.count ? choices : values copy] forKey:@"/Opt"];
    NSMutableArray *options = [NSMutableArray new];
    for (NSUInteger i = 0; i < MAX(choices.count, values.count); i++)
        [options addObject:@[i < values.count ? values[i] : @"", i < choices.count ? choices[i] : @""]];
    [self put:options forKey:@"/Opt"];
}
- (BOOL)hasPairs { return [[_values[@"/Opt"] firstObject] isKindOfClass:NSArray.class]; }
- (NSArray<NSString *> *)choices { return [self optionsAt:1]; }
- (void)setChoices:(NSArray<NSString *> *)choices { [self setChoices:choices values:[self hasPairs] ? self.values : nil]; }
/// Only pairs have values.
- (NSArray<NSString *> *)values { return [self hasPairs] ? [self optionsAt:0] : @[]; }
- (void)setValues:(NSArray<NSString *> *)values { [self setChoices:self.choices values:values]; }
/// The value of a button is the name of its state, which is "Off" if it isn't on.
- (NSString *)buttonWidgetStateString { return _onState ?: @"Yes"; }
- (void)setButtonWidgetStateString:(NSString *)name {
    BOOL isOn = self.buttonWidgetState == kPDFWidgetOnState;
    _onState = [name copy];
    if (isOn) [self put:_onState forKey:@"/V"];
}
- (PDFWidgetCellState)buttonWidgetState { return [_values[@"/V"] isEqual:self.buttonWidgetStateString] ? kPDFWidgetOnState : kPDFWidgetOffState; }
- (void)setButtonWidgetState:(PDFWidgetCellState)state { [self put:state == kPDFWidgetOnState ? self.buttonWidgetStateString : @"Off" forKey:@"/V"]; }
- (NSString *)fieldName { return _values[@"/T"]; }
- (void)setFieldName:(NSString *)name { [self put:[name copy] forKey:@"/T"]; }
- (NSString *)caption { return ((PDFAppearanceCharacteristics *)_values[@"/MK"]).caption; }
- (void)setCaption:(NSString *)caption {
    [self characteristics].caption = caption;
    [self changed];
}
- (NSColor *)backgroundColor { return ((PDFAppearanceCharacteristics *)_values[@"/MK"]).backgroundColor; }
- (void)setBackgroundColor:(NSColor *)color {
    [self characteristics].backgroundColor = color;
    [self changed];
}

#pragma mark Drawing

- (void)drawWithBox:(PDFDisplayBox)box { [self drawWithBox:box inContext:NSGraphicsContext.currentContext.CGContext]; }

/// Draws what the values say, in the coordinates of the page. The appearance of a file isn't used.
- (void)drawWithBox:(PDFDisplayBox)box inContext:(CGContextRef)context {
    if (!context) return;
    NSString *type = self.type ?: @"";
    NSRect bounds = self.bounds;
    [NSGraphicsContext saveGraphicsState];
    NSGraphicsContext.currentContext = [NSGraphicsContext graphicsContextWithCGContext:context flipped:NO];
    CGContextSaveGState(context);
    PDFPage *page = _page;
    if (page) CGContextConcatCTM(context, [page transformForBox:box]);
    CGContextTranslateCTM(context, bounds.origin.x, bounds.origin.y);
    NSRect own = {NSZeroPoint, bounds.size};
    NSColor *color = self.color;
    [color ?: NSColor.blackColor set];
    if ([@[@"Highlight", @"Underline", @"StrikeOut", @"Redact"] containsObject:type]) [self drawMarksInContext:context];
    else if ([type isEqual:@"Line"]) [self drawLine];
    else if ([type isEqual:@"Square"] || [type isEqual:@"Circle"]) [self drawShapeInRect:own];
    else if ([type isEqual:@"Ink"]) {
        for (NSBezierPath *path in self.paths) {
            NSBezierPath *copy = [path copy];
            copy.lineWidth = self.border ? self.border.lineWidth : 1;
            [copy stroke];
        }
    } else if ([type isEqual:@"FreeText"]) {
        if (color) NSRectFill(own);
        [self.border drawInRect:own];
        [self drawText:self.contents inRect:NSInsetRect(own, 2, 2)];
    } else if ([type isEqual:@"Text"]) {
        [[color ?: NSColor.yellowColor colorWithAlphaComponent:0.6] setFill];
        NSRectFill(own);
        [NSColor.blackColor set];
        NSFrameRect(own);
    } else if ([type isEqual:@"Stamp"]) {
        NSFrameRectWithWidth(own, 2);
        [self drawText:self.stampName.uppercaseString inRect:NSInsetRect(own, 4, 4)];
    } else if ([type isEqual:@"Widget"]) {
        [self drawFieldInRect:own];
    } else if ([type isEqual:@"Link"] && color) {
        [self.border drawInRect:own];
    }
    CGContextRestoreGState(context);
    [NSGraphicsContext restoreGraphicsState];
}
- (void)drawMarksInContext:(CGContextRef)context {
    NSString *type = self.type;
    if ([type isEqual:@"Highlight"]) CGContextSetBlendMode(context, kCGBlendModeMultiply);
    NSArray<NSValue *> *points = self.quadrilateralPoints;
    for (NSUInteger i = 0; i + 3 < points.count; i += 4) {
        // The points are the upper left, the upper right, the lower left and the lower right.
        NSPoint a = points[i].pointValue, b = points[i + 1].pointValue, c = points[i + 2].pointValue, d = points[i + 3].pointValue;
        NSBezierPath *path = [NSBezierPath bezierPath];
        if ([type isEqual:@"Highlight"] || [type isEqual:@"Redact"]) {
            [path moveToPoint:a];
            [path lineToPoint:b];
            [path lineToPoint:d];
            [path lineToPoint:c];
            [path fill];
            continue;
        }
        CGFloat up = [type isEqual:@"Underline"] ? 0.08 : 0.45, height = hypot(a.x - c.x, a.y - c.y);
        [path moveToPoint:NSMakePoint(c.x + (a.x - c.x) * up, c.y + (a.y - c.y) * up)];
        [path lineToPoint:NSMakePoint(d.x + (b.x - d.x) * up, d.y + (b.y - d.y) * up)];
        path.lineWidth = MAX(height / 14, 0.5);
        [path stroke];
    }
}
- (void)drawShapeInRect:(NSRect)rect {
    CGFloat width = self.border ? self.border.lineWidth : 1;
    BOOL isCircle = [self.type isEqual:@"Circle"];
    NSRect inner = NSInsetRect(rect, width / 2, width / 2);
    NSBezierPath *path = isCircle ? [NSBezierPath bezierPathWithOvalInRect:inner] : [NSBezierPath bezierPathWithRect:inner];
    if (self.interiorColor) {
        [self.interiorColor setFill];
        [path fill];
    }
    [self.color ?: NSColor.blackColor set];
    if (!isCircle) return [self.border drawInRect:rect];
    path.lineWidth = width;
    if (width > 0) [path stroke];
}
- (void)drawLine {
    NSPoint start = self.startPoint, end = self.endPoint;
    CGFloat width = self.border ? self.border.lineWidth : 1;
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:start];
    [path lineToPoint:end];
    path.lineWidth = width;
    [path stroke];
    [self drawEnd:self.startLineStyle at:start from:end width:width];
    [self drawEnd:self.endLineStyle at:end from:start width:width];
}
- (void)drawEnd:(PDFLineStyle)style at:(NSPoint)point from:(NSPoint)other width:(CGFloat)width {
    if (style == kPDFLineStyleNone) return;
    CGFloat size = MAX(width * 3, 3);
    NSAffineTransform *place = [NSAffineTransform transform];
    [place translateXBy:point.x yBy:point.y];
    [place rotateByRadians:atan2(point.y - other.y, point.x - other.x)];
    NSBezierPath *path = [NSBezierPath bezierPath];
    NSRect square = NSMakeRect(-size, -size, size * 2, size * 2);
    switch (style) {
    case kPDFLineStyleSquare: [path appendBezierPathWithRect:square]; break;
    case kPDFLineStyleCircle: [path appendBezierPathWithOvalInRect:square]; break;
    case kPDFLineStyleDiamond:
        [path moveToPoint:NSMakePoint(size, 0)];
        [path lineToPoint:NSMakePoint(0, size)];
        [path lineToPoint:NSMakePoint(-size, 0)];
        [path lineToPoint:NSMakePoint(0, -size)];
        [path closePath];
        break;
    default:
        [path moveToPoint:NSMakePoint(-size * 2, size)];
        [path lineToPoint:NSZeroPoint];
        [path lineToPoint:NSMakePoint(-size * 2, -size)];
        if (style == kPDFLineStyleClosedArrow) [path closePath];
    }
    [path transformUsingAffineTransform:place];
    path.lineWidth = width;
    if (style != kPDFLineStyleOpenArrow && self.interiorColor) {
        [self.interiorColor setFill];
        [path fill];
        [self.color ?: NSColor.blackColor set];
    }
    [path stroke];
}
- (void)drawText:(NSString *)text inRect:(NSRect)rect {
    if (!text.length) return;
    NSMutableParagraphStyle *style = [NSMutableParagraphStyle new];
    style.alignment = self.alignment;
    [text drawInRect:rect withAttributes:@{NSFontAttributeName: self.font, NSForegroundColorAttributeName: self.fontColor, NSParagraphStyleAttributeName: style}];
}
- (void)drawFieldInRect:(NSRect)rect {
    if (self.backgroundColor) {
        [self.backgroundColor setFill];
        NSRectFill(rect);
    }
    NSColor *edge = ((PDFAppearanceCharacteristics *)_values[@"/MK"]).borderColor;
    PDFWidgetControlType control = [self isKind:@"/Btn"] ? self.widgetControlType : kPDFWidgetUnknownControl;
    if (edge || control == kPDFWidgetCheckBoxControl || control == kPDFWidgetRadioButtonControl) {
        [edge ?: NSColor.blackColor set];
        if (control == kPDFWidgetRadioButtonControl) [[NSBezierPath bezierPathWithOvalInRect:NSInsetRect(rect, 0.5, 0.5)] stroke];
        else [self.border ?: [PDFBorder new] drawInRect:rect];
    }
    if (control == kPDFWidgetPushButtonControl) return [self drawText:self.caption inRect:rect];
    if (control == kPDFWidgetUnknownControl) {
        NSString *text = self.widgetStringValue;
        if (self.isPasswordField) text = [@"" stringByPaddingToLength:text.length withString:@"•" startingAtIndex:0];
        return [self drawText:text inRect:NSInsetRect(rect, 2, 1)];
    }
    if (self.buttonWidgetState != kPDFWidgetOnState) return;
    NSRect mark = NSInsetRect(rect, rect.size.width / 4, rect.size.height / 4);
    if (control == kPDFWidgetRadioButtonControl) return [[NSBezierPath bezierPathWithOvalInRect:mark] fill];
    NSBezierPath *check = [NSBezierPath bezierPath];
    [check moveToPoint:NSMakePoint(NSMinX(mark), NSMidY(mark))];
    [check lineToPoint:NSMakePoint(NSMidX(mark), NSMinY(mark))];
    [check lineToPoint:NSMakePoint(NSMaxX(mark), NSMaxY(mark))];
    check.lineWidth = MAX(rect.size.width / 10, 1);
    [check stroke];
}
@end
