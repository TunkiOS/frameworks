#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// What a view whose shown items can lag behind its data source translates between the two.
API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@protocol UIDataSourceTranslating <NSObject>
/// The section the data source's section is shown as.
- (NSInteger)presentationSectionIndexForDataSourceSectionIndex:(NSInteger)dataSourceSection;
/// The data source's section a shown section is.
- (NSInteger)dataSourceSectionIndexForPresentationSectionIndex:(NSInteger)presentationSection;
/// The index path the data source's item is shown at.
- (nullable NSIndexPath *)presentationIndexPathForDataSourceIndexPath:(nullable NSIndexPath *)dataSourceIndexPath;
/// The data source's index path of a shown item.
- (nullable NSIndexPath *)dataSourceIndexPathForPresentationIndexPath:(nullable NSIndexPath *)presentationIndexPath;
/// Runs a block in which index paths are the shown ones.
- (void)performUsingPresentationValues:(void (NS_NOESCAPE ^)(void))actionsToTranslate NS_SWIFT_NAME(performUsingPresentationValues(_:));
@end

NS_ASSUME_NONNULL_END
