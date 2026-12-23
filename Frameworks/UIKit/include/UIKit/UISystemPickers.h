#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIViewController.h>
#import <UIKit/UIControl.h>
#import <UIKit/UIFontDescriptor.h>
#import <UIKit/UITraitCollection.h>

NS_ASSUME_NONNULL_BEGIN

@class UIColor, UIBlurEffect, UISearchBar, UITableView, UINavigationItem, UIWindowScene, CKShare, CKContainer;
@class UIColorPickerViewController, UIFontPickerViewController, UICloudSharingController, UIScreenshotService, UISearchDisplayController;
@class UIZoomTransitionInteractionContext, UIZoomTransitionAlignmentRectContext;
@protocol UIActivityItemSource, UITableViewDataSource, UITableViewDelegate;

// MARK: Colors

/// What a color picker tells as colors are chosen.
API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, tvos)
@protocol UIColorPickerViewControllerDelegate <NSObject>
@optional
/// A color was chosen; replaced by the method that says whether the choice is still going on.
- (void)colorPickerViewControllerDidSelectColor:(UIColorPickerViewController *)viewController API_DEPRECATED_WITH_REPLACEMENT("colorPickerViewController:didSelectColor:continuously:", ios(14.0, 15.0));
/// A color was chosen, as a single pick or while the person is still dragging.
- (void)colorPickerViewController:(UIColorPickerViewController *)viewController didSelectColor:(UIColor *)color continuously:(BOOL)continuously API_AVAILABLE(ios(15.0));
/// The picker was put away.
- (void)colorPickerViewControllerDidFinish:(UIColorPickerViewController *)viewController;
@end

/// The system's color picker. There is no picker to show here: presenting it shows an empty controller, and
/// only colors set by the program are chosen.
API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, tvos)
@interface UIColorPickerViewController : UIViewController
/// The object told about choices.
@property (nullable, weak, nonatomic) id<UIColorPickerViewControllerDelegate> delegate;
/// The color chosen; opaque black until set.
@property (strong, nonatomic) UIColor *selectedColor;
/// Whether colors may be partly transparent; yes by default.
@property (nonatomic) BOOL supportsAlpha;
/// Whether the picker offers to sample a color from the screen; yes by default.
@property (nonatomic) BOOL supportsEyedropper API_AVAILABLE(ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// How bright an extended-range color may be; 1 means standard range only.
@property (nonatomic) CGFloat maximumLinearExposure API_AVAILABLE(ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
- (instancetype)initWithNibName:(nullable NSString *)nibNameOrNil bundle:(nullable NSBundle *)nibBundleOrNil NS_UNAVAILABLE;
/// A picker shown as a form sheet.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
@end

/// A control that shows a color and, when tapped, would present a color picker; there is no picker here, so
/// a tap changes nothing.
API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(tvos, watchos)
@interface UIColorWell : UIControl
/// The title a presented picker would show.
@property (nullable, nonatomic, copy) NSString *title;
/// Whether colors may be partly transparent; yes by default.
@property (nonatomic) BOOL supportsAlpha;
/// The color shown; none until set.
@property (nullable, nonatomic, strong) UIColor *selectedColor;
/// Whether a presented picker would offer to sample the screen; yes by default.
@property (nonatomic) BOOL supportsEyedropper API_AVAILABLE(ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// How bright an extended-range color may be; 0 until set.
@property (nonatomic) CGFloat maximumLinearExposure API_AVAILABLE(ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
@end

// MARK: Fonts

/// What a font picker tells when it is put away.
API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(tvos, watchos)
@protocol UIFontPickerViewControllerDelegate <NSObject>
@optional
/// The picker was put away without a choice.
- (void)fontPickerViewControllerDidCancel:(UIFontPickerViewController *)viewController;
/// A font was chosen: the picker's selected descriptor.
- (void)fontPickerViewControllerDidPickFont:(UIFontPickerViewController *)viewController;
@end

/// Which fonts a font picker offers, and how it shows them.
API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(tvos, watchos)
NS_SWIFT_NAME(UIFontPickerViewController.Configuration)
@interface UIFontPickerViewControllerConfiguration : NSObject <NSCopying>
/// Whether each face is offered, not only each family; no by default.
@property (nonatomic) BOOL includeFaces;
/// Whether names are shown in the system font rather than in their own; no by default.
@property (nonatomic) BOOL displayUsingSystemFont;
/// The traits a font must have to be offered; none by default.
@property (nonatomic) UIFontDescriptorSymbolicTraits filteredTraits;
/// The test on a font's languages that it must pass to be offered; none by default.
@property (nullable, copy, nonatomic) NSPredicate *filteredLanguagesPredicate API_DEPRECATED("Use languageFilter", ios(13.0, 18.0));
/// A test passed by fonts that support any of the languages, or nil for an empty list.
+ (nullable NSPredicate *)filterPredicateForFilteredLanguages:(NSArray<NSString *> *)filteredLanguages API_DEPRECATED("Use languageFilter", ios(13.0, 18.0));
@end

/// The system's font picker. There is no list of fonts to show here: presenting it shows an empty
/// controller, and nothing is chosen unless the program sets it.
API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(tvos, watchos)
@interface UIFontPickerViewController : UIViewController
/// A picker with its own copy of the configuration, shown as a popover.
- (instancetype)initWithConfiguration:(UIFontPickerViewControllerConfiguration *)configuration NS_DESIGNATED_INITIALIZER;
/// The configuration the picker was made with.
@property (readonly, copy, nonatomic) UIFontPickerViewControllerConfiguration *configuration;
/// The object told when the picker is put away.
@property (nullable, weak, nonatomic) id<UIFontPickerViewControllerDelegate> delegate;
/// The font chosen; none until set.
@property (nullable, strong, nonatomic) UIFontDescriptor *selectedFontDescriptor;
- (instancetype)initWithNibName:(nullable NSString *)nibNameOrNil bundle:(nullable NSBundle *)nibBundleOrNil NS_UNAVAILABLE;
@end

// MARK: Sharing through iCloud

/// Which kinds of permission a sharing controller offers.
typedef NS_OPTIONS(NSUInteger, UICloudSharingPermissionOptions) {
    /// The kinds the share allows.
    UICloudSharingPermissionStandard = 0,
    /// Anyone with the link may join.
    UICloudSharingPermissionAllowPublic = 1 << 0,
    /// Only those invited may join.
    UICloudSharingPermissionAllowPrivate = 1 << 1,
    /// Those who join may only read.
    UICloudSharingPermissionAllowReadOnly = 1 << 2,
    /// Those who join may change the records.
    UICloudSharingPermissionAllowReadWrite = 1 << 3,
} API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(watchos);

/// What a sharing controller asks for and tells.
API_UNAVAILABLE(tvos) API_UNAVAILABLE(watchos)
@protocol UICloudSharingControllerDelegate <NSObject>
/// Saving the share failed.
- (void)cloudSharingController:(UICloudSharingController *)csc failedToSaveShareWithError:(NSError *)error;
/// The title of what is shared.
- (nullable NSString *)itemTitleForCloudSharingController:(UICloudSharingController *)csc;
@optional
/// A picture of what is shared.
- (nullable NSData *)itemThumbnailDataForCloudSharingController:(UICloudSharingController *)csc;
/// The type of what is shared, as a type identifier.
- (nullable NSString *)itemTypeForCloudSharingController:(UICloudSharingController *)csc;
/// The share was saved.
- (void)cloudSharingControllerDidSaveShare:(UICloudSharingController *)csc;
/// The person stopped sharing.
- (void)cloudSharingControllerDidStopSharing:(UICloudSharingController *)csc;
@end

/// The system's screen for inviting people to iCloud records. There is no iCloud service here: the
/// preparation handler is never called and no share is saved.
API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(tvos, watchos)
@interface UICloudSharingController : UIViewController
- (instancetype)initWithNibName:(nullable NSString *)nibNameOrNil bundle:(nullable NSBundle *)nibBundleOrNil NS_UNAVAILABLE;
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_UNAVAILABLE;
/// A controller that would save a new share through the handler, shown over the full screen.
- (instancetype)initWithPreparationHandler:(void (^)(UICloudSharingController *controller, void (^preparationCompletionHandler)(CKShare * _Nullable, CKContainer * _Nullable, NSError * _Nullable)))preparationHandler API_DEPRECATED("Use -[UIActivityViewController initWithActivityItemsConfiguration:] passing an NSItemProvider with registered CKShare and CKContainer", ios(10.0, 17.0));
/// A controller for a share that exists.
- (instancetype)initWithShare:(CKShare *)share container:(CKContainer *)container;
/// The object asked about the item and told about the share.
@property (nonatomic, weak) id<UICloudSharingControllerDelegate> delegate;
/// The share, when made with one.
@property (nonatomic, readonly, strong, nullable) CKShare *share;
/// The permissions offered; the standard ones by default.
@property (nonatomic) UICloudSharingPermissionOptions availablePermissions;
/// A source of items for a share sheet, standing for this controller.
- (id <UIActivityItemSource>)activityItemSource;
@end

// MARK: Screenshots

/// What gives a full-document picture for a screenshot.
API_UNAVAILABLE(visionos, watchos)
@protocol UIScreenshotServiceDelegate <NSObject>
@optional
/// Gives PDF data of the whole document, the page shown and the part of it on screen.
- (void)screenshotService:(UIScreenshotService *)screenshotService generatePDFRepresentationWithCompletion:(void (^)(NSData *_Nullable PDFData, NSInteger indexOfCurrentPage, CGRect rectInCurrentPage))completionHandler;
@end

/// A scene's link to the screenshot feature. No screenshots are taken here, so the delegate is never asked.
API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(visionos, watchos)
@interface UIScreenshotService : NSObject
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
/// The object that would give the PDF.
@property (nonatomic, weak, nullable) id<UIScreenshotServiceDelegate> delegate;
/// The scene the service belongs to.
@property (nonatomic, weak, readonly, nullable) UIWindowScene *windowScene;
@end

// MARK: The old search display controller

/// What an old search display controller would tell; it is never told, as the class cannot be made.
API_UNAVAILABLE(tvos, visionos, watchos)
@protocol UISearchDisplayDelegate <NSObject>
@optional
/// Searching is about to start.
- (void)searchDisplayControllerWillBeginSearch:(UISearchDisplayController *)controller API_DEPRECATED("", ios(3.0, 8.0));
/// Searching started.
- (void)searchDisplayControllerDidBeginSearch:(UISearchDisplayController *)controller API_DEPRECATED("", ios(3.0, 8.0));
/// Searching is about to end.
- (void)searchDisplayControllerWillEndSearch:(UISearchDisplayController *)controller API_DEPRECATED("", ios(3.0, 8.0));
/// Searching ended.
- (void)searchDisplayControllerDidEndSearch:(UISearchDisplayController *)controller API_DEPRECATED("", ios(3.0, 8.0));
/// The results table was made.
- (void)searchDisplayController:(UISearchDisplayController *)controller didLoadSearchResultsTableView:(UITableView *)tableView API_DEPRECATED("", ios(3.0, 8.0));
/// The results table is about to go.
- (void)searchDisplayController:(UISearchDisplayController *)controller willUnloadSearchResultsTableView:(UITableView *)tableView API_DEPRECATED("", ios(3.0, 8.0));
/// The results table is about to show.
- (void)searchDisplayController:(UISearchDisplayController *)controller willShowSearchResultsTableView:(UITableView *)tableView API_DEPRECATED("", ios(3.0, 8.0));
/// The results table showed.
- (void)searchDisplayController:(UISearchDisplayController *)controller didShowSearchResultsTableView:(UITableView *)tableView API_DEPRECATED("", ios(3.0, 8.0));
/// The results table is about to hide.
- (void)searchDisplayController:(UISearchDisplayController *)controller willHideSearchResultsTableView:(UITableView *)tableView API_DEPRECATED("", ios(3.0, 8.0));
/// The results table hid.
- (void)searchDisplayController:(UISearchDisplayController *)controller didHideSearchResultsTableView:(UITableView *)tableView API_DEPRECATED("", ios(3.0, 8.0));
/// Whether the results should reload for new text.
- (BOOL)searchDisplayController:(UISearchDisplayController *)controller shouldReloadTableForSearchString:(nullable NSString *)searchString API_DEPRECATED("", ios(3.0, 8.0));
/// Whether the results should reload for a new scope.
- (BOOL)searchDisplayController:(UISearchDisplayController *)controller shouldReloadTableForSearchScope:(NSInteger)searchOption API_DEPRECATED("", ios(3.0, 8.0));
@end

/// The search controller of iOS 3 to 7. The system no longer makes one for programs built against a current
/// SDK: every initializer raises, as it does there.
API_DEPRECATED("UISearchDisplayController has been replaced with UISearchController", ios(3.0, 8.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(visionos, watchos)
@interface UISearchDisplayController : NSObject
/// Raises: the class is no longer supported.
- (instancetype)initWithSearchBar:(UISearchBar *)searchBar contentsController:(UIViewController *)viewController;
/// The object told about searching.
@property (nullable, nonatomic, assign) id<UISearchDisplayDelegate> delegate;
/// Whether searching is under way.
@property (nonatomic, getter=isActive) BOOL active;
/// Starts or ends searching.
- (void)setActive:(BOOL)visible animated:(BOOL)animated;
/// The bar searched from.
@property (nonatomic, readonly) UISearchBar *searchBar;
/// The controller whose contents are searched.
@property (nonatomic, readonly) UIViewController *searchContentsController;
/// The table of results.
@property (nonatomic, readonly) UITableView *searchResultsTableView;
/// The source of the results table's rows.
@property (nullable, nonatomic, weak) id<UITableViewDataSource> searchResultsDataSource;
/// The delegate of the results table.
@property (nullable, nonatomic, weak) id<UITableViewDelegate> searchResultsDelegate;
/// The title shown over the results.
@property (nullable, nonatomic, copy) NSString *searchResultsTitle API_AVAILABLE(ios(5.0));
/// Whether the bar sits in the navigation bar.
@property (nonatomic, assign) BOOL displaysSearchBarInNavigationBar API_AVAILABLE(ios(7.0));
/// The navigation item that holds the bar there.
@property (nullable, nonatomic, readonly) UINavigationItem *navigationItem API_AVAILABLE(ios(7.0));
@end

// MARK: Collaboration

/// Whether a share sheet sends a copy or invites people to work together.
typedef NS_ENUM(NSInteger, UIActivityCollaborationMode) {
    /// A copy is sent.
    UIActivityCollaborationModeSendCopy,
    /// People are invited to collaborate.
    UIActivityCollaborationModeCollaborate,
} API_AVAILABLE(ios(18.0)) API_UNAVAILABLE(watchos, tvos);

/// A sharing mode that is turned off, and the alert that explains why.
API_AVAILABLE(ios(18.0)) API_UNAVAILABLE(watchos, tvos)
NS_SWIFT_NAME(UIActivityViewController.CollaborationModeRestriction)
@interface UIActivityCollaborationModeRestriction : NSObject <NSSecureCoding, NSCopying>
/// The mode turned off.
@property (nonatomic, readonly) UIActivityCollaborationMode disabledMode;
/// The alert's title.
@property (nonatomic, readonly, copy, nullable) NSString *alertTitle;
/// The alert's message.
@property (nonatomic, readonly, copy, nullable) NSString *alertMessage;
/// The title of the alert's button that closes it; "OK" when a title and message were given without one.
@property (nonatomic, readonly, copy, nullable) NSString *alertDismissButtonTitle;
/// The title of a second button that offers a way out.
@property (nonatomic, readonly, copy, nullable) NSString *alertRecoverySuggestionButtonTitle;
/// The address the second button opens.
@property (nonatomic, readonly, copy, nullable) NSURL *alertRecoverySuggestionButtonLaunchURL;
/// A restriction with no alert.
- (instancetype)initWithDisabledMode:(UIActivityCollaborationMode)disabledMode;
/// A restriction with an alert closed by an OK button.
- (instancetype)initWithDisabledMode:(UIActivityCollaborationMode)disabledMode alertTitle:(NSString *)alertTitle alertMessage:(NSString *)alertMessage;
/// A restriction with an alert and its button's title.
- (instancetype)initWithDisabledMode:(UIActivityCollaborationMode)disabledMode alertTitle:(NSString *)alertTitle alertMessage:(NSString *)alertMessage alertDismissButtonTitle:(NSString *)alertDismissButtonTitle;
/// A restriction with an alert, its button and a second button that opens an address.
- (instancetype)initWithDisabledMode:(UIActivityCollaborationMode)disabledMode alertTitle:(NSString *)alertTitle alertMessage:(NSString *)alertMessage alertDismissButtonTitle:(NSString *)alertDismissButtonTitle alertRecoverySuggestionButtonTitle:(NSString *)alertRecoverySuggestionButtonTitle alertRecoverySuggestionButtonLaunchURL:(NSURL *)alertRecoverySuggestionButtonLaunchURL;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
/// The mode and every alert value, as the system writes them.
- (NSString *)description;
@end

// MARK: Zoom transitions

/// Choices for a zoom transition.
API_AVAILABLE(ios(18.0)) API_UNAVAILABLE(watchos)
NS_SWIFT_NAME(UIViewControllerTransition.ZoomOptions)
@interface UIZoomTransitionOptions : NSObject <NSCopying>
/// Whether a dismissing gesture may start; nil lets every one start.
@property (nonatomic, copy, nullable) BOOL (^interactiveDismissShouldBegin)(UIZoomTransitionInteractionContext *);
/// The part of the zoomed controller's view that lines up with the source view.
@property (nonatomic, copy, nullable) CGRect (^alignmentRectProvider)(UIZoomTransitionAlignmentRectContext *) NS_REFINED_FOR_SWIFT;
/// The color laid behind the zoomed view.
@property (nonatomic, strong, nullable) UIColor *dimmingColor;
/// The blur laid behind the zoomed view.
@property (nonatomic, strong, nullable) UIBlurEffect *dimmingVisualEffect;
@end

/// Where a dismissing gesture is, for deciding whether it may start.
API_AVAILABLE(ios(18.0)) API_UNAVAILABLE(watchos)
NS_SWIFT_NAME(UIZoomTransitionOptions.InteractionContext)
@interface UIZoomTransitionInteractionContext : NSObject
/// The touch's place in the zoomed view.
@property (nonatomic, readonly) CGPoint location;
/// How fast the touch moves.
@property (nonatomic, readonly) CGVector velocity;
/// Whether the gesture would start if allowed.
@property (nonatomic, readonly) BOOL willBegin;
@end

/// The views a zoom lines up.
API_AVAILABLE(ios(18.0)) API_UNAVAILABLE(watchos)
NS_SWIFT_NAME(UIZoomTransitionOptions.AlignmentRectContext)
@interface UIZoomTransitionAlignmentRectContext : NSObject
/// The view zoomed from.
@property (nonatomic, readonly) UIView *sourceView;
/// The controller zoomed to.
@property (nonatomic, readonly) UIViewController *zoomedViewController;
@end

/// The controllers a zoom's source view is asked for.
API_AVAILABLE(ios(18.0)) API_UNAVAILABLE(watchos)
NS_SWIFT_NAME(UIViewControllerTransition.ZoomSourceViewProviderContext)
@interface UIZoomTransitionSourceViewProviderContext : NSObject
/// The controller zoomed from.
@property (nonatomic, strong, readonly) UIViewController *sourceViewController;
/// The controller zoomed to.
@property (nonatomic, strong, readonly) UIViewController *zoomedViewController;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
@end

// MARK: Split view layout environment

/// Whether content sits in an expanded or a collapsed split view, or in none.
typedef NS_ENUM(NSInteger, UISplitViewControllerLayoutEnvironment) {
    /// Not in a split view.
    UISplitViewControllerLayoutEnvironmentNone,
    /// In a split view showing its columns side by side.
    UISplitViewControllerLayoutEnvironmentExpanded,
    /// In a split view collapsed to one column.
    UISplitViewControllerLayoutEnvironmentCollapsed
} API_AVAILABLE(ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UISplitViewController.LayoutEnvironment);

/// The trait that holds the split view layout environment; none by default.
API_AVAILABLE(ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT
@interface UITraitSplitViewControllerLayoutEnvironment : NSObject <UINSIntegerTraitDefinition>
@end

NS_ASSUME_NONNULL_END
