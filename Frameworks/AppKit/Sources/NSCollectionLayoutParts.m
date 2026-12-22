#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

// The parts a compositional layout is described with: sizes, spacing,
// anchors, items, groups and sections. They only hold what they are made
// with, so they are written in Objective-C, where their factories, which
// Swift sees as initializers, can be written too. The layout itself, which
// works out the frames, is NSCollectionViewCompositionalLayout.swift; it reads
// a group's kind, count and item block through the keys of the
// NSCollectionLayoutGroup (AppKitLayoutParts) category below.

NS_ASSUME_NONNULL_BEGIN

/// How a group places what it holds.
typedef NS_ENUM(NSInteger, AppKitGroupKind) {
    AppKitGroupKindHorizontal = 0,
    AppKitGroupKindVertical = 1,
    AppKitGroupKindCustom = 2,
};

@interface NSCollectionLayoutItem ()
@property (readwrite) NSCollectionLayoutSize *layoutSize;
@property (readwrite) NSArray<NSCollectionLayoutSupplementaryItem *> *supplementaryItems;
/// Copies the receiver's values into another item.
- (void)copyItemValuesTo:(NSCollectionLayoutItem *)other;
@end

#pragma mark - Lengths and spacing

@implementation NSCollectionLayoutDimension {
    /// 0 fractional width, 1 fractional height, 2 absolute, 3 estimated.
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

- (BOOL)isFractionalWidth { return _kind == 0; }
- (BOOL)isFractionalHeight { return _kind == 1; }
- (BOOL)isAbsolute { return _kind == 2; }
- (BOOL)isEstimated { return _kind == 3; }
- (CGFloat)dimension { return _dimension; }

/// Dimensions do not change, so a copy is the dimension itself.
- (id)copyWithZone:(nullable NSZone *)zone { return self; }

- (BOOL)isEqual:(id)object {
    if (![object isKindOfClass:[NSCollectionLayoutDimension class]]) return NO;
    NSCollectionLayoutDimension *other = object;
    return other->_kind == _kind && other->_dimension == _dimension;
}

- (NSUInteger)hash { return (NSUInteger)_kind * 31u + (NSUInteger)(_dimension * 1000); }

/// The dimension in words, such as "fractionalWidth(0.5)".
- (NSString *)appKitText {
    NSArray *names = @[ @"fractionalWidth", @"fractionalHeight", @"absolute", @"estimated" ];
    return [NSString stringWithFormat:@"%@(%g)", names[(NSUInteger)_kind], _dimension];
}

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

/// Sizes do not change, so a copy is the size itself.
- (id)copyWithZone:(nullable NSZone *)zone { return self; }

- (BOOL)isEqual:(id)object {
    if (![object isKindOfClass:[NSCollectionLayoutSize class]]) return NO;
    NSCollectionLayoutSize *other = object;
    return [other->_widthDimension isEqual:_widthDimension] && [other->_heightDimension isEqual:_heightDimension];
}

- (NSUInteger)hash { return _widthDimension.hash ^ (_heightDimension.hash << 1); }

/// The size in words.
- (NSString *)appKitText {
    return [NSString stringWithFormat:@"%@ x %@", [_widthDimension valueForKey:@"appKitText"], [_heightDimension valueForKey:@"appKitText"]];
}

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

/// Spacing does not change, so a copy is the spacing itself.
- (id)copyWithZone:(nullable NSZone *)zone { return self; }

- (BOOL)isEqual:(id)object {
    if (![object isKindOfClass:[NSCollectionLayoutSpacing class]]) return NO;
    NSCollectionLayoutSpacing *other = object;
    return other->_spacing == _spacing && other->_flexible == _flexible;
}

- (NSUInteger)hash { return (NSUInteger)(_spacing * 1000) ^ (NSUInteger)_flexible; }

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

/// Edge spacing does not change, so a copy is the spacing itself.
- (id)copyWithZone:(nullable NSZone *)zone { return self; }

@end

@implementation NSCollectionLayoutAnchor {
    NSDirectionalRectEdge _edges;
    NSPoint _offset;
    BOOL _fractional;
}

+ (instancetype)anchorWithEdges:(NSDirectionalRectEdge)edges offset:(NSPoint)offset fractional:(BOOL)fractional {
    NSCollectionLayoutAnchor *made = [[self alloc] init];
    made->_edges = edges;
    made->_offset = offset;
    made->_fractional = fractional;
    return made;
}

+ (instancetype)layoutAnchorWithEdges:(NSDirectionalRectEdge)edges { return [self anchorWithEdges:edges offset:NSZeroPoint fractional:NO]; }
+ (instancetype)layoutAnchorWithEdges:(NSDirectionalRectEdge)edges absoluteOffset:(NSPoint)absoluteOffset {
    return [self anchorWithEdges:edges offset:absoluteOffset fractional:NO];
}
+ (instancetype)layoutAnchorWithEdges:(NSDirectionalRectEdge)edges fractionalOffset:(NSPoint)fractionalOffset {
    return [self anchorWithEdges:edges offset:fractionalOffset fractional:YES];
}

- (NSDirectionalRectEdge)edges { return _edges; }
- (NSPoint)offset { return _offset; }
- (BOOL)isAbsoluteOffset { return !_fractional; }
- (BOOL)isFractionalOffset { return _fractional; }

/// Anchors do not change, so a copy is the anchor itself.
- (id)copyWithZone:(nullable NSZone *)zone { return self; }

@end

#pragma mark - Items

@implementation NSCollectionLayoutItem {
    NSCollectionLayoutSize *_layoutSize;
    NSArray<NSCollectionLayoutSupplementaryItem *> *_supplementaryItems;
    NSCollectionLayoutEdgeSpacing *_edgeSpacing;
    NSDirectionalEdgeInsets _contentInsets;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _supplementaryItems = @[];
        NSCollectionLayoutSpacing *none = [NSCollectionLayoutSpacing fixedSpacing:0];
        _edgeSpacing = [NSCollectionLayoutEdgeSpacing spacingForLeading:none top:none trailing:none bottom:none];
    }
    return self;
}

/// QUIRK: a new item keeps no space around it, but reports edge spacing that is fixed at zero on every side rather than none; observed on macOS 27.0.1 through NSCollectionLayoutItem.edgeSpacing, pinned by CompositionalLayoutTests.
+ (instancetype)itemWithLayoutSize:(NSCollectionLayoutSize *)layoutSize {
    return [self itemWithLayoutSize:layoutSize supplementaryItems:@[]];
}

+ (instancetype)itemWithLayoutSize:(NSCollectionLayoutSize *)layoutSize supplementaryItems:(NSArray<NSCollectionLayoutSupplementaryItem *> *)supplementaryItems {
    NSCollectionLayoutItem *made = [[self alloc] init];
    made->_layoutSize = layoutSize;
    made->_supplementaryItems = [supplementaryItems copy];
    return made;
}

- (NSCollectionLayoutSize *)layoutSize { return _layoutSize; }
- (void)setLayoutSize:(NSCollectionLayoutSize *)layoutSize { _layoutSize = layoutSize; }
- (NSArray<NSCollectionLayoutSupplementaryItem *> *)supplementaryItems { return _supplementaryItems; }
- (void)setSupplementaryItems:(NSArray<NSCollectionLayoutSupplementaryItem *> *)items { _supplementaryItems = [items copy]; }
- (nullable NSCollectionLayoutEdgeSpacing *)edgeSpacing { return _edgeSpacing; }
- (void)setEdgeSpacing:(nullable NSCollectionLayoutEdgeSpacing *)edgeSpacing { _edgeSpacing = edgeSpacing; }
- (NSDirectionalEdgeInsets)contentInsets { return _contentInsets; }
- (void)setContentInsets:(NSDirectionalEdgeInsets)contentInsets { _contentInsets = contentInsets; }

- (void)copyItemValuesTo:(NSCollectionLayoutItem *)other {
    other->_layoutSize = _layoutSize;
    other->_supplementaryItems = _supplementaryItems;
    other->_edgeSpacing = _edgeSpacing;
    other->_contentInsets = _contentInsets;
}

/// An item of the same class with the same values.
- (id)copyWithZone:(nullable NSZone *)zone {
    NSCollectionLayoutItem *copy = [[[self class] allocWithZone:zone] init];
    [self copyItemValuesTo:copy];
    return copy;
}

@end

@implementation NSCollectionLayoutGroupCustomItem {
    NSRect _frame;
    NSInteger _zIndex;
}

+ (instancetype)customItemWithFrame:(NSRect)frame { return [self customItemWithFrame:frame zIndex:0]; }

+ (instancetype)customItemWithFrame:(NSRect)frame zIndex:(NSInteger)zIndex {
    NSCollectionLayoutGroupCustomItem *made = [[self alloc] init];
    made->_frame = frame;
    made->_zIndex = zIndex;
    return made;
}

- (NSRect)frame { return _frame; }
- (NSInteger)zIndex { return _zIndex; }

/// Custom items do not change, so a copy is the item itself.
- (id)copyWithZone:(nullable NSZone *)zone { return self; }

@end

@implementation NSCollectionLayoutGroup {
    NSArray<NSCollectionLayoutItem *> *_subitems;
    NSCollectionLayoutSpacing *_interItemSpacing;
    AppKitGroupKind _kind;
    NSInteger _count;
    NSCollectionLayoutGroupCustomItemProvider _itemProvider;
}

+ (instancetype)groupOfKind:(AppKitGroupKind)kind size:(NSCollectionLayoutSize *)size subitems:(NSArray<NSCollectionLayoutItem *> *)subitems count:(NSInteger)count {
    NSCollectionLayoutGroup *made = [self itemWithLayoutSize:size];
    made->_kind = kind;
    made->_subitems = [subitems copy];
    made->_count = count;
    made->_interItemSpacing = [NSCollectionLayoutSpacing fixedSpacing:0];
    return made;
}

+ (instancetype)horizontalGroupWithLayoutSize:(NSCollectionLayoutSize *)layoutSize subitem:(NSCollectionLayoutItem *)subitem count:(NSInteger)count {
    return [self groupOfKind:AppKitGroupKindHorizontal size:layoutSize subitems:@[ subitem ] count:count];
}

+ (instancetype)horizontalGroupWithLayoutSize:(NSCollectionLayoutSize *)layoutSize subitems:(NSArray<NSCollectionLayoutItem *> *)subitems {
    return [self groupOfKind:AppKitGroupKindHorizontal size:layoutSize subitems:subitems count:0];
}

+ (instancetype)verticalGroupWithLayoutSize:(NSCollectionLayoutSize *)layoutSize subitem:(NSCollectionLayoutItem *)subitem count:(NSInteger)count {
    return [self groupOfKind:AppKitGroupKindVertical size:layoutSize subitems:@[ subitem ] count:count];
}

+ (instancetype)verticalGroupWithLayoutSize:(NSCollectionLayoutSize *)layoutSize subitems:(NSArray<NSCollectionLayoutItem *> *)subitems {
    return [self groupOfKind:AppKitGroupKindVertical size:layoutSize subitems:subitems count:0];
}

+ (instancetype)customGroupWithLayoutSize:(NSCollectionLayoutSize *)layoutSize itemProvider:(NSCollectionLayoutGroupCustomItemProvider)itemProvider {
    NSCollectionLayoutGroup *made = [self groupOfKind:AppKitGroupKindCustom size:layoutSize subitems:@[] count:0];
    made->_itemProvider = [itemProvider copy];
    return made;
}

/// The group's own supplementary items, which a group may change after it is made.
- (NSArray<NSCollectionLayoutSupplementaryItem *> *)supplementaryItems { return [super supplementaryItems]; }
- (void)setSupplementaryItems:(NSArray<NSCollectionLayoutSupplementaryItem *> *)items { [super setSupplementaryItems:items]; }
- (nullable NSCollectionLayoutSpacing *)interItemSpacing { return _interItemSpacing; }
- (void)setInterItemSpacing:(nullable NSCollectionLayoutSpacing *)spacing { _interItemSpacing = spacing; }
- (NSArray<NSCollectionLayoutItem *> *)subitems { return _subitems; }

/// 0 across, 1 down, 2 by the item block.
- (NSInteger)appKitGroupKind { return _kind; }
/// How many times the one subitem repeats, or 0 when the subitems are placed while they fit.
- (NSInteger)appKitGroupCount { return _count; }
/// The block that places a custom group's items.
- (nullable id)appKitItemProvider { return _itemProvider; }

- (id)copyWithZone:(nullable NSZone *)zone {
    NSCollectionLayoutGroup *copy = [super copyWithZone:zone];
    copy->_subitems = _subitems;
    copy->_interItemSpacing = _interItemSpacing;
    copy->_kind = _kind;
    copy->_count = _count;
    copy->_itemProvider = _itemProvider;
    return copy;
}

/// The group drawn as an outline in text, one line for it and an indented line for each thing it holds.
- (NSString *)visualDescription {
    NSMutableString *text = [NSMutableString string];
    [self appendOutlineTo:text depth:0];
    return text;
}

- (void)appendOutlineTo:(NSMutableString *)text depth:(NSUInteger)depth {
    NSArray *kinds = @[ @"horizontal group", @"vertical group", @"custom group" ];
    NSString *indent = [@"" stringByPaddingToLength:depth * 2 withString:@" " startingAtIndex:0];
    [text appendFormat:@"%@+ %@ [%@]", indent, kinds[(NSUInteger)_kind], [self.layoutSize valueForKey:@"appKitText"]];
    if (_count > 0) [text appendFormat:@" x%ld", (long)_count];
    [text appendString:@"\n"];
    for (NSCollectionLayoutItem *item in _subitems) {
        if ([item isKindOfClass:[NSCollectionLayoutGroup class]]) {
            [(NSCollectionLayoutGroup *)item appendOutlineTo:text depth:depth + 1];
        } else {
            [text appendFormat:@"%@  - item [%@]\n", indent, [item.layoutSize valueForKey:@"appKitText"]];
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

/// QUIRK: a supplementary item is ordered above the item it is fastened to, at 1; observed on macOS 27.0.1 through NSCollectionLayoutSupplementaryItem.zIndex, pinned by CompositionalLayoutTests.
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
- (NSCollectionLayoutAnchor *)containerAnchor { return _containerAnchor; }
- (nullable NSCollectionLayoutAnchor *)itemAnchor { return _itemAnchor; }

/// Sets the kind, for the boundary items made below.
- (void)appKitSetElementKind:(NSString *)kind { _elementKind = [kind copy]; }

- (id)copyWithZone:(nullable NSZone *)zone {
    NSCollectionLayoutSupplementaryItem *copy = [super copyWithZone:zone];
    copy->_zIndex = _zIndex;
    copy->_elementKind = _elementKind;
    copy->_containerAnchor = _containerAnchor;
    copy->_itemAnchor = _itemAnchor;
    return copy;
}

@end

@implementation NSCollectionLayoutBoundarySupplementaryItem {
    BOOL _extendsBoundary;
    BOOL _pinToVisibleBounds;
    NSRectAlignment _alignment;
    NSPoint _offset;
}

/// QUIRK: a boundary item has no anchors and makes its section longer unless told otherwise; observed on macOS 27.0.1 through NSCollectionLayoutBoundarySupplementaryItem, pinned by CompositionalLayoutTests.
+ (instancetype)boundarySupplementaryItemWithLayoutSize:(NSCollectionLayoutSize *)layoutSize elementKind:(NSString *)elementKind alignment:(NSRectAlignment)alignment {
    return [self boundarySupplementaryItemWithLayoutSize:layoutSize elementKind:elementKind alignment:alignment absoluteOffset:NSZeroPoint];
}

+ (instancetype)boundarySupplementaryItemWithLayoutSize:(NSCollectionLayoutSize *)layoutSize elementKind:(NSString *)elementKind
                                              alignment:(NSRectAlignment)alignment absoluteOffset:(NSPoint)absoluteOffset {
    NSCollectionLayoutBoundarySupplementaryItem *made = [self itemWithLayoutSize:layoutSize];
    [made appKitSetElementKind:elementKind];
    made->_extendsBoundary = YES;
    made->_alignment = alignment;
    made->_offset = absoluteOffset;
    return made;
}

- (BOOL)extendsBoundary { return _extendsBoundary; }
- (void)setExtendsBoundary:(BOOL)flag { _extendsBoundary = flag; }
- (BOOL)pinToVisibleBounds { return _pinToVisibleBounds; }
- (void)setPinToVisibleBounds:(BOOL)flag { _pinToVisibleBounds = flag; }
- (NSRectAlignment)alignment { return _alignment; }
- (NSPoint)offset { return _offset; }

- (id)copyWithZone:(nullable NSZone *)zone {
    NSCollectionLayoutBoundarySupplementaryItem *copy = [super copyWithZone:zone];
    copy->_extendsBoundary = _extendsBoundary;
    copy->_pinToVisibleBounds = _pinToVisibleBounds;
    copy->_alignment = _alignment;
    copy->_offset = _offset;
    return copy;
}

@end

@implementation NSCollectionLayoutDecorationItem {
    NSInteger _zIndex;
    NSString *_elementKind;
}

+ (instancetype)backgroundDecorationItemWithElementKind:(NSString *)elementKind {
    NSCollectionLayoutDimension *whole = [NSCollectionLayoutDimension fractionalWidthDimension:1];
    NSCollectionLayoutDimension *tall = [NSCollectionLayoutDimension fractionalHeightDimension:1];
    NSCollectionLayoutDecorationItem *made = [self itemWithLayoutSize:[NSCollectionLayoutSize sizeWithWidthDimension:whole heightDimension:tall]];
    made->_elementKind = [elementKind copy];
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

@end

#pragma mark - Sections

@implementation NSCollectionLayoutSection {
    NSCollectionLayoutGroup *_group;
    NSDirectionalEdgeInsets _contentInsets;
    CGFloat _interGroupSpacing;
    NSCollectionLayoutSectionOrthogonalScrollingBehavior _orthogonalScrollingBehavior;
    NSArray<NSCollectionLayoutBoundarySupplementaryItem *> *_boundarySupplementaryItems;
    BOOL _supplementariesFollowContentInsets;
    NSCollectionLayoutSectionVisibleItemsInvalidationHandler _visibleItemsInvalidationHandler;
    NSArray<NSCollectionLayoutDecorationItem *> *_decorationItems;
}

+ (instancetype)sectionWithGroup:(NSCollectionLayoutGroup *)group {
    NSCollectionLayoutSection *made = [[self alloc] init];
    made->_group = group;
    made->_boundarySupplementaryItems = @[];
    made->_decorationItems = @[];
    made->_supplementariesFollowContentInsets = YES;
    return made;
}

- (NSDirectionalEdgeInsets)contentInsets { return _contentInsets; }
- (void)setContentInsets:(NSDirectionalEdgeInsets)insets { _contentInsets = insets; }
- (CGFloat)interGroupSpacing { return _interGroupSpacing; }
- (void)setInterGroupSpacing:(CGFloat)spacing { _interGroupSpacing = spacing; }
- (NSCollectionLayoutSectionOrthogonalScrollingBehavior)orthogonalScrollingBehavior { return _orthogonalScrollingBehavior; }
- (void)setOrthogonalScrollingBehavior:(NSCollectionLayoutSectionOrthogonalScrollingBehavior)behavior { _orthogonalScrollingBehavior = behavior; }
- (NSArray<NSCollectionLayoutBoundarySupplementaryItem *> *)boundarySupplementaryItems { return _boundarySupplementaryItems; }
- (void)setBoundarySupplementaryItems:(NSArray<NSCollectionLayoutBoundarySupplementaryItem *> *)items { _boundarySupplementaryItems = [items copy]; }
- (BOOL)supplementariesFollowContentInsets { return _supplementariesFollowContentInsets; }
- (void)setSupplementariesFollowContentInsets:(BOOL)flag { _supplementariesFollowContentInsets = flag; }
- (nullable NSCollectionLayoutSectionVisibleItemsInvalidationHandler)visibleItemsInvalidationHandler { return _visibleItemsInvalidationHandler; }
- (void)setVisibleItemsInvalidationHandler:(nullable NSCollectionLayoutSectionVisibleItemsInvalidationHandler)handler { _visibleItemsInvalidationHandler = [handler copy]; }
- (NSArray<NSCollectionLayoutDecorationItem *> *)decorationItems { return _decorationItems; }
- (void)setDecorationItems:(NSArray<NSCollectionLayoutDecorationItem *> *)items { _decorationItems = [items copy]; }

/// The group the section repeats.
- (NSCollectionLayoutGroup *)appKitGroup { return _group; }

- (id)copyWithZone:(nullable NSZone *)zone {
    NSCollectionLayoutSection *copy = [[[self class] allocWithZone:zone] init];
    copy->_group = _group;
    copy->_contentInsets = _contentInsets;
    copy->_interGroupSpacing = _interGroupSpacing;
    copy->_orthogonalScrollingBehavior = _orthogonalScrollingBehavior;
    copy->_boundarySupplementaryItems = _boundarySupplementaryItems;
    copy->_supplementariesFollowContentInsets = _supplementariesFollowContentInsets;
    copy->_visibleItemsInvalidationHandler = _visibleItemsInvalidationHandler;
    copy->_decorationItems = _decorationItems;
    return copy;
}

@end

@implementation NSCollectionViewCompositionalLayoutConfiguration {
    NSCollectionViewScrollDirection _scrollDirection;
    CGFloat _interSectionSpacing;
    NSArray<NSCollectionLayoutBoundarySupplementaryItem *> *_boundarySupplementaryItems;
}

/// QUIRK: a new configuration scrolls down with no space between sections; observed on macOS 27.0.1 through NSCollectionViewCompositionalLayoutConfiguration, pinned by CompositionalLayoutTests.
- (instancetype)init {
    self = [super init];
    if (self) _boundarySupplementaryItems = @[];
    return self;
}

- (NSCollectionViewScrollDirection)scrollDirection { return _scrollDirection; }
- (void)setScrollDirection:(NSCollectionViewScrollDirection)direction { _scrollDirection = direction; }
- (CGFloat)interSectionSpacing { return _interSectionSpacing; }
- (void)setInterSectionSpacing:(CGFloat)spacing { _interSectionSpacing = spacing; }
- (NSArray<NSCollectionLayoutBoundarySupplementaryItem *> *)boundarySupplementaryItems { return _boundarySupplementaryItems; }
- (void)setBoundarySupplementaryItems:(NSArray<NSCollectionLayoutBoundarySupplementaryItem *> *)items { _boundarySupplementaryItems = [items copy]; }

- (id)copyWithZone:(nullable NSZone *)zone {
    NSCollectionViewCompositionalLayoutConfiguration *copy = [[[self class] allocWithZone:zone] init];
    copy->_scrollDirection = _scrollDirection;
    copy->_interSectionSpacing = _interSectionSpacing;
    copy->_boundarySupplementaryItems = _boundarySupplementaryItems;
    return copy;
}

@end

NS_ASSUME_NONNULL_END
#endif
