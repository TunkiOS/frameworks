#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSTouchBar, NSViewController, NSView, NSImage, NSGestureRecognizer;

NS_ASSUME_NONNULL_BEGIN

/// One control of a touch bar, found by its identifier: the base of the
/// kinds of item, which shows nothing itself.
API_AVAILABLE(macos(10.12.2))
@interface NSTouchBarItem : NSObject <NSCoding>

/// An item with an identifier.
- (instancetype)initWithIdentifier:(NSTouchBarItemIdentifier)identifier NS_DESIGNATED_INITIALIZER;
/// An item read from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;

/// The identifier bars find the item by.
@property (readonly, copy) NSTouchBarItemIdentifier identifier;
/// How long the item stays when the bar is too narrow; higher stays longer.
@property NSTouchBarItemPriority visibilityPriority;
/// The view that shows the item; none for the base class.
@property (readonly, nullable) NSView *view;
/// The controller of the view; none for the base class.
@property (readonly, nullable) NSViewController *viewController;
/// The name the customization palette shows; empty for the base class.
@property (readonly, copy) NSString *customizationLabel;
/// Whether the item is on the Touch Bar now.
@property (readonly, getter=isVisible) BOOL visible;

@end

/// A small fixed gap.
extern NSTouchBarItemIdentifier const NSTouchBarItemIdentifierFixedSpaceSmall API_AVAILABLE(macos(10.12.2));
/// A large fixed gap.
extern NSTouchBarItemIdentifier const NSTouchBarItemIdentifierFixedSpaceLarge API_AVAILABLE(macos(10.12.2));
/// A gap that takes the room left over.
extern NSTouchBarItemIdentifier const NSTouchBarItemIdentifierFlexibleSpace API_AVAILABLE(macos(10.12.2));
/// Where the items of the bars further along the responder chain go.
extern NSTouchBarItemIdentifier const NSTouchBarItemIdentifierOtherItemsProxy API_AVAILABLE(macos(10.12.2));

NS_ASSUME_NONNULL_END
