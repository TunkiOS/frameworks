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

/// Offering a CloudKit share through an item provider, for the collaboration service.
@interface NSItemProvider (NSCloudKitSharing)
/// Registers a share that is made only when asked for: the handler makes and saves it, then passes it on with its container.
- (void)registerCloudKitShareWithPreparationHandler:(void (^)(void (^preparationCompletionHandler)(CKShare * _Nullable, CKContainer * _Nullable, NSError * _Nullable)))preparationHandler API_UNAVAILABLE(macCatalyst);
/// Registers a share that is already saved, with its container.
- (void)registerCloudKitShare:(CKShare *)share container:(CKContainer *)container API_UNAVAILABLE(macCatalyst);
@end

/// Where an item shown in a window is, for a service that animates it into its own view.
@interface NSItemProvider (NSItemSourceInfo)
/// The item's rectangle on screen; zero, as no source is recorded.
@property (readonly) NSRect sourceFrame API_UNAVAILABLE(macCatalyst);
/// The rectangle on screen the item is clipped to; zero, meaning not clipped.
@property (readonly) NSRect containerFrame API_UNAVAILABLE(macCatalyst);
// Mac Catalyst has this from UIKit's headers, as with the SDK: it is declared here for macOS only.
#if !TARGET_OS_IPHONE
/// The size the item is best shown at; zero, meaning the size of its source rectangle.
@property (readonly) NSSize preferredPresentationSize;
#endif
@end

/// What to disable in the share picker: sending a copy or collaborating, and the alert that explains why when that mode is chosen.
API_UNAVAILABLE(macCatalyst)
NS_SWIFT_NAME(NSSharingServicePicker.CollaborationModeRestriction)
@interface NSSharingCollaborationModeRestriction : NSObject <NSSecureCoding, NSCopying>
/// The kind of sharing disabled.
@property (readonly) NSSharingCollaborationMode disabledMode;
/// The alert's title; nil when the mode is simply left out.
@property (readonly, copy, nullable) NSString *alertTitle;
/// The alert's message.
@property (readonly, copy, nullable) NSString *alertMessage;
/// The title of the button that closes the alert; "OK" unless another is given with an alert.
@property (readonly, copy, nullable) NSString *alertDismissButtonTitle;
/// The title of a second button that offers a way to fix the restriction.
@property (readonly, copy, nullable) NSString *alertRecoverySuggestionButtonTitle;
/// The URL the second button opens.
@property (readonly, copy, nullable) NSURL *alertRecoverySuggestionButtonLaunchURL;
/// Leaves the mode out of the picker, with no alert.
- (instancetype)initWithDisabledMode:(NSSharingCollaborationMode)disabledMode;
/// Shows the mode, but explains with an alert why it cannot be chosen.
- (instancetype)initWithDisabledMode:(NSSharingCollaborationMode)disabledMode alertTitle:(NSString *)alertTitle alertMessage:(NSString *)alertMessage;
/// As above, with a title for the button that closes the alert.
- (instancetype)initWithDisabledMode:(NSSharingCollaborationMode)disabledMode alertTitle:(NSString *)alertTitle alertMessage:(NSString *)alertMessage alertDismissButtonTitle:(NSString *)alertDismissButtonTitle;
/// As above, with a second button that opens the URL.
- (instancetype)initWithDisabledMode:(NSSharingCollaborationMode)disabledMode alertTitle:(NSString *)alertTitle alertMessage:(NSString *)alertMessage alertDismissButtonTitle:(NSString *)alertDismissButtonTitle alertRecoverySuggestionButtonTitle:(NSString *)alertRecoverySuggestionButtonTitle alertRecoverySuggestionButtonLaunchURL:(NSURL *)alertRecoverySuggestionButtonLaunchURL;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
@end

/// An item to share, with a title, image and icon to preview it by.
API_UNAVAILABLE(macCatalyst)
@interface NSPreviewRepresentingActivityItem : NSObject <NSPreviewRepresentableActivityItem>
/// The item shared.
@property (readonly, strong) id item;
/// The title shown in the preview.
@property (readonly, copy, nullable) NSString *title;
/// The provider of the preview's image.
@property (readonly, strong, nullable) NSItemProvider *imageProvider;
/// The provider of the preview's icon.
@property (readonly, strong, nullable) NSItemProvider *iconProvider;
/// The item, with the image and icon each given through an item provider.
- (instancetype)initWithItem:(id)item title:(nullable NSString *)title image:(nullable NSImage *)image icon:(nullable NSImage *)icon;
/// The item, with providers of its image and icon.
- (instancetype)initWithItem:(id)item title:(nullable NSString *)title imageProvider:(nullable NSItemProvider *)imageProvider iconProvider:(nullable NSItemProvider *)iconProvider NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
@end

NS_ASSUME_NONNULL_END
