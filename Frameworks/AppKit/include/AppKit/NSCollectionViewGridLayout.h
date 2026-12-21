#import <Foundation/Foundation.h>
#import <AppKit/NSCollectionViewLayout.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSColor;

NS_ASSUME_NONNULL_BEGIN

/// A layout that puts items in a grid of equal cells that share the
/// collection view's width.
@interface NSCollectionViewGridLayout : NSCollectionViewLayout

/// Makes a grid layout with no margins, spacing or limits.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes a layout from an archive; the archive's values are not read yet, so it has the defaults.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

/// The space inside the collection view's edges.
@property NSEdgeInsets margins;
/// The least space between items in a row.
@property CGFloat minimumInteritemSpacing;
/// The least space between rows.
@property CGFloat minimumLineSpacing;
/// The most rows, or 0 for no limit.
@property NSUInteger maximumNumberOfRows;
/// The most columns, or 0 for no limit.
@property NSUInteger maximumNumberOfColumns;
/// The least size of an item.
@property NSSize minimumItemSize;
/// The greatest size of an item; 0 on an axis for no limit.
@property NSSize maximumItemSize;
/// The colors drawn behind the items, or nil.
@property (copy, null_resettable) NSArray<NSColor *> *backgroundColors API_UNAVAILABLE(macCatalyst);

@end

NS_ASSUME_NONNULL_END
