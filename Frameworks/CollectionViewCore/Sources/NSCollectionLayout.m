#import <CollectionViewCore/NSCollectionLayout.h>

// The parts a compositional layout is described with: sizes, spacing,
// anchors, items, groups and sections. They only hold what they are made
// with, so they are written in Objective-C, where their factories, which
// Swift sees as initializers, can be written too. The layouts themselves,
// which work out the frames, are AppKit's and UIKit's; each reads a group's
// arrangement, count and block and a section's group through the `_compat`
// properties.
//
// How the parts copy and compare was observed on the system's classes
// through AppKit on macOS 27.0 and through UIKit on Mac Catalyst 27.0, which
// behave alike; Tests/CollectionLayoutTests.swift pins it. A copy is always
// another object, and two parts are equal when what they were made with and
// what was set on them is.

NS_ASSUME_NONNULL_BEGIN

/// How a group places what it holds.
typedef NS_ENUM(NSInteger, CVCArrangement) {
    CVCArrangementHorizontal = 0,
    CVCArrangementVertical = 1,
    CVCArrangementCustom = 2,
};

/// What a group's count means.
typedef NS_ENUM(NSInteger, CVCCountKind) {
    CVCCountKindNone = 0,
    CVCCountKindEqualDivision = 1,
    CVCCountKindRepetition = 2,
};

/// Whether two objects are equal, or both nil.
static BOOL CVCEqual(id _Nullable first, id _Nullable second) {
    return first == second || (first && second && [first isEqual:second]);
}

static BOOL CVCInsetsEqual(NSDirectionalEdgeInsets first, NSDirectionalEdgeInsets second) {
    return first.top == second.top && first.leading == second.leading && first.bottom == second.bottom && first.trailing == second.trailing;
}

/// A dimension in words, such as `.fractionalWidth(0.5)`.
static NSString *CVCDimensionText(NSCollectionLayoutDimension *dimension) {
    NSString *name = dimension.isFractionalWidth ? @"fractionalWidth" : dimension.isFractionalHeight ? @"fractionalHeight"
        : dimension.isUniformAcrossSiblings ? @"uniformAcrossSiblings" : dimension.isEstimated ? @"estimated" : @"absolute";
    return [NSString stringWithFormat:@".%@(%g)", name, dimension.dimension];
}

@interface NSCollectionLayoutItem ()
/// Gives another item the receiver's own values.
- (void)copyItemValuesTo:(NSCollectionLayoutItem *)other;
/// Replaces the views fastened to the item, which a group may do after it is made.
- (void)setSupplementaryItems:(NSArray<NSCollectionLayoutSupplementaryItem *> *)items;
@end

@interface NSCollectionLayoutSupplementaryItem ()
/// Sets the kind, for the boundary items, which are made without an anchor.
- (void)setKind:(NSString *)kind;
@end

#pragma mark - Lengths and spacing

@implementation NSCollectionLayoutDimension {
    /// 0 fractional width, 1 fractional height, 2 absolute, 3 estimated, 4 an estimate siblings share.
    NSInteger _kind;
    CGFloat _dimension;
}

+ (instancetype)dimensionOfKind:(NSInteger)kind value:(CGFloat)value {
    NSCollectionLayoutDimension *made = [[self alloc] init];
    made->_kind = kind;
    made->_dimension = value;
    return made;
}

+ (instancetype)fractionalWidthDimension:(CGFloat)fractionalWidth { return [self dimensionOfKind:0 value:fractionalWidth]; }
+ (instancetype)fractionalHeightDimension:(CGFloat)fractionalHeight { return [self dimensionOfKind:1 value:fractionalHeight]; }
+ (instancetype)absoluteDimension:(CGFloat)absoluteDimension { return [self dimensionOfKind:2 value:absoluteDimension]; }
+ (instancetype)estimatedDimension:(CGFloat)estimatedDimension { return [self dimensionOfKind:3 value:estimatedDimension]; }
+ (instancetype)uniformAcrossSiblingsWithEstimate:(CGFloat)estimatedDimension { return [self dimensionOfKind:4 value:estimatedDimension]; }

- (BOOL)isFractionalWidth { return _kind == 0; }
- (BOOL)isFractionalHeight { return _kind == 1; }
- (BOOL)isAbsolute { return _kind == 2; }
/// QUIRK: an estimate that siblings share answers that it is an estimate too, and is not equal to a plain
/// estimate of the same number; observed on macOS 27.0 and Mac Catalyst 27.0, pinned by CollectionLayoutTests.
- (BOOL)isEstimated { return _kind == 3 || _kind == 4; }
- (BOOL)isUniformAcrossSiblings { return _kind == 4; }
- (CGFloat)dimension { return _dimension; }

- (id)copyWithZone:(nullable NSZone *)zone { return [[self class] dimensionOfKind:_kind value:_dimension]; }

- (BOOL)isEqual:(id)object {
    if (![object isKindOfClass:[NSCollectionLayoutDimension class]]) return NO;
    NSCollectionLayoutDimension *other = object;
    return other->_kind == _kind && other->_dimension == _dimension;
}

- (NSUInteger)hash { return (NSUInteger)_kind * 31u + @(_dimension).hash; }

@end

@implementation NSCollectionLayoutSize {
    NSCollectionLayoutDimension *_widthDimension;
    NSCollectionLayoutDimension *_heightDimension;
}

+ (instancetype)sizeWithWidthDimension:(NSCollectionLayoutDimension *)width heightDimension:(NSCollectionLayoutDimension *)height {
    NSCollectionLayoutSize *made = [[self alloc] init];
    made->_widthDimension = width;
    made->_heightDimension = height;
    return made;
}

- (NSCollectionLayoutDimension *)widthDimension { return _widthDimension; }
- (NSCollectionLayoutDimension *)heightDimension { return _heightDimension; }

- (id)copyWithZone:(nullable NSZone *)zone {
    return [[self class] sizeWithWidthDimension:_widthDimension heightDimension:_heightDimension];
}

- (BOOL)isEqual:(id)object {
    if (![object isKindOfClass:[NSCollectionLayoutSize class]]) return NO;
    NSCollectionLayoutSize *other = object;
    return CVCEqual(other->_widthDimension, _widthDimension) && CVCEqual(other->_heightDimension, _heightDimension);
}

- (NSUInteger)hash { return _widthDimension.hash ^ (_heightDimension.hash << 1); }

@end

@implementation NSCollectionLayoutSpacing {
    CGFloat _spacing;
    BOOL _flexible;
}

+ (instancetype)spacing:(CGFloat)spacing flexible:(BOOL)flexible {
    NSCollectionLayoutSpacing *made = [[self alloc] init];
    made->_spacing = spacing;
    made->_flexible = flexible;
    return made;
}

+ (instancetype)flexibleSpacing:(CGFloat)flexibleSpacing { return [self spacing:flexibleSpacing flexible:YES]; }
+ (instancetype)fixedSpacing:(CGFloat)fixedSpacing { return [self spacing:fixedSpacing flexible:NO]; }

- (CGFloat)spacing { return _spacing; }
- (BOOL)isFlexibleSpacing { return _flexible; }
- (BOOL)isFixedSpacing { return !_flexible; }

- (id)copyWithZone:(nullable NSZone *)zone { return [[self class] spacing:_spacing flexible:_flexible]; }

- (BOOL)isEqual:(id)object {
    if (![object isKindOfClass:[NSCollectionLayoutSpacing class]]) return NO;
    NSCollectionLayoutSpacing *other = object;
    return other->_spacing == _spacing && other->_flexible == _flexible;
}

- (NSUInteger)hash { return @(_spacing).hash ^ (NSUInteger)_flexible; }

@end

@implementation NSCollectionLayoutEdgeSpacing {
    NSCollectionLayoutSpacing *_leading;
    NSCollectionLayoutSpacing *_top;
    NSCollectionLayoutSpacing *_trailing;
    NSCollectionLayoutSpacing *_bottom;
}

+ (instancetype)spacingForLeading:(nullable NSCollectionLayoutSpacing *)leading top:(nullable NSCollectionLayoutSpacing *)top
                         trailing:(nullable NSCollectionLayoutSpacing *)trailing bottom:(nullable NSCollectionLayoutSpacing *)bottom {
    NSCollectionLayoutEdgeSpacing *made = [[self alloc] init];
    made->_leading = leading;
    made->_top = top;
    made->_trailing = trailing;
    made->_bottom = bottom;
    return made;
}

- (nullable NSCollectionLayoutSpacing *)leading { return _leading; }
- (nullable NSCollectionLayoutSpacing *)top { return _top; }
- (nullable NSCollectionLayoutSpacing *)trailing { return _trailing; }
- (nullable NSCollectionLayoutSpacing *)bottom { return _bottom; }

- (id)copyWithZone:(nullable NSZone *)zone {
    return [[self class] spacingForLeading:_leading top:_top trailing:_trailing bottom:_bottom];
}

- (BOOL)isEqual:(id)object {
    if (![object isKindOfClass:[NSCollectionLayoutEdgeSpacing class]]) return NO;
    NSCollectionLayoutEdgeSpacing *other = object;
    return CVCEqual(other->_leading, _leading) && CVCEqual(other->_top, _top) && CVCEqual(other->_trailing, _trailing) && CVCEqual(other->_bottom, _bottom);
}

- (NSUInteger)hash { return _leading.hash ^ (_top.hash << 1) ^ (_trailing.hash << 2) ^ (_bottom.hash << 3); }

@end

@implementation NSCollectionLayoutAnchor {
    NSUInteger _edges;
    CGPoint _offset;
    BOOL _fractional;
}

+ (instancetype)anchorWithEdges:(NSUInteger)edges offset:(CGPoint)offset fractional:(BOOL)fractional {
    NSCollectionLayoutAnchor *made = [[self alloc] init];
    made->_edges = edges;
    made->_offset = offset;
    made->_fractional = fractional;
    return made;
}

+ (instancetype)layoutAnchorWithEdges:(NSUInteger)edges { return [self anchorWithEdges:edges offset:CGPointZero fractional:NO]; }
+ (instancetype)layoutAnchorWithEdges:(NSUInteger)edges absoluteOffset:(CGPoint)absoluteOffset {
    return [self anchorWithEdges:edges offset:absoluteOffset fractional:NO];
}
+ (instancetype)layoutAnchorWithEdges:(NSUInteger)edges fractionalOffset:(CGPoint)fractionalOffset {
    return [self anchorWithEdges:edges offset:fractionalOffset fractional:YES];
}

- (NSUInteger)edges { return _edges; }
- (CGPoint)offset { return _offset; }
- (BOOL)isAbsoluteOffset { return !_fractional; }
- (BOOL)isFractionalOffset { return _fractional; }

- (id)copyWithZone:(nullable NSZone *)zone { return [[self class] anchorWithEdges:_edges offset:_offset fractional:_fractional]; }

- (BOOL)isEqual:(id)object {
    if (![object isKindOfClass:[NSCollectionLayoutAnchor class]]) return NO;
    NSCollectionLayoutAnchor *other = object;
    return other->_edges == _edges && CGPointEqualToPoint(other->_offset, _offset) && other->_fractional == _fractional;
}

- (NSUInteger)hash { return _edges * 31u + @(_offset.x).hash + (@(_offset.y).hash << 1) + (NSUInteger)_fractional; }

@end

#pragma mark - Items

@implementation NSCollectionLayoutItem {
    NSCollectionLayoutSize *_layoutSize;
    NSArray<NSCollectionLayoutSupplementaryItem *> *_supplementaryItems;
    NSCollectionLayoutEdgeSpacing *_edgeSpacing;
    NSDirectionalEdgeInsets _contentInsets;
}

/// QUIRK: a new item keeps no space around it, but reports edge spacing that is fixed at zero on every side
/// rather than none, and its size is a copy of the one it is made with; observed on macOS 27.0 and Mac
/// Catalyst 27.0 through NSCollectionLayoutItem.edgeSpacing and layoutSize, pinned by CollectionLayoutTests.
- (instancetype)init {
    self = [super init];
    if (self) {
        _supplementaryItems = @[];
        NSCollectionLayoutSpacing *none = [NSCollectionLayoutSpacing fixedSpacing:0];
        _edgeSpacing = [NSCollectionLayoutEdgeSpacing spacingForLeading:none top:none trailing:none bottom:none];
    }
    return self;
}

+ (instancetype)itemWithLayoutSize:(NSCollectionLayoutSize *)layoutSize {
    return [self itemWithLayoutSize:layoutSize supplementaryItems:@[]];
}

+ (instancetype)itemWithLayoutSize:(NSCollectionLayoutSize *)layoutSize supplementaryItems:(NSArray<NSCollectionLayoutSupplementaryItem *> *)supplementaryItems {
    NSCollectionLayoutItem *made = [[self alloc] init];
    made->_layoutSize = [layoutSize copy];
    made->_supplementaryItems = [supplementaryItems copy];
    return made;
}

- (NSCollectionLayoutSize *)layoutSize { return _layoutSize; }
- (NSArray<NSCollectionLayoutSupplementaryItem *> *)supplementaryItems { return _supplementaryItems; }
- (void)setSupplementaryItems:(NSArray<NSCollectionLayoutSupplementaryItem *> *)items { _supplementaryItems = [items copy]; }
- (nullable NSCollectionLayoutEdgeSpacing *)edgeSpacing { return _edgeSpacing; }
- (void)setEdgeSpacing:(nullable NSCollectionLayoutEdgeSpacing *)edgeSpacing { _edgeSpacing = [edgeSpacing copy]; }
- (NSDirectionalEdgeInsets)contentInsets { return _contentInsets; }
- (void)setContentInsets:(NSDirectionalEdgeInsets)contentInsets { _contentInsets = contentInsets; }

- (void)copyItemValuesTo:(NSCollectionLayoutItem *)other {
    other->_layoutSize = [_layoutSize copy];
    other->_supplementaryItems = _supplementaryItems;
    other->_edgeSpacing = _edgeSpacing;
    other->_contentInsets = _contentInsets;
}

/// Another item of the same class with the same values.
- (id)copyWithZone:(nullable NSZone *)zone {
    NSCollectionLayoutItem *copy = [[[self class] allocWithZone:zone] init];
    [self copyItemValuesTo:copy];
    return copy;
}

/// QUIRK: an item compares what an item has, so it is equal to a group or a supplementary item made with the
/// same size, which does not find itself equal to the item; observed on macOS 27.0 and Mac Catalyst 27.0,
/// pinned by CollectionLayoutTests.
- (BOOL)isEqual:(id)object {
    if (object == self) return YES;
    if (![object isKindOfClass:[NSCollectionLayoutItem class]]) return NO;
    NSCollectionLayoutItem *other = object;
    return CVCEqual(other->_layoutSize, _layoutSize) && CVCEqual(other->_supplementaryItems, _supplementaryItems)
        && CVCEqual(other->_edgeSpacing, _edgeSpacing) && CVCInsetsEqual(other->_contentInsets, _contentInsets);
}

- (NSUInteger)hash { return _layoutSize.hash; }

@end

@implementation NSCollectionLayoutGroupCustomItem {
    CGRect _frame;
    NSInteger _zIndex;
}

+ (instancetype)customItemWithFrame:(CGRect)frame { return [self customItemWithFrame:frame zIndex:0]; }

+ (instancetype)customItemWithFrame:(CGRect)frame zIndex:(NSInteger)zIndex {
    NSCollectionLayoutGroupCustomItem *made = [[self alloc] init];
    made->_frame = frame;
    made->_zIndex = zIndex;
    return made;
}

- (CGRect)frame { return _frame; }
- (NSInteger)zIndex { return _zIndex; }

- (id)copyWithZone:(nullable NSZone *)zone { return [[self class] customItemWithFrame:_frame zIndex:_zIndex]; }

@end

@implementation NSCollectionLayoutGroup {
    NSArray<NSCollectionLayoutItem *> *_subitems;
    NSCollectionLayoutSpacing *_interItemSpacing;
    CVCArrangement _arrangement;
    NSInteger _count;
    CVCCountKind _countKind;
    NSCollectionLayoutGroupCustomItemProvider _itemProvider;
}

/// QUIRK: a group holds copies of the items it is made with, and a new group's spacing between them is fixed
/// at zero rather than none; observed on macOS 27.0 and Mac Catalyst 27.0, pinned by CollectionLayoutTests.
+ (instancetype)groupWithArrangement:(CVCArrangement)arrangement size:(NSCollectionLayoutSize *)size subitems:(NSArray<NSCollectionLayoutItem *> *)subitems
                               count:(NSInteger)count countKind:(CVCCountKind)countKind {
    NSCollectionLayoutGroup *made = [self itemWithLayoutSize:size];
    made->_arrangement = arrangement;
    made->_subitems = [[NSArray alloc] initWithArray:subitems copyItems:YES];
    made->_count = count;
    made->_countKind = countKind;
    made->_interItemSpacing = [NSCollectionLayoutSpacing fixedSpacing:0];
    return made;
}

+ (instancetype)horizontalGroupWithLayoutSize:(NSCollectionLayoutSize *)layoutSize repeatingSubitem:(NSCollectionLayoutItem *)subitem count:(NSInteger)count {
    return [self groupWithArrangement:CVCArrangementHorizontal size:layoutSize subitems:@[ subitem ] count:count countKind:CVCCountKindRepetition];
}

+ (instancetype)horizontalGroupWithLayoutSize:(NSCollectionLayoutSize *)layoutSize subitems:(NSArray<NSCollectionLayoutItem *> *)subitems {
    return [self groupWithArrangement:CVCArrangementHorizontal size:layoutSize subitems:subitems count:0 countKind:CVCCountKindNone];
}

+ (instancetype)verticalGroupWithLayoutSize:(NSCollectionLayoutSize *)layoutSize repeatingSubitem:(NSCollectionLayoutItem *)subitem count:(NSInteger)count {
    return [self groupWithArrangement:CVCArrangementVertical size:layoutSize subitems:@[ subitem ] count:count countKind:CVCCountKindRepetition];
}

+ (instancetype)verticalGroupWithLayoutSize:(NSCollectionLayoutSize *)layoutSize subitems:(NSArray<NSCollectionLayoutItem *> *)subitems {
    return [self groupWithArrangement:CVCArrangementVertical size:layoutSize subitems:subitems count:0 countKind:CVCCountKindNone];
}

+ (instancetype)customGroupWithLayoutSize:(NSCollectionLayoutSize *)layoutSize itemProvider:(NSCollectionLayoutGroupCustomItemProvider)itemProvider {
    NSCollectionLayoutGroup *made = [self groupWithArrangement:CVCArrangementCustom size:layoutSize subitems:@[] count:0 countKind:CVCCountKindNone];
    made->_itemProvider = [itemProvider copy];
    return made;
}

+ (instancetype)horizontalGroupWithLayoutSize:(NSCollectionLayoutSize *)layoutSize subitem:(NSCollectionLayoutItem *)subitem count:(NSInteger)count {
    return [self groupWithArrangement:CVCArrangementHorizontal size:layoutSize subitems:@[ subitem ] count:count countKind:CVCCountKindEqualDivision];
}

+ (instancetype)verticalGroupWithLayoutSize:(NSCollectionLayoutSize *)layoutSize subitem:(NSCollectionLayoutItem *)subitem count:(NSInteger)count {
    return [self groupWithArrangement:CVCArrangementVertical size:layoutSize subitems:@[ subitem ] count:count countKind:CVCCountKindEqualDivision];
}

/// The group's own supplementary items, which a group may change after it is made.
- (NSArray<NSCollectionLayoutSupplementaryItem *> *)supplementaryItems { return [super supplementaryItems]; }
- (void)setSupplementaryItems:(NSArray<NSCollectionLayoutSupplementaryItem *> *)items { [super setSupplementaryItems:items]; }
- (nullable NSCollectionLayoutSpacing *)interItemSpacing { return _interItemSpacing; }
- (void)setInterItemSpacing:(nullable NSCollectionLayoutSpacing *)spacing { _interItemSpacing = [spacing copy]; }
- (NSArray<NSCollectionLayoutItem *> *)subitems { return _subitems; }

- (NSInteger)_compatArrangement { return _arrangement; }
- (NSInteger)_compatCount { return _count; }
- (NSInteger)_compatCountKind { return _countKind; }
- (nullable NSCollectionLayoutGroupCustomItemProvider)_compatItemProvider { return _itemProvider; }

- (id)copyWithZone:(nullable NSZone *)zone {
    NSCollectionLayoutGroup *copy = [super copyWithZone:zone];
    copy->_subitems = [[NSArray alloc] initWithArray:_subitems copyItems:YES];
    copy->_interItemSpacing = _interItemSpacing;
    copy->_arrangement = _arrangement;
    copy->_count = _count;
    copy->_countKind = _countKind;
    copy->_itemProvider = _itemProvider;
    return copy;
}

- (BOOL)isEqual:(id)object {
    if (object == self) return YES;
    if (![object isKindOfClass:[NSCollectionLayoutGroup class]] || ![super isEqual:object]) return NO;
    NSCollectionLayoutGroup *other = object;
    return other->_arrangement == _arrangement && other->_count == _count && other->_countKind == _countKind
        && CVCEqual(other->_subitems, _subitems) && CVCEqual(other->_interItemSpacing, _interItemSpacing) && other->_itemProvider == _itemProvider;
}

- (NSUInteger)hash { return [super hash] ^ (NSUInteger)_arrangement; }

/// The group as an outline in text: a line for it and an indented line for each thing it holds.
- (NSString *)visualDescription {
    NSMutableString *text = [NSMutableString string];
    [self appendOutlineTo:text depth:0];
    return text;
}

- (void)appendOutlineTo:(NSMutableString *)text depth:(NSUInteger)depth {
    NSArray *kinds = @[ @"horizontal group", @"vertical group", @"custom group" ];
    NSString *indent = [@"" stringByPaddingToLength:depth * 2 withString:@" " startingAtIndex:0];
    NSCollectionLayoutSize *size = self.layoutSize;
    [text appendFormat:@"%@+ %@ {%@, %@}", indent, kinds[(NSUInteger)_arrangement], CVCDimensionText(size.widthDimension), CVCDimensionText(size.heightDimension)];
    if (_count > 0) [text appendFormat:@" x%ld", (long)_count];
    [text appendString:@"\n"];
    for (NSCollectionLayoutItem *item in _subitems) {
        if ([item isKindOfClass:[NSCollectionLayoutGroup class]]) {
            [(NSCollectionLayoutGroup *)item appendOutlineTo:text depth:depth + 1];
        } else {
            NSCollectionLayoutSize *itemSize = item.layoutSize;
            [text appendFormat:@"%@  - item {%@, %@}\n", indent, CVCDimensionText(itemSize.widthDimension), CVCDimensionText(itemSize.heightDimension)];
        }
    }
}

@end

@implementation NSCollectionLayoutSupplementaryItem {
    NSInteger _zIndex;
    NSString *_elementKind;
    NSCollectionLayoutAnchor *_containerAnchor;
    NSCollectionLayoutAnchor *_itemAnchor;
}

/// QUIRK: a supplementary item is ordered above the item it is fastened to, at 1; observed on macOS 27.0 and
/// Mac Catalyst 27.0 through NSCollectionLayoutSupplementaryItem.zIndex, pinned by CollectionLayoutTests.
- (instancetype)init {
    self = [super init];
    if (self) _zIndex = 1;
    return self;
}

+ (instancetype)supplementaryItemWithLayoutSize:(NSCollectionLayoutSize *)layoutSize elementKind:(NSString *)elementKind containerAnchor:(NSCollectionLayoutAnchor *)containerAnchor {
    NSCollectionLayoutSupplementaryItem *made = [self itemWithLayoutSize:layoutSize];
    made->_elementKind = [elementKind copy];
    made->_containerAnchor = containerAnchor;
    return made;
}

+ (instancetype)supplementaryItemWithLayoutSize:(NSCollectionLayoutSize *)layoutSize elementKind:(NSString *)elementKind
                                containerAnchor:(NSCollectionLayoutAnchor *)containerAnchor itemAnchor:(NSCollectionLayoutAnchor *)itemAnchor {
    NSCollectionLayoutSupplementaryItem *made = [self supplementaryItemWithLayoutSize:layoutSize elementKind:elementKind containerAnchor:containerAnchor];
    made->_itemAnchor = itemAnchor;
    return made;
}

- (NSInteger)zIndex { return _zIndex; }
- (void)setZIndex:(NSInteger)zIndex { _zIndex = zIndex; }
- (NSString *)elementKind { return _elementKind; }
- (nullable NSCollectionLayoutAnchor *)containerAnchor { return _containerAnchor; }
- (nullable NSCollectionLayoutAnchor *)itemAnchor { return _itemAnchor; }

- (void)setKind:(NSString *)kind { _elementKind = [kind copy]; }

- (id)copyWithZone:(nullable NSZone *)zone {
    NSCollectionLayoutSupplementaryItem *copy = [super copyWithZone:zone];
    copy->_zIndex = _zIndex;
    copy->_elementKind = _elementKind;
    copy->_containerAnchor = _containerAnchor;
    copy->_itemAnchor = _itemAnchor;
    return copy;
}

- (BOOL)isEqual:(id)object {
    if (object == self) return YES;
    if (![object isKindOfClass:[NSCollectionLayoutSupplementaryItem class]] || ![super isEqual:object]) return NO;
    NSCollectionLayoutSupplementaryItem *other = object;
    return other->_zIndex == _zIndex && CVCEqual(other->_elementKind, _elementKind) && CVCEqual(other->_containerAnchor, _containerAnchor)
        && CVCEqual(other->_itemAnchor, _itemAnchor);
}

- (NSUInteger)hash { return [super hash] ^ _elementKind.hash; }

@end

@implementation NSCollectionLayoutBoundarySupplementaryItem {
    BOOL _extendsBoundary;
    BOOL _pinToVisibleBounds;
    NSInteger _alignment;
    CGPoint _offset;
}

/// QUIRK: a boundary item has no anchors and makes its section longer unless told otherwise; observed on
/// macOS 27.0 and Mac Catalyst 27.0 through NSCollectionLayoutBoundarySupplementaryItem, pinned by
/// CollectionLayoutTests.
+ (instancetype)boundarySupplementaryItemWithLayoutSize:(NSCollectionLayoutSize *)layoutSize elementKind:(NSString *)elementKind alignment:(NSInteger)alignment {
    return [self boundarySupplementaryItemWithLayoutSize:layoutSize elementKind:elementKind alignment:alignment absoluteOffset:CGPointZero];
}

+ (instancetype)boundarySupplementaryItemWithLayoutSize:(NSCollectionLayoutSize *)layoutSize elementKind:(NSString *)elementKind
                                              alignment:(NSInteger)alignment absoluteOffset:(CGPoint)absoluteOffset {
    NSCollectionLayoutBoundarySupplementaryItem *made = [self itemWithLayoutSize:layoutSize];
    [made setKind:elementKind];
    made->_extendsBoundary = YES;
    made->_alignment = alignment;
    made->_offset = absoluteOffset;
    return made;
}

- (BOOL)extendsBoundary { return _extendsBoundary; }
- (void)setExtendsBoundary:(BOOL)flag { _extendsBoundary = flag; }
- (BOOL)pinToVisibleBounds { return _pinToVisibleBounds; }
- (void)setPinToVisibleBounds:(BOOL)flag { _pinToVisibleBounds = flag; }
- (NSInteger)alignment { return _alignment; }
- (CGPoint)offset { return _offset; }

- (id)copyWithZone:(nullable NSZone *)zone {
    NSCollectionLayoutBoundarySupplementaryItem *copy = [super copyWithZone:zone];
    copy->_extendsBoundary = _extendsBoundary;
    copy->_pinToVisibleBounds = _pinToVisibleBounds;
    copy->_alignment = _alignment;
    copy->_offset = _offset;
    return copy;
}

- (BOOL)isEqual:(id)object {
    if (object == self) return YES;
    if (![object isKindOfClass:[NSCollectionLayoutBoundarySupplementaryItem class]] || ![super isEqual:object]) return NO;
    NSCollectionLayoutBoundarySupplementaryItem *other = object;
    return other->_extendsBoundary == _extendsBoundary && other->_pinToVisibleBounds == _pinToVisibleBounds && other->_alignment == _alignment
        && CGPointEqualToPoint(other->_offset, _offset);
}

- (NSUInteger)hash { return [super hash] ^ (NSUInteger)_alignment; }

@end

@implementation NSCollectionLayoutDecorationItem {
    NSInteger _zIndex;
    NSString *_elementKind;
}

/// QUIRK: a background keeps no edge spacing at all, where other items report spacing fixed at zero;
/// observed on macOS 27.0 and Mac Catalyst 27.0, pinned by CollectionLayoutTests.
+ (instancetype)backgroundDecorationItemWithElementKind:(NSString *)elementKind {
    NSCollectionLayoutDimension *wide = [NSCollectionLayoutDimension fractionalWidthDimension:1];
    NSCollectionLayoutDimension *tall = [NSCollectionLayoutDimension fractionalHeightDimension:1];
    NSCollectionLayoutDecorationItem *made = [self itemWithLayoutSize:[NSCollectionLayoutSize sizeWithWidthDimension:wide heightDimension:tall]];
    made->_elementKind = [elementKind copy];
    made.edgeSpacing = nil;
    return made;
}

- (NSInteger)zIndex { return _zIndex; }
- (void)setZIndex:(NSInteger)zIndex { _zIndex = zIndex; }
- (NSString *)elementKind { return _elementKind; }

- (id)copyWithZone:(nullable NSZone *)zone {
    NSCollectionLayoutDecorationItem *copy = [super copyWithZone:zone];
    copy->_zIndex = _zIndex;
    copy->_elementKind = _elementKind;
    return copy;
}

- (BOOL)isEqual:(id)object {
    if (object == self) return YES;
    if (![object isKindOfClass:[NSCollectionLayoutDecorationItem class]] || ![super isEqual:object]) return NO;
    NSCollectionLayoutDecorationItem *other = object;
    return other->_zIndex == _zIndex && CVCEqual(other->_elementKind, _elementKind);
}

- (NSUInteger)hash { return [super hash] ^ _elementKind.hash; }

@end

#pragma mark - Sections

/// The rate the scrolling behavior implies. UIKit names it, with the other rates, as a constant of its own.
static const CGFloat CVCDecelerationRateAutomatic = -1;

@implementation UICollectionLayoutSectionOrthogonalScrollingProperties {
    CGFloat _decelerationRate;
    NSInteger _bounce;
}

- (instancetype)init {
    self = [super init];
    if (self) _decelerationRate = CVCDecelerationRateAutomatic;
    return self;
}

- (CGFloat)decelerationRate { return _decelerationRate; }
- (void)setDecelerationRate:(CGFloat)rate { _decelerationRate = rate; }
- (NSInteger)bounce { return _bounce; }
- (void)setBounce:(NSInteger)bounce { _bounce = bounce; }

- (id)copyWithZone:(nullable NSZone *)zone {
    UICollectionLayoutSectionOrthogonalScrollingProperties *copy = [[[self class] allocWithZone:zone] init];
    copy->_decelerationRate = _decelerationRate;
    copy->_bounce = _bounce;
    return copy;
}

- (BOOL)isEqual:(id)object {
    if (![object isKindOfClass:[UICollectionLayoutSectionOrthogonalScrollingProperties class]]) return NO;
    UICollectionLayoutSectionOrthogonalScrollingProperties *other = object;
    return other->_decelerationRate == _decelerationRate && other->_bounce == _bounce;
}

- (NSUInteger)hash { return @(_decelerationRate).hash ^ (NSUInteger)_bounce; }

@end

@implementation NSCollectionLayoutSection {
    NSCollectionLayoutGroup *_group;
    NSDirectionalEdgeInsets _contentInsets;
    CGFloat _interGroupSpacing;
    NSInteger _contentInsetsReference;
    NSInteger _supplementaryContentInsetsReference;
    NSInteger _orthogonalScrollingBehavior;
    UICollectionLayoutSectionOrthogonalScrollingProperties *_orthogonalScrollingProperties;
    NSArray<NSCollectionLayoutBoundarySupplementaryItem *> *_boundarySupplementaryItems;
    BOOL _supplementariesFollowContentInsets;
    NSCollectionLayoutSectionVisibleItemsInvalidationHandler _visibleItemsInvalidationHandler;
    NSArray<NSCollectionLayoutDecorationItem *> *_decorationItems;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _boundarySupplementaryItems = @[];
        _decorationItems = @[];
        _supplementariesFollowContentInsets = YES;
        _orthogonalScrollingProperties = [[UICollectionLayoutSectionOrthogonalScrollingProperties alloc] init];
    }
    return self;
}

+ (instancetype)sectionWithGroup:(NSCollectionLayoutGroup *)group {
    NSCollectionLayoutSection *made = [[self alloc] init];
    made->_group = group;
    return made;
}

- (NSDirectionalEdgeInsets)contentInsets { return _contentInsets; }
- (void)setContentInsets:(NSDirectionalEdgeInsets)insets { _contentInsets = insets; }
- (CGFloat)interGroupSpacing { return _interGroupSpacing; }
- (void)setInterGroupSpacing:(CGFloat)spacing { _interGroupSpacing = spacing; }
- (NSInteger)contentInsetsReference { return _contentInsetsReference; }
- (void)setContentInsetsReference:(NSInteger)reference { _contentInsetsReference = reference; }
- (NSInteger)supplementaryContentInsetsReference { return _supplementaryContentInsetsReference; }
/// QUIRK: any choice here, the automatic one too, stops the boundary items from following the content insets. Observed on
/// Mac Catalyst 27.0, pinned by CollectionLayoutTests.
- (void)setSupplementaryContentInsetsReference:(NSInteger)reference {
    _supplementaryContentInsetsReference = reference;
    _supplementariesFollowContentInsets = NO;
}
- (NSInteger)orthogonalScrollingBehavior { return _orthogonalScrollingBehavior; }
- (void)setOrthogonalScrollingBehavior:(NSInteger)behavior { _orthogonalScrollingBehavior = behavior; }
- (UICollectionLayoutSectionOrthogonalScrollingProperties *)orthogonalScrollingProperties { return _orthogonalScrollingProperties; }
- (NSArray<NSCollectionLayoutBoundarySupplementaryItem *> *)boundarySupplementaryItems { return _boundarySupplementaryItems; }
- (void)setBoundarySupplementaryItems:(NSArray<NSCollectionLayoutBoundarySupplementaryItem *> *)items { _boundarySupplementaryItems = [items copy]; }
- (BOOL)supplementariesFollowContentInsets { return _supplementariesFollowContentInsets; }
/// QUIRK: following the content insets beside a reference of their own raises; observed on Mac Catalyst 27.0, pinned by
/// runContentInsetsReferenceTests in UIKit's tests.
- (void)setSupplementariesFollowContentInsets:(BOOL)flag {
    if (flag && _supplementaryContentInsetsReference != 0) {
        [NSException raise:NSInternalInconsistencyException format:@"The boundary items can't follow the content insets and have a reference for their insets: set one of supplementariesFollowContentInsets and supplementaryContentInsetsReference."];
    }
    _supplementariesFollowContentInsets = flag;
}
- (nullable NSCollectionLayoutSectionVisibleItemsInvalidationHandler)visibleItemsInvalidationHandler { return _visibleItemsInvalidationHandler; }
- (void)setVisibleItemsInvalidationHandler:(nullable NSCollectionLayoutSectionVisibleItemsInvalidationHandler)handler { _visibleItemsInvalidationHandler = [handler copy]; }
- (NSArray<NSCollectionLayoutDecorationItem *> *)decorationItems { return _decorationItems; }
/// QUIRK: a section keeps copies of the backgrounds it is given, and the boundary items themselves; observed
/// on macOS 27.0 and Mac Catalyst 27.0, pinned by CollectionLayoutTests.
- (void)setDecorationItems:(NSArray<NSCollectionLayoutDecorationItem *> *)items { _decorationItems = [[NSArray alloc] initWithArray:items copyItems:YES]; }

- (NSCollectionLayoutGroup *)_compatGroup { return _group; }

/// Another section with the same values; its scrolling properties are a copy too.
- (id)copyWithZone:(nullable NSZone *)zone {
    NSCollectionLayoutSection *copy = [[[self class] allocWithZone:zone] init];
    copy->_group = _group;
    copy->_contentInsets = _contentInsets;
    copy->_interGroupSpacing = _interGroupSpacing;
    copy->_contentInsetsReference = _contentInsetsReference;
    copy->_supplementaryContentInsetsReference = _supplementaryContentInsetsReference;
    copy->_orthogonalScrollingBehavior = _orthogonalScrollingBehavior;
    copy->_orthogonalScrollingProperties = [_orthogonalScrollingProperties copy];
    copy->_boundarySupplementaryItems = _boundarySupplementaryItems;
    copy->_supplementariesFollowContentInsets = _supplementariesFollowContentInsets;
    copy->_visibleItemsInvalidationHandler = _visibleItemsInvalidationHandler;
    copy->_decorationItems = [[NSArray alloc] initWithArray:_decorationItems copyItems:YES];
    return copy;
}

- (BOOL)isEqual:(id)object {
    if (object == self) return YES;
    if (![object isKindOfClass:[NSCollectionLayoutSection class]]) return NO;
    NSCollectionLayoutSection *other = object;
    return CVCEqual(other->_group, _group) && CVCInsetsEqual(other->_contentInsets, _contentInsets) && other->_interGroupSpacing == _interGroupSpacing
        && other->_contentInsetsReference == _contentInsetsReference && other->_supplementaryContentInsetsReference == _supplementaryContentInsetsReference
        && other->_orthogonalScrollingBehavior == _orthogonalScrollingBehavior && CVCEqual(other->_orthogonalScrollingProperties, _orthogonalScrollingProperties)
        && CVCEqual(other->_boundarySupplementaryItems, _boundarySupplementaryItems)
        && other->_supplementariesFollowContentInsets == _supplementariesFollowContentInsets && CVCEqual(other->_decorationItems, _decorationItems);
}

- (NSUInteger)hash { return _group.hash; }

@end

NS_ASSUME_NONNULL_END
