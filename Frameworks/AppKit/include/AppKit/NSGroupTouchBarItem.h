#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSTouchBarItem.h>
#import <AppKit/NSUserInterfaceCompression.h>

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
/// The width each item is given when the items are equally wide; -1 for
/// their own widths.
@property CGFloat preferredItemWidth API_AVAILABLE(macos(10.13));
/// The ways the group is shrunk now: none until the platform shrinks it.
@property (readonly) NSUserInterfaceCompressionOptions *effectiveCompressionOptions API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(macCatalyst);
/// The ways the group may shrink to fit, tried in order.
@property (copy) NSArray<NSUserInterfaceCompressionOptions *> *prioritizedCompressionOptions API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(macCatalyst);
@end

/// The ways of making groups.
@interface NSGroupTouchBarItem (NSGroupTouchBarItemFactories)
/// A group of the items given, shown in that order.
+ (instancetype)groupItemWithIdentifier:(NSTouchBarItemIdentifier)identifier items:(NSArray<NSTouchBarItem *> *)items NS_SWIFT_NAME(init(identifier:items:));
/// A group of the items given that may shrink only in the ways given.
+ (instancetype)groupItemWithIdentifier:(NSTouchBarItemIdentifier)identifier items:(NSArray<NSTouchBarItem *> *)items allowedCompressionOptions:(NSUserInterfaceCompressionOptions *)allowedCompressionOptions NS_SWIFT_NAME(init(identifier:items:allowedCompressionOptions:)) API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(macCatalyst);
/// An empty group laid out like the buttons of an alert: equally wide,
/// each given a fixed width.
+ (instancetype)alertStyleGroupItemWithIdentifier:(NSTouchBarItemIdentifier)identifier NS_SWIFT_NAME(init(alertStyleWithIdentifier:)) API_AVAILABLE(macos(10.13));
@end

NS_ASSUME_NONNULL_END
