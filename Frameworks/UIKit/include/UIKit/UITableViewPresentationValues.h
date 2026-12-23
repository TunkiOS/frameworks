#import <Foundation/Foundation.h>
#import <UIKit/UITableView.h>
#import <UIKit/UIDataSourceTranslating.h>

NS_ASSUME_NONNULL_BEGIN

@class UINib;

/// The presentation values of a table are the data source's: no change is ever waiting.
@interface UITableView (UITableViewPresentationValues) <UIDataSourceTranslating>
@end

@interface UITableView (UITableViewNibs)
/// Registers the nib cells are loaded from for an identifier; nil takes it away.
- (void)registerNib:(nullable UINib *)nib forCellReuseIdentifier:(NSString *)identifier API_AVAILABLE(ios(5.0));
/// Registers the nib header and footer views are loaded from for an identifier; nil takes it away.
- (void)registerNib:(nullable UINib *)nib forHeaderFooterViewReuseIdentifier:(NSString *)identifier API_AVAILABLE(ios(6.0));
@end

NS_ASSUME_NONNULL_END
