#import <Foundation/Foundation.h>
#import <AppKit/NSCollectionViewLayout.h>
#import <AppKit/AppKitPlaceholderTypes.h>

NS_ASSUME_NONNULL_BEGIN

/// Which parts of a flow layout need working out again.
API_UNAVAILABLE(macCatalyst) @interface NSCollectionViewFlowLayoutInvalidationContext : NSCollectionViewLayoutInvalidationContext
/// Whether the sizes and spacing the delegate gives need asking for again; yes in a new context.
@property BOOL invalidateFlowLayoutDelegateMetrics API_UNAVAILABLE(macCatalyst);
/// Whether the layout's own sizes and spacing need reading again; yes in a new context.
@property BOOL invalidateFlowLayoutAttributes API_UNAVAILABLE(macCatalyst);
@end

/// A layout that puts items one after another in lines, wrapping at the
/// collection view's edge, each section below the last with its header and
/// footer across the width.
@interface NSCollectionViewFlowLayout : NSCollectionViewLayout

/// Makes a flow layout with items 50 by 50, 10 points apart.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes a layout from an archive; the archive's values are not read yet, so it has the defaults.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

/// The least space between lines.
@property CGFloat minimumLineSpacing;
/// The least space between items in a line.
@property CGFloat minimumInteritemSpacing;
/// The size of every item.
@property NSSize itemSize;
/// An estimate of the items' size; kept only.
@property NSSize estimatedItemSize;
/// Whether lines run across and grow down, or run down and grow across.
@property NSCollectionViewScrollDirection scrollDirection;
/// The size of each section's header: its height, or its width when scrolling across.
@property NSSize headerReferenceSize;
/// The size of each section's footer.
@property NSSize footerReferenceSize;
/// The space around each section's items.
@property NSEdgeInsets sectionInset;
/// Whether headers stay at the top while their sections scroll; kept only.
@property BOOL sectionHeadersPinToVisibleBounds;
/// Whether footers stay at the bottom while their sections scroll; kept only.
@property BOOL sectionFootersPinToVisibleBounds;
/// Whether a section is collapsed: never.
- (BOOL)sectionAtIndexIsCollapsed:(NSUInteger)sectionIndex;
/// Collapsing sections is not kept.
- (void)collapseSectionAtIndex:(NSUInteger)sectionIndex;
/// Expanding sections does nothing, as none collapse.
- (void)expandSectionAtIndex:(NSUInteger)sectionIndex;

@end

NS_ASSUME_NONNULL_END
