#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIViewController.h>
#import <UIKit/UIDocument.h>
#import <UIKit/UIViewControllerTransitioning.h>
#import <UIKit/UILegacyAlerts.h>

NS_ASSUME_NONNULL_BEGIN

@class UIImage, UIView, UIBarButtonItem, UIBarButtonItemGroup, UIAction, UIActivity, UIActivityViewController;
@class UIBackgroundConfiguration, UIGestureRecognizer, UIDragItem, UTType, LPLinkMetadata;
@class NSManagedObjectContext, NSManagedObjectModel;
@class UIDocumentBrowserViewController, UIDocumentBrowserAction, UIDocumentBrowserTransitionController;
@class UIDocumentPickerViewController, UIDocumentMenuViewController, UIDocumentInteractionController;
@class UIDocumentViewControllerLaunchOptions;
@protocol UIDragSession, UIDocumentBrowserViewControllerDelegate, UIDocumentInteractionControllerDelegate, UIDocumentPickerDelegate, UIDocumentMenuDelegate;

// MARK: Core Data documents

/// A document whose contents are a Core Data store, kept in the document's package. Core Data is loaded when
/// the document first needs it.
API_AVAILABLE(ios(5.0)) API_UNAVAILABLE(tvos, watchos)
@interface UIManagedDocument : UIDocument
/// The store's file name inside the package's StoreContent folder: "persistentStore".
@property (class, nonatomic, readonly) NSString *persistentStoreName;
/// The main-queue context for the document's objects; its parent, on a private queue, owns the store.
@property (nonatomic, strong, readonly) NSManagedObjectContext *managedObjectContext;
/// The model merged from the main bundle's models.
@property (nonatomic, strong, readonly) NSManagedObjectModel *managedObjectModel;
/// The options the store is added with.
@property (nullable, nonatomic, copy) NSDictionary *persistentStoreOptions;
/// The model configuration the store is added with.
@property (nullable, nonatomic, copy) NSString *modelConfiguration;
/// Adds the store at the URL to the coordinator; overridden to set a store up differently.
- (BOOL)configurePersistentStoreCoordinatorForURL:(NSURL *)storeURL ofType:(NSString *)fileType modelConfiguration:(nullable NSString *)configuration storeOptions:(nullable NSDictionary *)storeOptions error:(NSError **)error;
/// The kind of store for a file type: SQLite for every type.
- (NSString *)persistentStoreTypeForFileType:(NSString *)fileType;
/// Reads content kept beside the store; there is none by default.
- (BOOL)readAdditionalContentFromURL:(NSURL *)absoluteURL error:(NSError **)error;
/// Content to keep beside the store; none by default.
- (nullable id)additionalContentForURL:(NSURL *)absoluteURL error:(NSError **)error;
/// Writes content beside the store; there is none to write by default.
- (BOOL)writeAdditionalContent:(id)content toURL:(NSURL *)absoluteURL originalContentsURL:(nullable NSURL *)absoluteOriginalContentsURL error:(NSError **)error;
@end

// MARK: The document browser

/// The domain of the document browser's errors.
extern NSErrorDomain const UIDocumentBrowserErrorDomain API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, tvos);

/// What went wrong in the document browser.
typedef NS_ERROR_ENUM(UIDocumentBrowserErrorDomain, UIDocumentBrowserErrorCode) {
    /// A failure with no more particular cause.
    UIDocumentBrowserErrorGeneric = 1,
    /// There was no place to put a document.
    UIDocumentBrowserErrorNoLocationAvailable API_AVAILABLE(ios(12.0)) = 2,
} API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, tvos);

/// How a document comes into the browser's place.
typedef NS_ENUM(NSUInteger, UIDocumentBrowserImportMode) {
    /// It does not.
    UIDocumentBrowserImportModeNone,
    /// A copy is made.
    UIDocumentBrowserImportModeCopy,
    /// The file is moved.
    UIDocumentBrowserImportModeMove,
} API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_NAME(UIDocumentBrowserViewController.ImportMode);

/// The browser's look.
typedef NS_ENUM(NSUInteger, UIDocumentBrowserUserInterfaceStyle) {
    /// A white background.
    UIDocumentBrowserUserInterfaceStyleWhite = 0,
    /// A light background.
    UIDocumentBrowserUserInterfaceStyleLight,
    /// A dark background.
    UIDocumentBrowserUserInterfaceStyleDark,
} API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, tvos) API_UNAVAILABLE(visionos) NS_SWIFT_NAME(UIDocumentBrowserViewController.BrowserUserInterfaceStyle);

/// What a document is created for.
typedef NSString *UIDocumentCreationIntent NS_EXTENSIBLE_STRING_ENUM NS_SWIFT_NAME(UIDocument.CreationIntent) API_AVAILABLE(ios(18.0)) API_UNAVAILABLE(tvos, watchos);
/// A document created with no particular purpose.
extern UIDocumentCreationIntent const UIDocumentCreationIntentDefault API_AVAILABLE(ios(18.0)) API_UNAVAILABLE(tvos, watchos);

/// The system's file browser. There is no Files service here: nothing is listed, and only the operations on
/// given files (revealing, importing next to a file, renaming) do anything.
API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, tvos)
@interface UIDocumentBrowserViewController : UIViewController <NSCoding>
/// A browser for files with the given type identifiers; nil allows any content.
- (instancetype)initForOpeningFilesWithContentTypes:(nullable NSArray<NSString *> *)allowedContentTypes NS_DESIGNATED_INITIALIZER API_DEPRECATED_WITH_REPLACEMENT("use initForOpeningContentTypes: instead", ios(11.0, 14.0));
/// A browser for files of the given types, shown as a form sheet; nil allows any content.
- (instancetype)initForOpeningContentTypes:(nullable NSArray<UTType *> *)contentTypes NS_DESIGNATED_INITIALIZER NS_SWIFT_NAME(init(forOpening:)) API_AVAILABLE(ios(14.0));
- (instancetype)initWithNibName:(nullable NSString *)nibName bundle:(nullable NSBundle *)bundle NS_UNAVAILABLE;
/// The object told about choices and asked for new documents.
@property (nullable, nonatomic, weak) id<UIDocumentBrowserViewControllerDelegate> delegate;
/// Whether the browser offers to create a document; yes by default.
@property (assign, nonatomic) BOOL allowsDocumentCreation;
/// What the document being created is for, while one is.
@property (nonatomic, readonly, nullable) UIDocumentCreationIntent activeDocumentCreationIntent API_AVAILABLE(ios(18.0));
/// Whether several documents may be chosen at once; no by default.
@property (assign, nonatomic) BOOL allowsPickingMultipleItems;
/// The type identifiers allowed.
@property (readonly, copy, nonatomic) NSArray<NSString *> *allowedContentTypes API_DEPRECATED("allowedContentTypes is no longer supported", ios(11.0, 14.0));
/// The type identifiers of recent documents shown.
@property (readonly, copy, nonatomic) NSArray<NSString *> *recentDocumentsContentTypes API_DEPRECATED_WITH_REPLACEMENT("use contentTypesForRecentDocuments instead", ios(11.0, 14.0));
/// The types of recent documents shown.
@property (readonly, copy, nonatomic) NSArray<UTType *> *contentTypesForRecentDocuments API_AVAILABLE(ios(14.0));
/// Whether names show their extensions; no by default.
@property (assign, nonatomic) BOOL shouldShowFileExtensions API_AVAILABLE(ios(13.0));
/// Buttons added at the leading end of the browser's bar.
@property (strong, nonatomic) NSArray<UIBarButtonItem *> *additionalLeadingNavigationBarButtonItems;
/// Buttons added at the trailing end of the browser's bar.
@property (strong, nonatomic) NSArray<UIBarButtonItem *> *additionalTrailingNavigationBarButtonItems;
/// Shows a document; here the completion is called on the main queue with nothing revealed.
- (void)revealDocumentAtURL:(NSURL *)url importIfNeeded:(BOOL)importIfNeeded completion:(nullable void (^)(NSURL * _Nullable revealedDocumentURL, NSError * _Nullable error))completion;
/// Copies or moves a document into the folder of another, telling the delegate how it went.
- (void)importDocumentAtURL:(NSURL *)documentURL nextToDocumentAtURL:(NSURL *)neighbourURL mode:(UIDocumentBrowserImportMode)importMode completionHandler:(void (^)(NSURL * _Nullable, NSError * _Nullable))completion;
/// Renames a document, keeping its extension, and gives its new URL.
- (void)renameDocumentAtURL:(NSURL *)documentURL proposedName:(NSString *)proposedName completionHandler:(void (^)(NSURL * _Nullable finalURL, NSError * _Nullable error))completionHandler API_AVAILABLE(ios(16.0));
/// An animator for opening the document from its place in the browser.
- (UIDocumentBrowserTransitionController *)transitionControllerForDocumentAtURL:(NSURL *)documentURL API_AVAILABLE(ios(12.0)) NS_SWIFT_NAME(transitionController(forDocumentAt:));
/// The animator for a document; the older name.
- (UIDocumentBrowserTransitionController *)transitionControllerForDocumentURL:(NSURL *)documentURL API_DEPRECATED_WITH_REPLACEMENT("transitionControllerForDocumentAtURL:", ios(11.0, 12.0)) API_UNAVAILABLE(visionos);
/// Actions offered for documents.
@property (copy, nonatomic) NSArray<UIDocumentBrowserAction *> *customActions;
/// The browser's look; white by default.
@property (assign, nonatomic) UIDocumentBrowserUserInterfaceStyle browserUserInterfaceStyle API_UNAVAILABLE(visionos);
/// The title of the create button; the system's own when nil.
@property (copy, nonatomic) NSString *localizedCreateDocumentActionTitle API_AVAILABLE(ios(13.0));
/// The width-to-height ratio of document thumbnails; 0.75 by default.
@property (assign, nonatomic) CGFloat defaultDocumentAspectRatio API_AVAILABLE(ios(13.0));
@end

/// What a document browser tells and asks.
API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, tvos)
@protocol UIDocumentBrowserViewControllerDelegate <NSObject>
@optional
/// Documents were chosen; the older name.
- (void)documentBrowser:(UIDocumentBrowserViewController *)controller didPickDocumentURLs:(NSArray<NSURL *> *)documentURLs API_DEPRECATED_WITH_REPLACEMENT("documentBrowser:didPickDocumentsAtURLs:", ios(11.0, 12.0)) API_UNAVAILABLE(visionos);
/// Documents were chosen.
- (void)documentBrowser:(UIDocumentBrowserViewController *)controller didPickDocumentsAtURLs:(NSArray<NSURL *> *)documentURLs API_AVAILABLE(ios(12.0));
/// The person asked for a new document; the handler takes the file to bring in.
- (void)documentBrowser:(UIDocumentBrowserViewController *)controller didRequestDocumentCreationWithHandler:(void (^)(NSURL * _Nullable urlToImport, UIDocumentBrowserImportMode importMode))importHandler;
/// A document was brought in.
- (void)documentBrowser:(UIDocumentBrowserViewController *)controller didImportDocumentAtURL:(NSURL *)sourceURL toDestinationURL:(NSURL *)destinationURL;
/// Bringing a document in failed.
- (void)documentBrowser:(UIDocumentBrowserViewController *)controller failedToImportDocumentAtURL:(NSURL *)documentURL error:(NSError * _Nullable)error;
/// Activities to offer in the share sheet for documents.
- (NSArray<__kindof UIActivity *> *)documentBrowser:(UIDocumentBrowserViewController *)controller applicationActivitiesForDocumentURLs:(NSArray<NSURL *> *)documentURLs;
/// A share sheet is about to be shown.
- (void)documentBrowser:(UIDocumentBrowserViewController *)controller willPresentActivityViewController:(UIActivityViewController *)activityViewController;
@end

/// The animator a browser gives for opening a document; it takes half a second and, as nothing animates here,
/// ends at once.
API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, tvos)
@interface UIDocumentBrowserTransitionController : NSObject <UIViewControllerAnimatedTransitioning>
- (instancetype)init NS_UNAVAILABLE;
/// The progress of loading the document, shown on its thumbnail.
@property (strong, nonatomic, nullable) NSProgress *loadingProgress;
/// The view the document opens into.
@property (weak, nullable, nonatomic) UIView *targetView;
@end

/// Where a browser action is offered.
typedef NS_OPTIONS(NSInteger, UIDocumentBrowserActionAvailability) {
    /// In a document's menu.
    UIDocumentBrowserActionAvailabilityMenu = 1,
    /// In the bar while documents are chosen.
    UIDocumentBrowserActionAvailabilityNavigationBar = 1 << 1,
} API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_NAME(UIDocumentBrowserAction.Availability);

/// An action a browser offers for documents.
API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, tvos)
@interface UIDocumentBrowserAction : NSObject
- (instancetype)init NS_UNAVAILABLE;
/// An action for any item, single or several.
- (instancetype)initWithIdentifier:(NSString *)identifier localizedTitle:(NSString *)localizedTitle availability:(UIDocumentBrowserActionAvailability)availability handler:(void (^)(NSArray<NSURL *> *))handler NS_DESIGNATED_INITIALIZER;
/// The action's name.
@property (nonatomic, readonly) NSString *identifier;
/// The title shown.
@property (nonatomic, readonly) NSString *localizedTitle;
/// Where it is offered.
@property (nonatomic, readonly) UIDocumentBrowserActionAvailability availability;
/// The image shown.
@property (nonatomic, strong, nullable) UIImage *image;
/// The type identifiers it applies to; every item by default.
@property (nonatomic, copy) NSArray<NSString *> *supportedContentTypes;
/// Whether it applies to several items at once; yes by default.
@property (nonatomic, assign) BOOL supportsMultipleItems;
@end

// MARK: Document pickers

/// What a document picker tells.
API_UNAVAILABLE(tvos, watchos)
@protocol UIDocumentPickerDelegate <NSObject>
@optional
/// Documents were chosen.
- (void)documentPicker:(UIDocumentPickerViewController *)controller didPickDocumentsAtURLs:(NSArray<NSURL *> *)urls API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos);
/// The picker was put away without a choice.
- (void)documentPickerWasCancelled:(UIDocumentPickerViewController *)controller;
/// A document was chosen; the older name.
- (void)documentPicker:(UIDocumentPickerViewController *)controller didPickDocumentAtURL:(NSURL *)url API_DEPRECATED_WITH_REPLACEMENT("documentPicker:didPickDocumentsAtURLs:", ios(8.0, 11.0)) API_UNAVAILABLE(visionos, watchos);
@end

/// What a document picker does with the files.
typedef NS_ENUM(NSUInteger, UIDocumentPickerMode) {
    /// Opens a copy.
    UIDocumentPickerModeImport,
    /// Opens the file where it is.
    UIDocumentPickerModeOpen,
    /// Saves a copy elsewhere.
    UIDocumentPickerModeExportToService,
    /// Moves the file elsewhere.
    UIDocumentPickerModeMoveToService
} API_DEPRECATED("Use appropriate initializers instead", ios(8.0, 14.0)) API_UNAVAILABLE(tvos, watchos);

/// The system's picker for opening or exporting files. There is no Files service here: presenting it shows
/// an empty controller and nothing is picked.
API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(tvos, watchos)
@interface UIDocumentPickerViewController : UIViewController
/// A picker for files with the given type identifiers, in a mode.
- (instancetype)initWithDocumentTypes:(NSArray<NSString *> *)allowedUTIs inMode:(UIDocumentPickerMode)mode NS_DESIGNATED_INITIALIZER API_DEPRECATED_WITH_REPLACEMENT("use initForOpeningContentTypes:asCopy: or initForOpeningContentTypes: instead", ios(8.0, 14.0)) API_UNAVAILABLE(tvos, watchos);
/// A picker that opens files of the types, or copies of them.
- (instancetype)initForOpeningContentTypes:(NSArray<UTType *> *)contentTypes asCopy:(BOOL)asCopy NS_DESIGNATED_INITIALIZER API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(tvos, watchos);
/// A picker that opens files of the types where they are.
- (instancetype)initForOpeningContentTypes:(NSArray<UTType *> *)contentTypes API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(tvos, watchos);
/// A picker read from an archive, in import mode.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// A picker for one file, in a mode.
- (instancetype)initWithURL:(NSURL *)url inMode:(UIDocumentPickerMode)mode NS_DESIGNATED_INITIALIZER API_DEPRECATED_WITH_REPLACEMENT("use initForExportingURLs:asCopy: or initForExportingURLs: instead", ios(8.0, 14.0)) API_UNAVAILABLE(tvos, watchos);
/// A picker for files, in a mode.
- (instancetype)initWithURLs:(NSArray<NSURL *> *)urls inMode:(UIDocumentPickerMode)mode NS_DESIGNATED_INITIALIZER API_DEPRECATED_WITH_REPLACEMENT("use initForExportingURLs:asCopy: or initForExportingURLs: instead", ios(11.0, 14.0)) API_UNAVAILABLE(tvos, watchos);
/// A picker that moves files elsewhere, or saves copies; every file must exist.
- (instancetype)initForExportingURLs:(NSArray<NSURL *> *)urls asCopy:(BOOL)asCopy NS_DESIGNATED_INITIALIZER API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(tvos, watchos);
/// A picker that moves files elsewhere; every file must exist.
- (instancetype)initForExportingURLs:(NSArray<NSURL *> *)urls API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(tvos, watchos);
/// The object told about choices.
@property (nullable, nonatomic, weak) id<UIDocumentPickerDelegate> delegate;
/// What the picker does with the files.
@property (nonatomic, assign, readonly) UIDocumentPickerMode documentPickerMode API_DEPRECATED("Use appropriate initializers instead", ios(8.0, 14.0)) API_UNAVAILABLE(watchos);
/// Whether several files may be chosen; no by default.
@property (nonatomic, assign) BOOL allowsMultipleSelection API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos);
/// Whether names show their extensions; no by default.
@property (assign, nonatomic) BOOL shouldShowFileExtensions API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// The folder shown first.
@property (nullable, nonatomic, copy) NSURL *directoryURL API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
@end

/// The controller a document provider extension shows inside a picker. It is never set up by a host here,
/// so every value stays empty.
API_DEPRECATED("Use enumeration based NSFileProviderExtension instead", ios(8.0, 14.0)) API_UNAVAILABLE(tvos, watchos)
@interface UIDocumentPickerExtensionViewController : UIViewController
/// Hands a file to the host and puts the picker away.
- (void)dismissGrantingAccessToURL:(nullable NSURL *)url;
/// Called before the controller is shown; does nothing by default.
- (void)prepareForPresentationInMode:(UIDocumentPickerMode)mode;
/// The mode the host asked for.
@property (nonatomic, readonly, assign) UIDocumentPickerMode documentPickerMode;
/// The file being exported or moved.
@property (nullable, nonatomic, readonly, copy) NSURL *originalURL;
/// The type identifiers the host accepts.
@property (nullable, nonatomic, readonly, copy) NSArray<NSString *> *validTypes;
/// The extension's provider.
@property (nonatomic, readonly, copy) NSString *providerIdentifier;
/// Where the extension keeps documents.
@property (nullable, nonatomic, readonly, copy) NSURL *documentStorageURL;
@end

/// Where an option is put in a document menu.
typedef NS_ENUM(NSUInteger, UIDocumentMenuOrder) {
    /// Before the others.
    UIDocumentMenuOrderFirst,
    /// After the others.
    UIDocumentMenuOrderLast
} API_DEPRECATED("", ios(8.0, 11.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(visionos, watchos);

/// What a document menu tells.
API_DEPRECATED("UIDocumentMenuDelegate is deprecated. Use UIDocumentPickerViewController directly.", ios(8.0, 13.0)) API_UNAVAILABLE(tvos, visionos) API_UNAVAILABLE(watchos)
@protocol UIDocumentMenuDelegate <NSObject>
/// A provider was chosen; its picker should be presented.
- (void)documentMenu:(UIDocumentMenuViewController *)documentMenu didPickDocumentPicker:(UIDocumentPickerViewController *)documentPicker;
@optional
/// The menu was put away.
- (void)documentMenuWasCancelled:(UIDocumentMenuViewController *)documentMenu;
@end

/// A menu of document providers and the program's own options. There are no providers here, so it holds only
/// the options added.
API_DEPRECATED("UIDocumentMenuViewController is deprecated. Use UIDocumentPickerViewController directly.", ios(8.0, 11.0)) API_UNAVAILABLE(tvos, visionos, watchos)
@interface UIDocumentMenuViewController : UIViewController
/// A menu for files with the type identifiers, in a mode.
- (instancetype)initWithDocumentTypes:(NSArray<NSString *> *)allowedUTIs inMode:(UIDocumentPickerMode)mode NS_DESIGNATED_INITIALIZER;
/// A menu for one file, in a mode.
- (instancetype)initWithURL:(NSURL *)url inMode:(UIDocumentPickerMode)mode NS_DESIGNATED_INITIALIZER;
/// A menu read from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// Adds an option of the program's own, first or last.
- (void)addOptionWithTitle:(NSString *)title image:(nullable UIImage *)image order:(UIDocumentMenuOrder)order handler:(void (^)(void))handler;
/// The object told about choices.
@property (nullable, nonatomic, weak) id<UIDocumentMenuDelegate> delegate;
@end

// MARK: Previews and Open In

/// A controller that previews a file or offers it to other apps. There are no previews or other apps here:
/// previewing fails, and the menus show as nothing.
API_AVAILABLE(ios(3.2)) API_UNAVAILABLE(watchos)
@interface UIDocumentInteractionController : NSObject <UIActionSheetDelegate>
/// A controller for a file.
+ (UIDocumentInteractionController *)interactionControllerWithURL:(NSURL *)url;
/// The object asked where to present and told about menus.
@property (nullable, nonatomic, weak) id<UIDocumentInteractionControllerDelegate> delegate;
/// The file; setting it sets the name from its last path component.
@property (nullable, strong) NSURL *URL;
/// The file's type identifier, as set.
@property (nullable, nonatomic, copy) NSString *UTI;
/// The name shown.
@property (nullable, copy) NSString *name;
/// Icons for the file; none here.
@property (nonatomic, readonly) NSArray<UIImage *> *icons;
/// A value handed to the app the file is sent to.
@property (nullable, nonatomic, strong) id annotation;
/// Shows a menu of actions for the file; answers yes, though nothing is shown.
- (BOOL)presentOptionsMenuFromRect:(CGRect)rect inView:(UIView *)view animated:(BOOL)animated;
/// Shows the actions menu from a bar button.
- (BOOL)presentOptionsMenuFromBarButtonItem:(UIBarButtonItem *)item animated:(BOOL)animated;
/// Previews the file; answers no, as there is no previewer.
- (BOOL)presentPreviewAnimated:(BOOL)animated;
/// Shows a menu of apps to open the file in; answers yes, though nothing is shown.
- (BOOL)presentOpenInMenuFromRect:(CGRect)rect inView:(UIView *)view animated:(BOOL)animated;
/// Shows the open-in menu from a bar button.
- (BOOL)presentOpenInMenuFromBarButtonItem:(UIBarButtonItem *)item animated:(BOOL)animated;
/// Puts the preview away.
- (void)dismissPreviewAnimated:(BOOL)animated;
/// Puts a menu away.
- (void)dismissMenuAnimated:(BOOL)animated;
/// A tap that previews and a long press that shows the options, for adding to a view.
@property (nonatomic, readonly) NSArray<__kindof UIGestureRecognizer *> *gestureRecognizers;
@end

/// What an interaction controller asks and tells.
API_AVAILABLE(ios(3.2)) API_UNAVAILABLE(watchos)
@protocol UIDocumentInteractionControllerDelegate <NSObject>
@optional
/// The controller a preview is presented from.
- (UIViewController *)documentInteractionControllerViewControllerForPreview:(UIDocumentInteractionController *)controller;
/// The rectangle a preview grows from.
- (CGRect)documentInteractionControllerRectForPreview:(UIDocumentInteractionController *)controller;
/// The view a preview grows from.
- (nullable UIView *)documentInteractionControllerViewForPreview:(UIDocumentInteractionController *)controller;
/// A preview is about to show.
- (void)documentInteractionControllerWillBeginPreview:(UIDocumentInteractionController *)controller;
/// A preview ended.
- (void)documentInteractionControllerDidEndPreview:(UIDocumentInteractionController *)controller;
/// The options menu is about to show.
- (void)documentInteractionControllerWillPresentOptionsMenu:(UIDocumentInteractionController *)controller;
/// The options menu went away.
- (void)documentInteractionControllerDidDismissOptionsMenu:(UIDocumentInteractionController *)controller;
/// The open-in menu is about to show.
- (void)documentInteractionControllerWillPresentOpenInMenu:(UIDocumentInteractionController *)controller;
/// The open-in menu went away.
- (void)documentInteractionControllerDidDismissOpenInMenu:(UIDocumentInteractionController *)controller;
/// The file is about to go to an app.
- (void)documentInteractionController:(UIDocumentInteractionController *)controller willBeginSendingToApplication:(nullable NSString *)application;
/// The file went to an app.
- (void)documentInteractionController:(UIDocumentInteractionController *)controller didEndSendingToApplication:(nullable NSString *)application;
/// Whether the copy or print actions are offered; replaced by the options menu.
- (BOOL)documentInteractionController:(UIDocumentInteractionController *)controller canPerformAction:(nullable SEL)action API_DEPRECATED("", ios(3.2, 6.0));
/// Performs the copy or print action; replaced by the options menu.
- (BOOL)documentInteractionController:(UIDocumentInteractionController *)controller performAction:(nullable SEL)action API_DEPRECATED("", ios(3.2, 6.0));
@end

// MARK: Document view controllers

/// A controller that shows a document: it opens it, and gives undo and redo buttons.
API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(tvos, watchos)
@interface UIDocumentViewController : UIViewController
/// A controller for a document, which it opens when it appears.
- (instancetype)initWithDocument:(nullable UIDocument *)document;
/// The document shown.
@property (nonatomic, strong, nullable) UIDocument *document;
/// What a launch screen shows for the document browser.
@property (nonatomic, strong) UIDocumentViewControllerLaunchOptions *launchOptions API_AVAILABLE(ios(18.0));
/// Called when the navigation item changed; does nothing by default.
- (void)navigationItemDidUpdate;
/// Opens the document if it is closed, then calls back on the main queue; no without a document.
- (void)openDocumentWithCompletionHandler:(void (^)(BOOL success))completionHandler;
/// Called when the document opened; does nothing by default.
- (void)documentDidOpen;
/// An optional group of undo and redo buttons that act on the document's undo manager.
@property (nonatomic, readonly) UIBarButtonItemGroup *undoRedoItemGroup;
@end

/// What the launch screen of a document app shows.
API_AVAILABLE(ios(18.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_NAME(UIDocumentViewController.LaunchOptions)
@interface UIDocumentViewControllerLaunchOptions : NSObject
/// The browser shown under the launch screen.
@property (nonatomic, strong) UIDocumentBrowserViewController *browserViewController;
/// The screen's title.
@property (nonatomic, copy) NSString *title;
/// The line under the title.
@property (nonatomic, copy, nullable) NSString *subtitle API_AVAILABLE(ios(27.0));
/// The main button.
@property (nonatomic, copy, nullable) UIAction *primaryAction;
/// The second button.
@property (nonatomic, copy, nullable) UIAction *secondaryAction;
/// The view a document opens into.
@property (nonatomic, strong, nullable) UIView *documentTargetView;
/// A view in front of the screen's background.
@property (nonatomic, strong, nullable) UIView *foregroundAccessoryView;
/// A view behind the screen's content.
@property (nonatomic, strong, nullable) UIView *backgroundAccessoryView;
/// The screen's background.
@property (nonatomic, strong) UIBackgroundConfiguration *background NS_REFINED_FOR_SWIFT;
/// A "Create Document" action for a purpose.
+ (UIAction *)createDocumentActionWithIntent:(UIDocumentCreationIntent)intent;
@end

/// What the system shows about a document: its link metadata, drags and share sheet.
API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos)
@interface UIDocumentProperties : NSObject
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
/// Properties whose metadata points at a file.
- (instancetype)initWithURL:(NSURL *)url;
/// Properties with a copy of the metadata.
- (instancetype)initWithMetadata:(LPLinkMetadata *)metadata;
/// The document's link metadata.
@property (nonatomic, readwrite, copy) LPLinkMetadata *metadata;
/// What is dragged from the document's title.
@property (nonatomic, readwrite, copy, nullable) NSArray<UIDragItem *> *(^dragItemsProvider)(id<UIDragSession>);
/// The share sheet offered from the title.
@property (nonatomic, readwrite, copy, nullable) UIActivityViewController *(^activityViewControllerProvider)(void);
/// Whether the title shows the document's icon; no by default.
@property (nonatomic) BOOL wantsIconRepresentation;
@end

NS_ASSUME_NONNULL_END
