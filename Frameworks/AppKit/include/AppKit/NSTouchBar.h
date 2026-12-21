#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSTouchBarItem.h>
#import <AppKit/NSResponder.h>
#import <AppKit/NSView.h>

@protocol NSTouchBarDelegate, NSTouchBarProvider;

NS_ASSUME_NONNULL_BEGIN

/// A row of items for the Touch Bar, named by identifiers: the bar takes an
/// item from its template items, or else asks its delegate to make one.
API_AVAILABLE(macos(10.12.2))
@interface NSTouchBar : NSObject <NSCoding>

/// An empty bar.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// A bar read from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

/// The name the user's customizations of the bar are kept under; nil for a
/// bar the user cannot customize.
@property (copy, nullable) NSTouchBarCustomizationIdentifier customizationIdentifier;
/// The items the user may add when customizing.
@property (copy) NSArray<NSTouchBarItemIdentifier> *customizationAllowedItemIdentifiers;
/// The items the user may not take away.
@property (copy) NSArray<NSTouchBarItemIdentifier> *customizationRequiredItemIdentifiers;
/// The items the bar shows before the user customizes it.
@property (copy) NSArray<NSTouchBarItemIdentifier> *defaultItemIdentifiers;
/// The items the bar shows now.
@property (copy, readonly) NSArray<NSTouchBarItemIdentifier> *itemIdentifiers;
/// The item kept in the middle of the bar.
@property (copy, nullable) NSTouchBarItemIdentifier principalItemIdentifier;
/// The item shown in place of the escape key.
@property (copy, nullable) NSTouchBarItemIdentifier escapeKeyReplacementItemIdentifier;
/// Items the bar uses before asking its delegate.
@property (copy) NSSet<NSTouchBarItem *> *templateItems;
/// The object that makes the items the template items do not have.
@property (nullable, weak) id <NSTouchBarDelegate> delegate;
/// The item for an identifier, from the template items, the items made
/// before or the delegate; nil when there is none.
- (nullable __kindof NSTouchBarItem *)itemForIdentifier:(NSTouchBarItemIdentifier)identifier;
/// Whether the bar is on the Touch Bar now.
@property (readonly, getter=isVisible) BOOL visible;
/// Whether the application adds a "Customize Touch Bar" item to its View menu.
@property (class, getter=isAutomaticCustomizeTouchBarMenuItemEnabled) BOOL automaticCustomizeTouchBarMenuItemEnabled API_AVAILABLE(macos(10.15));

@end

/// The object that makes a bar's items.
@protocol NSTouchBarDelegate <NSObject>
@optional
/// Makes the item for an identifier, or returns nil when there is none.
- (nullable NSTouchBarItem *)touchBar:(NSTouchBar *)touchBar makeItemForIdentifier:(NSTouchBarItemIdentifier)identifier;
@end

/// An object that offers a bar.
@protocol NSTouchBarProvider <NSObject>
@required
/// The bar offered.
@property (strong, readonly, nullable) NSTouchBar *touchBar API_AVAILABLE(macos(10.12.2));
@end

/// Every responder offers a bar, made the first time it is asked for.
@interface NSResponder (NSTouchBarProvider) <NSTouchBarProvider>
/// The responder's bar: the one set, or the one makeTouchBar makes the first
/// time it is read.
@property (strong, readwrite, nullable) NSTouchBar *touchBar API_AVAILABLE(macos(10.12.2));
/// Makes the responder's bar; subclasses override it. Returns nil.
- (nullable NSTouchBar *)makeTouchBar API_AVAILABLE(macos(10.12.2));
@end

/// The touches a view takes.
@interface NSView (NSTouchBar)
/// The kinds of touch the view takes; direct touches unless set.
@property NSTouchTypeMask allowedTouchTypes API_AVAILABLE(macos(10.12.2));
@end

NS_ASSUME_NONNULL_END
