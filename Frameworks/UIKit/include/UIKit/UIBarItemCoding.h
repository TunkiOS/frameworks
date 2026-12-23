#import <Foundation/Foundation.h>
#import <UIKit/UIBarItem.h>
#import <UIKit/UIBarButtonItem.h>
#import <UIKit/UINavigationItem.h>
#import <UIKit/UITabBarController.h>
#import <UIKit/UIBarAppearance.h>

NS_ASSUME_NONNULL_BEGIN

/// Archiving a bar item: the values that differ from a new item's. A bar
/// button item's badge, image and primary action are left out.
@interface UIBarItem (UIBarItemCoding) <NSCoding>
/// Writes the item's values, those of its subclass included.
- (void)encodeWithCoder:(NSCoder *)coder;
@end

/// Archiving a bar button item.
@interface UIBarButtonItem (UIBarButtonItemCoding)
/// Writes what every bar item writes; a bar item writes a button's values too.
- (void)encodeWithCoder:(NSCoder *)coder;
@end

/// Archiving a group of bar button items.
@interface UIBarButtonItemGroup (UIBarItemCoding) <NSCoding>
/// Writes the items, the representative item and the customization.
- (void)encodeWithCoder:(NSCoder *)coder;
@end

/// Archiving a badge.
@interface UIBarButtonItemBadge (UIBarItemCoding)
/// Badges can be read from secure archives.
@property (class, readonly) BOOL supportsSecureCoding;
/// Writes the count or text, the colors and the font.
- (void)encodeWithCoder:(NSCoder *)coder;
/// Takes the values of an archive; `initWithCoder:` calls it.
- (void)_compatReadFromCoder:(NSCoder *)coder NS_SWIFT_NAME(_compatRead(from:));
@end

/// Reading a badge from an archive. The secure-coding conformance sits here,
/// with the initializer it requires, which Objective-C implements.
@interface UIBarButtonItemBadge (UIBarItemCodingInit) <NSSecureCoding>
/// A badge read from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder;
@end

/// Archiving a navigation item.
@interface UINavigationItem (UIBarItemCoding) <NSCoding>
/// Writes the titles, the items and the display modes.
- (void)encodeWithCoder:(NSCoder *)coder;
@end

/// Archiving a tab bar controller.
@interface UITabBarController (UITabBarControllerCoding) <NSCoding>
/// Writes what a view controller writes, then the view controllers.
- (void)encodeWithCoder:(NSCoder *)coder;
@end

/// Archiving a bar appearance.
@interface UIBarAppearance (UIBarAppearanceCoding) <NSSecureCoding>
/// Appearances can be read from secure archives.
@property (class, readonly) BOOL supportsSecureCoding;
/// Writes the idiom, the background and the subclass's values.
- (void)encodeWithCoder:(NSCoder *)coder;
@end

NS_ASSUME_NONNULL_END
