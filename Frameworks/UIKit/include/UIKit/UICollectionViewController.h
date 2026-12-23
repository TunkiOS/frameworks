#import <Foundation/Foundation.h>
#import <UIKit/UIViewController.h>
#import <UIKit/UICollectionView.h>

NS_ASSUME_NONNULL_BEGIN

/// A view controller whose view is a collection view, of which it is the data source and delegate.
API_AVAILABLE(ios(6.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UICollectionViewController : UIViewController <UICollectionViewDelegate, UICollectionViewDataSource>
/// Makes a controller whose collection view is placed by a layout.
- (instancetype)initWithCollectionViewLayout:(UICollectionViewLayout *)layout NS_DESIGNATED_INITIALIZER;
/// Makes a controller with a flow layout; there are no nib files to load.
- (instancetype)initWithNibName:(nullable NSString *)nibNameOrNil bundle:(nullable NSBundle *)nibBundleOrNil NS_DESIGNATED_INITIALIZER;
/// Makes a controller with a flow layout; nothing is read from the archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// The collection view, which is the view; made on first use with the controller's layout.
@property (null_resettable, nonatomic, strong) __kindof UICollectionView *collectionView;
/// Whether the selection is cleared each time the view is about to appear; YES by default.
@property (nonatomic) BOOL clearsSelectionOnViewWillAppear;
/// Whether pushing this controller onto another collection view controller changes that one's layout.
@property (nonatomic, assign) BOOL useLayoutToLayoutNavigationTransitions API_AVAILABLE(ios(7.0));
/// The layout of the collection view, or the one it will be made with.
@property (nonatomic, readonly) UICollectionViewLayout *collectionViewLayout API_AVAILABLE(ios(7.0));
/// Whether a long press moves items in the collection view; kept.
@property (nonatomic) BOOL installsStandardGestureForInteractiveMovement API_AVAILABLE(ios(9.0));
@end

NS_ASSUME_NONNULL_END
