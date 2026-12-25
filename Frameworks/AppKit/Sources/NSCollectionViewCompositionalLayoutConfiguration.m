#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

// The settings of a compositional layout as a whole. The parts a layout is
// described with (sizes, items, groups, sections) are CollectionViewCore's.

NS_ASSUME_NONNULL_BEGIN

@implementation NSCollectionViewCompositionalLayoutConfiguration {
    NSCollectionViewScrollDirection _scrollDirection;
    CGFloat _interSectionSpacing;
    NSArray<NSCollectionLayoutBoundarySupplementaryItem *> *_boundarySupplementaryItems;
}

/// QUIRK: a new configuration scrolls down with no space between sections; observed on macOS 27.0.1 through NSCollectionViewCompositionalLayoutConfiguration, pinned by CollectionLayoutTests.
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
