#import "Internal.h"

@implementation PDFDestination {
    __weak PDFPage *_page;
}
- (instancetype)initWithPage:(PDFPage *)page atPoint:(NSPoint)point {
    if ((self = [super init])) {
        _page = page;
        _point = point;
        _zoom = kPDFDestinationUnspecifiedValue;
    }
    return self;
}
- (PDFPage *)page { return _page; }
- (id)copyWithZone:(NSZone *)zone {
    PDFDestination *copy = [[self.class allocWithZone:zone] initWithPage:(id _Nonnull)_page atPoint:_point];
    copy.zoom = _zoom;
    return copy;
}
/// Earlier pages come first, and on a page what is higher.
- (NSComparisonResult)compare:(PDFDestination *)other {
    PDFPage *page = _page, *otherPage = other.page;
    if (page != otherPage) {
        NSUInteger index = [page.document indexForPage:page], otherIndex = [otherPage.document indexForPage:otherPage];
        return index < otherIndex ? NSOrderedAscending : index > otherIndex ? NSOrderedDescending : NSOrderedSame;
    }
    return _point.y > other.point.y ? NSOrderedAscending : _point.y < other.point.y ? NSOrderedDescending : NSOrderedSame;
}
- (NSString *)description {
    PDFPage *page = _page;
    NSUInteger index = page.document ? [page.document indexForPage:page] : 0;
    NSString *(^text)(CGFloat) = ^(CGFloat value) { return value == kPDFDestinationUnspecifiedValue ? @"N/A" : [NSString stringWithFormat:@"%.1f", value]; };
    return [NSString stringWithFormat:@"XYZ, page = %lu, left = %@, top = %@, zoom = %@", index, text(_point.x), text(_point.y), text(_zoom)];
}
@end

@implementation PDFBorder
- (instancetype)init {
    if ((self = [super init])) _lineWidth = 1;
    return self;
}
- (NSDictionary *)borderKeyValues {
    NSMutableDictionary *values = [@{PDFBorderKeyLineWidth: @(_lineWidth), PDFBorderKeyStyle: @(_style)} mutableCopy];
    values[PDFBorderKeyDashPattern] = _dashPattern;
    return values;
}
- (void)drawInRect:(NSRect)rect {
    if (_lineWidth <= 0) return;
    CGFloat half = _lineWidth / 2;
    NSBezierPath *path = [NSBezierPath bezierPath];
    if (_style == kPDFBorderStyleUnderline) {
        [path moveToPoint:NSMakePoint(NSMinX(rect), NSMinY(rect) + half)];
        [path lineToPoint:NSMakePoint(NSMaxX(rect), NSMinY(rect) + half)];
    } else {
        [path appendBezierPathWithRect:NSInsetRect(rect, half, half)];
    }
    path.lineWidth = _lineWidth;
    if (_style == kPDFBorderStyleDashed) {
        // Without a pattern, dashes and gaps are of three points.
        NSArray<NSNumber *> *pattern = _dashPattern.count ? _dashPattern : @[@3];
        CGFloat lengths[16];
        NSInteger count = MIN((NSInteger)pattern.count, 16);
        for (NSInteger i = 0; i < count; i++) lengths[i] = pattern[(NSUInteger)i].doubleValue;
        [path setLineDash:lengths count:count phase:0];
    }
    [path stroke];
}
- (id)copyWithZone:(NSZone *)zone {
    PDFBorder *copy = [[self.class allocWithZone:zone] init];
    copy.style = _style;
    copy.lineWidth = _lineWidth;
    copy.dashPattern = _dashPattern;
    return copy;
}
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeInteger:_style forKey:PDFBorderKeyStyle];
    [coder encodeDouble:_lineWidth forKey:PDFBorderKeyLineWidth];
    [coder encodeObject:_dashPattern forKey:PDFBorderKeyDashPattern];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super init])) {
        _style = [coder decodeIntegerForKey:PDFBorderKeyStyle];
        _lineWidth = [coder decodeDoubleForKey:PDFBorderKeyLineWidth];
        _dashPattern = [[coder decodeObjectOfClasses:[NSSet setWithObjects:NSArray.class, NSNumber.class, nil] forKey:PDFBorderKeyDashPattern] copy];
    }
    return self;
}
- (NSString *)description {
    NSArray<NSString *> *styles = @[@"solid", @"dashed", @"beveled", @"inset", @"underline"];
    return [NSString stringWithFormat:@"PDFBorder: {%@ lineWidth:%.1f dashPattern:%@}", styles[(NSUInteger)_style < styles.count ? (NSUInteger)_style : 0], _lineWidth, _dashPattern];
}
@end

@implementation PDFAppearanceCharacteristics
- (instancetype)init {
    if ((self = [super init])) _controlType = kPDFWidgetUnknownControl;
    return self;
}
- (NSDictionary *)appearanceCharacteristicsKeyValues {
    NSMutableDictionary *values = [@{PDFAppearanceCharacteristicsKeyRotation: @(_rotation)} mutableCopy];
    values[PDFAppearanceCharacteristicsKeyBackgroundColor] = _backgroundColor;
    values[PDFAppearanceCharacteristicsKeyBorderColor] = _borderColor;
    values[PDFAppearanceCharacteristicsKeyCaption] = _caption;
    values[PDFAppearanceCharacteristicsKeyRolloverCaption] = _rolloverCaption;
    values[PDFAppearanceCharacteristicsKeyDownCaption] = _downCaption;
    return values;
}
- (id)copyWithZone:(NSZone *)zone {
    PDFAppearanceCharacteristics *copy = [[self.class allocWithZone:zone] init];
    copy.controlType = _controlType;
    copy.rotation = _rotation;
    copy.backgroundColor = _backgroundColor;
    copy.borderColor = _borderColor;
    copy.caption = _caption;
    copy.rolloverCaption = _rolloverCaption;
    copy.downCaption = _downCaption;
    return copy;
}
@end

@implementation PDFOutline {
    __weak PDFDocument *_document;
    __weak PDFOutline *_parent;
    NSMutableArray<PDFOutline *> *_children;
}
- (instancetype)init {
    if ((self = [super init])) {
        _children = [NSMutableArray new];
        _label = @"";
    }
    return self;
}
- (PDFDocument *)document { return _document; }
- (void)setDocument:(PDFDocument *)document {
    _document = document;
    for (PDFOutline *child in _children) [child setDocument:document];
}
- (PDFOutline *)parent { return _parent; }
- (NSUInteger)numberOfChildren { return _children.count; }
- (NSUInteger)index {
    PDFOutline *parent = _parent;
    return parent ? [parent->_children indexOfObjectIdenticalTo:self] : 0;
}
- (PDFOutline *)childAtIndex:(NSUInteger)index {
    if (index >= _children.count) [NSException raise:NSRangeException format:@"An outline with %lu children has none at %lu.", _children.count, index];
    return _children[index];
}
- (void)insertChild:(PDFOutline *)child atIndex:(NSUInteger)index {
    if (index > _children.count) [NSException raise:NSRangeException format:@"An outline with %lu children can't get one at %lu.", _children.count, index];
    [_children insertObject:child atIndex:index];
    child->_parent = self;
    [child setDocument:_document];
    [_document noteChange];
}
- (void)removeFromParent {
    PDFOutline *parent = _parent;
    if (!parent) return;
    [parent->_children removeObjectIdenticalTo:self];
    [_document noteChange];
    _parent = nil;
    [self setDocument:nil];
}
- (void)setLabel:(NSString *)label {
    _label = [label copy];
    [_document noteChange];
}
- (void)setIsOpen:(BOOL)isOpen {
    _isOpen = isOpen;
    [_document noteChange];
}
/// An item goes to a place or does something else, not both. Going to a place is an action as well.
- (PDFDestination *)destination { return [_action isKindOfClass:PDFActionGoTo.class] ? ((PDFActionGoTo *)_action).destination : nil; }
- (void)setDestination:(PDFDestination *)destination { self.action = destination ? [[PDFActionGoTo alloc] initWithDestination:destination] : nil; }
- (void)setAction:(PDFAction *)action {
    _action = action;
    [_document noteChange];
}
@end

/// No text is read from pages, so that a selection is always empty.
@implementation PDFSelection
- (instancetype)initWithDocument:(PDFDocument *)document { return [super init]; }
- (NSArray<PDFPage *> *)pages { return @[]; }
- (NSString *)string { return nil; }
- (NSAttributedString *)attributedString { return nil; }
- (NSRect)boundsForPage:(PDFPage *)page { return NSRectFromCGRect(CGRectNull); }
- (NSUInteger)numberOfTextRangesOnPage:(PDFPage *)page { return 0; }
- (NSRange)rangeAtIndex:(NSUInteger)index onPage:(PDFPage *)page { return NSMakeRange(NSNotFound, 0); }
- (NSArray<PDFSelection *> *)selectionsByLine { return @[]; }
- (void)addSelection:(PDFSelection *)selection {}
- (void)addSelections:(NSArray<PDFSelection *> *)selections {}
- (void)extendSelectionAtEnd:(NSInteger)count {}
- (void)extendSelectionAtStart:(NSInteger)count {}
- (void)extendSelectionForLineBoundaries {}
- (void)drawForPage:(PDFPage *)page active:(BOOL)active {}
- (void)drawForPage:(PDFPage *)page withBox:(PDFDisplayBox)box active:(BOOL)active {}
- (id)copyWithZone:(NSZone *)zone {
    PDFSelection *copy = [[self.class allocWithZone:zone] init];
    copy.color = _color;
    return copy;
}
@end
