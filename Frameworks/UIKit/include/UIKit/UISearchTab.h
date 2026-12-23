#import <Foundation/Foundation.h>
#import <UIKit/UITab.h>

NS_ASSUME_NONNULL_BEGIN

/// The tab that holds a tab bar controller's search, with the system's
/// title, magnifying glass image and identifier.
NS_SWIFT_UI_ACTOR API_AVAILABLE(ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos)
@interface UISearchTab : UITab
/// The identifier every search tab has.
@property (class, nonatomic, copy, readonly) NSString *identifier API_AVAILABLE(ios(26.4), tvos(26.4), visionos(26.4));
/// Whether selecting the tab starts the search in its controller; false at first.
@property (nonatomic, assign) BOOL automaticallyActivatesSearch API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(visionos, tvos);
/// A search tab whose controller the block makes on first use.
- (instancetype)initWithViewControllerProvider:(UIViewController *(^_Nullable)(__kindof UITab *))viewControllerProvider NS_DESIGNATED_INITIALIZER;
@end

NS_ASSUME_NONNULL_END
