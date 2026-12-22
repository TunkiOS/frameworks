#import <Foundation/Foundation.h>
#import <UIKit/UIEdgeInsets.h>
#import <UIKit/UIBarItem.h>
#import <UIKit/UIBarAppearance.h>

@class UIImage, UIColor;

NS_ASSUME_NONNULL_BEGIN

/// The tab items the system provides, each with its own title and image.
typedef NS_ENUM(NSInteger, UITabBarSystemItem) {
    /// More, for the tabs that do not fit.
    UITabBarSystemItemMore,
    /// Favorites.
    UITabBarSystemItemFavorites,
    /// Featured.
    UITabBarSystemItemFeatured,
    /// Top Rated.
    UITabBarSystemItemTopRated,
    /// Recents.
    UITabBarSystemItemRecents,
    /// Contacts.
    UITabBarSystemItemContacts,
    /// History.
    UITabBarSystemItemHistory,
    /// Bookmarks.
    UITabBarSystemItemBookmarks,
    /// Search.
    UITabBarSystemItemSearch,
    /// Downloads.
    UITabBarSystemItemDownloads,
    /// Most Recent.
    UITabBarSystemItemMostRecent,
    /// Most Viewed.
    UITabBarSystemItemMostViewed,
} API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UITabBarItem.SystemItem);

/// An item of a tab bar: a title, an image and one for when it is selected,
/// and a badge.
NS_SWIFT_UI_ACTOR API_AVAILABLE(ios(2.0)) API_UNAVAILABLE(watchos)
@interface UITabBarItem : UIBarItem
/// An item with no title or image.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Reading an item from an archive is not written yet; this stops the program.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// An item with a title, an image and a tag.
- (instancetype)initWithTitle:(nullable NSString *)title image:(nullable UIImage *)image tag:(NSInteger)tag;
/// An item with a title and images for each selection state.
- (instancetype)initWithTitle:(nullable NSString *)title image:(nullable UIImage *)image selectedImage:(nullable UIImage *)selectedImage API_AVAILABLE(ios(7.0));
/// A system item, with its title and image, and a tag.
- (instancetype)initWithTabBarSystemItem:(UITabBarSystemItem)systemItem tag:(NSInteger)tag;
/// The image when selected, nil for the image.
@property (nullable, nonatomic, strong) UIImage *selectedImage API_AVAILABLE(ios(7.0));
/// The badge's text, nil for no badge.
@property (nullable, nonatomic, copy) NSString *badgeValue;
/// How far the title moves.
@property (nonatomic, readwrite, assign) UIOffset titlePositionAdjustment API_AVAILABLE(ios(5.0));
/// The badge's fill, nil for the system's.
@property (nonatomic, readwrite, copy, nullable) UIColor *badgeColor API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(watchos);
/// Sets the badge's text attributes for a control state.
- (void)setBadgeTextAttributes:(nullable NSDictionary<NSAttributedStringKey, id> *)textAttributes forState:(UIControlState)state API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(watchos);
/// The badge's text attributes set for exactly this state.
- (nullable NSDictionary<NSAttributedStringKey, id> *)badgeTextAttributesForState:(UIControlState)state API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(watchos);
/// The bar's look while this item is selected; kept as a copy.
@property (nonatomic, readwrite, copy, nullable) UITabBarAppearance *standardAppearance API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos);
/// The look at the scroll edge while this item is selected.
@property (nonatomic, readwrite, copy, nullable) UITabBarAppearance *scrollEdgeAppearance API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos);
@end

NS_ASSUME_NONNULL_END
