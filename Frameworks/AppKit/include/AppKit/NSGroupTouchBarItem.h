#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSTouchBarItem.h>

NS_ASSUME_NONNULL_BEGIN

/// An item that shows a bar of its own, its items side by side.
API_AVAILABLE(macos(10.12.2))
@interface NSGroupTouchBarItem : NSTouchBarItem
/// The bar holding the group's items.
@property (strong) NSTouchBar *groupTouchBar;
/// The name the customization palette shows; empty until set.
@property (readwrite, copy, null_resettable) NSString *customizationLabel;
/// The direction the items run in.
@property NSUserInterfaceLayoutDirection groupUserInterfaceLayoutDirection API_AVAILABLE(macos(10.13));
/// Whether the items are made equally wide.
@property BOOL prefersEqualWidths API_AVAILABLE(macos(10.13));
@end

/// The ways of making groups.
@interface NSGroupTouchBarItem (NSGroupTouchBarItemFactories)
/// A group of the items given, shown in that order.
+ (instancetype)groupItemWithIdentifier:(NSTouchBarItemIdentifier)identifier items:(NSArray<NSTouchBarItem *> *)items NS_SWIFT_NAME(init(identifier:items:));
@end

NS_ASSUME_NONNULL_END
