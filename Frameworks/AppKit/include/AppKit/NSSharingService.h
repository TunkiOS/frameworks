#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSImage, NSMenuItem, NSView;
@protocol NSSharingServiceDelegate, NSSharingServicePickerDelegate;

NS_ASSUME_NONNULL_BEGIN

/// A way to share items: one of the system's named services, or one the
/// program makes with a block.
@interface NSSharingService : NSObject

/// Told before and after the items are shared.
@property (nullable, weak) id<NSSharingServiceDelegate> delegate;
/// The service's name for people.
@property (readonly, copy) NSString *title;
/// The service's picture.
@property (readonly, strong) NSImage *image;
/// The picture shown where the main one does not fit.
@property (nullable, readonly, strong) NSImage *alternateImage;
/// The title of the service's menu item; the title until set.
@property (copy) NSString *menuItemTitle;
/// Who a message goes to.
@property (nullable, copy) NSArray<NSString *> *recipients;
/// A message's subject.
@property (nullable, copy) NSString *subject;
/// The text a post was made with.
@property (nullable, readonly, copy) NSString *messageBody;
/// Where a post can be found.
@property (nullable, readonly, copy) NSURL *permanentLink;
/// The account a post was made from.
@property (nullable, readonly, copy) NSString *accountName;
/// The files a post carried.
@property (nullable, readonly, copy) NSArray<NSURL *> *attachmentFileURLs;
/// A service that runs a block to share.
- (instancetype)initWithTitle:(NSString *)title image:(NSImage *)image alternateImage:(nullable NSImage *)alternateImage handler:(void (^)(void))block NS_DESIGNATED_INITIALIZER;
/// Not available: a service needs a title, a picture and a block.
- (instancetype)init NS_UNAVAILABLE;
/// Whether the service can share the items.
- (BOOL)canPerformWithItems:(nullable NSArray *)items;
/// Shares the items, telling the delegate how it went.
- (void)performWithItems:(NSArray *)items;

@end

/// The ways to find the system's services.
@interface NSSharingService (NSSharingServiceLookup)
/// The named services that can share the items.
+ (NSArray<NSSharingService *> *)sharingServicesForItems:(NSArray *)items API_DEPRECATED("Use -[NSSharingServicePicker standardShareMenuItem] instead.", macos(10.8, 13.0));
/// The service of a name, nil for one there is not.
+ (nullable NSSharingService *)sharingServiceNamed:(NSSharingServiceName)serviceName;
@end

/// Offers the services that can share some items and shares them with the
/// one chosen.
@interface NSSharingServicePicker : NSObject

/// Picks the services offered and hears the choice.
@property (nullable, weak) id<NSSharingServicePickerDelegate> delegate;
/// A picker for the items.
- (instancetype)initWithItems:(NSArray *)items NS_DESIGNATED_INITIALIZER;
/// Not available: a picker needs items.
- (instancetype)init NS_UNAVAILABLE;
/// Offers the services next to a rectangle of a view.
- (void)showRelativeToRect:(NSRect)rect ofView:(NSView *)view preferredEdge:(NSRectEdge)preferredEdge NS_SWIFT_NAME(show(relativeTo:of:preferredEdge:));
/// Takes the offer away.
- (void)close;
/// A Share menu item for the items.
@property (readonly) NSMenuItem *standardShareMenuItem;

@end

NS_ASSUME_NONNULL_END
