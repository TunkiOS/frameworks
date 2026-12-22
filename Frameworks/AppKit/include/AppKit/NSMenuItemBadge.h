#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

NS_ASSUME_NONNULL_BEGIN

/// A small count or label shown beside a menu item's title: a number of
/// updates, new items or alerts, a plain number, or a string.
API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(macCatalyst)
@interface NSMenuItemBadge : NSObject <NSCopying>

/// A badge counting updates.
+ (instancetype)updatesWithCount:(NSInteger)itemCount NS_SWIFT_NAME(updates(count:));
/// A badge counting new items.
+ (instancetype)newItemsWithCount:(NSInteger)itemCount NS_SWIFT_NAME(newItems(count:));
/// A badge counting alerts.
+ (instancetype)alertsWithCount:(NSInteger)itemCount NS_SWIFT_NAME(alerts(count:));
/// A badge with the count, worded for the type.
- (instancetype)initWithCount:(NSInteger)itemCount type:(NSMenuItemBadgeType)type NS_SWIFT_UNAVAILABLE("Use updates(count:), newItems(count:), or alerts(count:) instead.");
/// A badge showing only the number.
- (instancetype)initWithCount:(NSInteger)itemCount NS_SWIFT_NAME(init(count:));
/// A badge showing the string.
- (instancetype)initWithString:(NSString *)string NS_SWIFT_NAME(init(string:));
- (instancetype)init NS_UNAVAILABLE;

/// The count; 0 for a string badge.
@property (readonly) NSInteger itemCount;
/// What the count counts; none for a plain number or a string.
@property (readonly) NSMenuItemBadgeType type;
/// The text shown: the count with its wording, or the string; nil for a count below 1 or an empty string.
@property (readonly, nullable) NSString *stringValue;

@end

NS_ASSUME_NONNULL_END
