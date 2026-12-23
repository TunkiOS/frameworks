#import <Foundation/Foundation.h>
#import <UIKit/UIViewController.h>
#import <UIKit/UITableView.h>
#import <UIKit/UIRefreshControl.h>

NS_ASSUME_NONNULL_BEGIN

/// A view controller whose view is a table, of which it is the data source and delegate.
API_AVAILABLE(ios(2.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UITableViewController : UIViewController <UITableViewDelegate, UITableViewDataSource>

/// Makes a controller whose table has a style.
- (instancetype)initWithStyle:(UITableViewStyle)style NS_DESIGNATED_INITIALIZER;
/// A controller with a plain table; no nib file is loaded.
- (instancetype)initWithNibName:(nullable NSString *)nibNameOrNil bundle:(nullable NSBundle *)nibBundleOrNil NS_DESIGNATED_INITIALIZER;
/// Makes a controller with a plain table; nothing is read from the archive yet.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

/// The table, which is the view; made on first use with the controller's style.
@property (nonatomic, strong, null_resettable) UITableView *tableView;
/// Whether the selection is cleared each time the view is about to appear; YES by default.
@property (nonatomic) BOOL clearsSelectionOnViewWillAppear API_AVAILABLE(ios(3.2));
/// The table's refresh control; setting it loads the table and gives the control to it.
@property (nonatomic, strong, nullable) UIRefreshControl *refreshControl API_AVAILABLE(ios(6.0)) API_UNAVAILABLE(tvos);

@end

NS_ASSUME_NONNULL_END
