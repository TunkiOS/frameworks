#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// Index paths of two indexes, read as a section and a row (of a table) or an item (of a collection view).
@interface NSIndexPath (UIKitAdditions)

/// An index path of a section and a row in it.
+ (instancetype)indexPathForRow:(NSInteger)row inSection:(NSInteger)section NS_SWIFT_NAME(init(row:section:)) API_UNAVAILABLE(watchos);
/// An index path of a section and an item in it.
+ (instancetype)indexPathForItem:(NSInteger)item inSection:(NSInteger)section NS_SWIFT_NAME(init(item:section:)) API_AVAILABLE(ios(6.0)) API_UNAVAILABLE(watchos);
/// The first index.
@property (nonatomic, readonly) NSInteger section API_UNAVAILABLE(watchos);
/// The second index, as a table's row.
@property (nonatomic, readonly) NSInteger row API_UNAVAILABLE(watchos);
/// The second index, as a collection view's item.
@property (nonatomic, readonly) NSInteger item API_AVAILABLE(ios(6.0)) API_UNAVAILABLE(watchos);

@end

NS_ASSUME_NONNULL_END
