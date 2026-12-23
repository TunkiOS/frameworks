#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIViewController.h>
#import <UIKit/UINavigationController.h>

@class UIImage, UIView, UISearchController, UIActivityViewController;

NS_ASSUME_NONNULL_BEGIN

// Controllers whose content is the system's own interface: the camera and photo library, the video editor, the
// dictionary, sharing, and search suggestions. There is no camera, photo library, dictionary or share sheet
// behind them here, so they report themselves unavailable and keep what they are given.

/// Where an image picker takes its pictures from.
typedef NS_ENUM(NSInteger, UIImagePickerControllerSourceType) {
    /// The photo library.
    UIImagePickerControllerSourceTypePhotoLibrary,
    /// The camera.
    UIImagePickerControllerSourceTypeCamera,
    /// The saved photos album.
    UIImagePickerControllerSourceTypeSavedPhotosAlbum,
} API_UNAVAILABLE(tvos, watchos) NS_SWIFT_NAME(UIImagePickerController.SourceType);

/// The quality of video a picker records or an editor writes.
typedef NS_ENUM(NSInteger, UIImagePickerControllerQualityType) {
    /// The highest quality.
    UIImagePickerControllerQualityTypeHigh = 0,
    /// Medium quality.
    UIImagePickerControllerQualityTypeMedium = 1,
    /// Low quality.
    UIImagePickerControllerQualityTypeLow = 2,
    /// 640 by 480 pixels.
    UIImagePickerControllerQualityType640x480 API_AVAILABLE(ios(4.0)) = 3,
    /// 1280 by 720 pixels, iFrame.
    UIImagePickerControllerQualityTypeIFrame1280x720 API_AVAILABLE(ios(5.0)) = 4,
    /// 960 by 540 pixels, iFrame.
    UIImagePickerControllerQualityTypeIFrame960x540 API_AVAILABLE(ios(5.0)) = 5,
} API_UNAVAILABLE(tvos, visionos, watchos) NS_SWIFT_NAME(UIImagePickerController.QualityType);

/// Whether the camera takes photos or video.
typedef NS_ENUM(NSInteger, UIImagePickerControllerCameraCaptureMode) {
    /// Photos.
    UIImagePickerControllerCameraCaptureModePhoto,
    /// Video.
    UIImagePickerControllerCameraCaptureModeVideo
} API_UNAVAILABLE(tvos, visionos, watchos) NS_SWIFT_NAME(UIImagePickerController.CameraCaptureMode);

/// Which camera.
typedef NS_ENUM(NSInteger, UIImagePickerControllerCameraDevice) {
    /// The back camera.
    UIImagePickerControllerCameraDeviceRear,
    /// The front camera.
    UIImagePickerControllerCameraDeviceFront
} API_UNAVAILABLE(tvos, visionos, watchos) NS_SWIFT_NAME(UIImagePickerController.CameraDevice);

/// When the flash fires.
typedef NS_ENUM(NSInteger, UIImagePickerControllerCameraFlashMode) {
    /// Never.
    UIImagePickerControllerCameraFlashModeOff = -1,
    /// When the light calls for it.
    UIImagePickerControllerCameraFlashModeAuto = 0,
    /// Always.
    UIImagePickerControllerCameraFlashModeOn = 1
} API_UNAVAILABLE(tvos, visionos, watchos) NS_SWIFT_NAME(UIImagePickerController.CameraFlashMode);

/// How a picked image's file is written.
typedef NS_ENUM(NSInteger, UIImagePickerControllerImageURLExportPreset) {
    /// In the most widely readable format.
    UIImagePickerControllerImageURLExportPresetCompatible = 0,
    /// In its own format.
    UIImagePickerControllerImageURLExportPresetCurrent
} API_DEPRECATED("Will be removed in a future release, use PHPicker.", ios(11, API_TO_BE_DEPRECATED), visionos(1.0, API_TO_BE_DEPRECATED)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_NAME(UIImagePickerController.ImageURLExportPreset);

/// A picker of photos and videos from the library or the camera. Neither exists here: no source type is
/// available, and choosing one raises NSInvalidArgumentException, as the system does for a missing source.
API_AVAILABLE(ios(2.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_UI_ACTOR
@interface UIImagePickerController : UINavigationController
/// Whether a source can be used; NO for every source here.
+ (BOOL)isSourceTypeAvailable:(UIImagePickerControllerSourceType)sourceType;
/// The kinds of media a source offers; nil for a source that is not available.
+ (nullable NSArray<NSString *> *)availableMediaTypesForSourceType:(UIImagePickerControllerSourceType)sourceType;
/// Whether a camera exists; NO here.
+ (BOOL)isCameraDeviceAvailable:(UIImagePickerControllerCameraDevice)cameraDevice API_UNAVAILABLE(visionos) API_AVAILABLE(ios(4.0));
/// Whether a camera has a flash; NO here.
+ (BOOL)isFlashAvailableForCameraDevice:(UIImagePickerControllerCameraDevice)cameraDevice API_UNAVAILABLE(visionos) API_AVAILABLE(ios(4.0));
/// The capture modes of a camera; nil for a camera that does not exist.
+ (nullable NSArray<NSNumber *> *)availableCaptureModesForCameraDevice:(UIImagePickerControllerCameraDevice)cameraDevice API_UNAVAILABLE(visionos) API_AVAILABLE(ios(4.0));
/// Where pictures come from; the photo library by default.
@property (nonatomic) UIImagePickerControllerSourceType sourceType;
/// The kinds of media offered; images by default.
@property (nonatomic, copy) NSArray<NSString *> *mediaTypes;
/// Whether the user may crop what they pick; NO by default.
@property (nonatomic) BOOL allowsEditing API_AVAILABLE(ios(3.1));
/// The old name for allowsEditing.
@property (nonatomic) BOOL allowsImageEditing API_DEPRECATED("", ios(2.0, 3.1)) API_UNAVAILABLE(visionos, watchos);
/// How a picked image's file is written.
@property (nonatomic) UIImagePickerControllerImageURLExportPreset imageExportPreset API_DEPRECATED("Will be removed in a future release, use PHPicker.", ios(11.0, API_TO_BE_DEPRECATED), visionos(1.0, API_TO_BE_DEPRECATED)) API_UNAVAILABLE(watchos);
/// The longest video recorded, in seconds; ten minutes by default.
@property (nonatomic) NSTimeInterval videoMaximumDuration API_AVAILABLE(ios(3.1)) API_UNAVAILABLE(visionos);
/// The quality of video recorded; medium by default.
@property (nonatomic) UIImagePickerControllerQualityType videoQuality API_AVAILABLE(ios(3.1)) API_UNAVAILABLE(visionos);
/// How a picked video's file is written.
@property (nonatomic, copy) NSString *videoExportPreset API_DEPRECATED("Will be removed in a future release, use PHPicker.", ios(11.0, API_TO_BE_DEPRECATED), visionos(1.0, API_TO_BE_DEPRECATED)) API_UNAVAILABLE(watchos);
/// Whether the camera's own controls show; raises NSInvalidArgumentException unless the source is the camera.
@property (nonatomic) BOOL showsCameraControls API_AVAILABLE(ios(3.1)) API_UNAVAILABLE(visionos);
/// A view drawn over the camera's picture.
@property (nullable, nonatomic, strong) __kindof UIView *cameraOverlayView API_AVAILABLE(ios(3.1)) API_UNAVAILABLE(visionos);
/// The transform of the camera's picture; the identity by default.
@property (nonatomic) CGAffineTransform cameraViewTransform API_AVAILABLE(ios(3.1)) API_UNAVAILABLE(visionos);
/// Takes a picture; does nothing, as there is no camera.
- (void)takePicture API_AVAILABLE(ios(3.1)) API_UNAVAILABLE(visionos);
/// Starts recording; NO, as there is no camera.
- (BOOL)startVideoCapture API_AVAILABLE(ios(4.0)) API_UNAVAILABLE(visionos);
/// Stops recording; does nothing.
- (void)stopVideoCapture API_AVAILABLE(ios(4.0)) API_UNAVAILABLE(visionos);
/// Whether the camera takes photos or video; photos by default.
@property (nonatomic) UIImagePickerControllerCameraCaptureMode cameraCaptureMode API_UNAVAILABLE(visionos) API_AVAILABLE(ios(4.0));
/// Which camera is used; the back one by default.
@property (nonatomic) UIImagePickerControllerCameraDevice cameraDevice API_UNAVAILABLE(visionos) API_AVAILABLE(ios(4.0));
/// When the flash fires; automatically by default.
@property (nonatomic) UIImagePickerControllerCameraFlashMode cameraFlashMode API_UNAVAILABLE(visionos) API_AVAILABLE(ios(4.0));
@end

/// The system's video trimmer. There is no video editing here: no video can be edited.
API_AVAILABLE(ios(3.1)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_UI_ACTOR
@interface UIVideoEditorController : UINavigationController
/// Whether a video can be edited; NO here.
+ (BOOL)canEditVideoAtPath:(NSString *)videoPath API_AVAILABLE(ios(3.1));
/// The video to edit.
@property (nonatomic, copy) NSString *videoPath;
/// The longest edited video, in seconds; ten minutes by default.
@property (nonatomic) NSTimeInterval videoMaximumDuration;
/// The quality of the edited video; medium by default.
@property (nonatomic) UIImagePickerControllerQualityType videoQuality API_UNAVAILABLE(visionos);
@end

/// The system's dictionary page for a term. There are no dictionaries here: no term has a definition, and the
/// controller shows an empty view.
API_AVAILABLE(ios(5.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_UI_ACTOR
@interface UIReferenceLibraryViewController : UIViewController
/// Whether a dictionary defines a term; NO here.
+ (BOOL)dictionaryHasDefinitionForTerm:(NSString *)term;
/// A page for a term.
- (instancetype)initWithTerm:(NSString *)term NS_DESIGNATED_INITIALIZER;
/// A page read from an archive, for the term it was archived with.
- (instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
- (instancetype)initWithNibName:(nullable NSString *)nibNameOrNil bundle:(nullable NSBundle *)nibBundleOrNil NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;
@end

/// A suggestion a search controller offers: a plain or attributed string, a description and an icon.
API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UISearchSuggestionItem : NSObject
/// A suggestion of a string.
+ (instancetype)suggestionWithLocalizedSuggestion:(NSString *)suggestion;
/// A suggestion of a string, with a description.
+ (instancetype)suggestionWithLocalizedSuggestion:(NSString *)suggestion descriptionString:(nullable NSString *)description;
/// A suggestion of a string, with a description and an icon.
+ (instancetype)suggestionWithLocalizedSuggestion:(NSString *)suggestion descriptionString:(nullable NSString *)description iconImage:(nullable UIImage *)iconImage;
/// A suggestion of an attributed string.
+ (instancetype)suggestionWithLocalizedAttributedSuggestion:(NSAttributedString *)suggestion;
/// A suggestion of an attributed string, with a description.
+ (instancetype)suggestionWithLocalizedAttributedSuggestion:(NSAttributedString *)suggestion descriptionString:(nullable NSString *)description;
/// A suggestion of an attributed string, with a description and an icon.
+ (instancetype)suggestionWithLocalizedAttributedSuggestion:(NSAttributedString *)suggestion descriptionString:(nullable NSString *)description iconImage:(nullable UIImage *)iconImage;
/// A suggestion of a string.
- (instancetype)initWithLocalizedSuggestion:(NSString *)suggestion;
/// A suggestion of a string, with a description.
- (instancetype)initWithLocalizedSuggestion:(NSString *)suggestion localizedDescription:(nullable NSString *)description;
/// A suggestion of a string, with a description and an icon.
- (instancetype)initWithLocalizedSuggestion:(NSString *)suggestion localizedDescription:(nullable NSString *)description iconImage:(nullable UIImage *)iconImage;
/// A suggestion of an attributed string.
- (instancetype)initWithLocalizedAttributedSuggestion:(NSAttributedString *)suggestion;
/// A suggestion of an attributed string, with a description.
- (instancetype)initWithLocalizedAttributedSuggestion:(NSAttributedString *)suggestion localizedDescription:(nullable NSString *)description;
/// A suggestion of an attributed string, with a description and an icon.
- (instancetype)initWithLocalizedAttributedSuggestion:(NSAttributedString *)suggestion localizedDescription:(nullable NSString *)description iconImage:(nullable UIImage *)iconImage;
/// The suggestion's string; nil for one made from an attributed string.
@property (nonatomic, readonly, nullable) NSString *localizedSuggestion;
/// The suggestion's attributed string; nil for one made from a plain string.
@property (nonatomic, readonly, nullable) NSAttributedString *localizedAttributedSuggestion;
/// The suggestion's description.
@property (nonatomic, readonly, nullable) NSString *localizedDescription;
/// The suggestion's icon.
@property (nonatomic, readonly, nullable) UIImage *iconImage;
/// An object the app keeps with the suggestion.
@property (nonatomic, strong, nullable) id representedObject;
@end

/// The name of a kind of activity.
typedef NSString *UIActivityType NS_TYPED_EXTENSIBLE_ENUM API_AVAILABLE(ios(6.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UIActivity.ActivityType);

/// Whether an activity acts on the items or shares them.
typedef NS_ENUM(NSInteger, UIActivityCategory) {
    /// Acts on the items.
    UIActivityCategoryAction,
    /// Shares the items.
    UIActivityCategoryShare,
} API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(watchos) __TVOS_PROHIBITED NS_SWIFT_NAME(UIActivity.Category);

/// A service an activity view controller offers, which a subclass describes and performs.
API_AVAILABLE(ios(6.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIActivity : NSObject
/// The kind of the class's activities; acting on the items by default.
@property (class, nonatomic, readonly) UIActivityCategory activityCategory API_AVAILABLE(ios(7.0));
/// The activity's kind; nil by default.
@property (nonatomic, readonly, nullable) UIActivityType activityType;
/// The activity's title; nil by default.
@property (nonatomic, readonly, nullable) NSString *activityTitle;
/// The activity's image; nil by default.
@property (nonatomic, readonly, nullable) UIImage *activityImage;
/// Whether the activity can act on items; NO by default.
- (BOOL)canPerformWithActivityItems:(NSArray *)activityItems;
/// Gets ready to act on items; does nothing by default.
- (void)prepareWithActivityItems:(NSArray *)activityItems;
/// A controller to show while the activity runs; nil by default.
@property (nonatomic, readonly, nullable) UIViewController *activityViewController;
/// Acts on the items; ends the activity at once by default.
- (void)performActivity;
/// Ends the activity, telling the activity view controller that started it.
- (void)activityDidFinish:(BOOL)completed;
@end

/// An operation that works out an item to share when an activity asks for it, standing in with a placeholder
/// until then.
API_AVAILABLE(ios(6.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIActivityItemProvider : NSOperation
- (instancetype)init NS_UNAVAILABLE;
/// A provider that stands in with a placeholder.
- (instancetype)initWithPlaceholderItem:(id)placeholderItem NS_DESIGNATED_INITIALIZER;
/// The item that stands in until the real one is worked out.
@property (nullable, nonatomic, strong, readonly) id placeholderItem;
/// The kind of activity the item is worked out for, while it is.
@property (nullable, nonatomic, copy, readonly) UIActivityType activityType;
/// The item, worked out by a subclass; nil by default.
@property (nonnull, nonatomic, readonly) id item;
/// The placeholder, standing in for the item.
- (id)activityViewControllerPlaceholderItem:(UIActivityViewController *)activityViewController;
/// The item for a kind of activity: the operation is run, if it has not been, and its item returned.
- (nullable id)activityViewController:(UIActivityViewController *)activityViewController itemForActivityType:(nullable UIActivityType)activityType;
@end

/// A block told when an activity view controller's activity ends.
typedef void (^UIActivityViewControllerCompletionHandler)(UIActivityType __nullable activityType, BOOL completed) API_AVAILABLE(ios(6.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UIActivityViewController.CompletionHandler);
/// A block told when an activity view controller's activity ends, with the items it returned.
typedef void (^UIActivityViewControllerCompletionWithItemsHandler)(UIActivityType __nullable activityType, BOOL completed, NSArray * __nullable returnedItems, NSError * __nullable activityError) API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UIActivityViewController.CompletionWithItemsHandler);

/// Sections of the share sheet that can be left out.
typedef NS_OPTIONS(NSUInteger, UIActivitySectionTypes) {
    /// None.
    UIActivitySectionTypesNone = 0,
    /// The suggested people.
    UIActivitySectionTypesPeopleSuggestions = (1 << 0),
} API_AVAILABLE(ios(18.0)) API_UNAVAILABLE(watchos, tvos);

@class UIActivityItemsConfiguration;

/// The system's share sheet for items and the app's own activities. There is no share sheet here: presented, it
/// shows an empty view and offers no activity.
API_AVAILABLE(ios(6.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIActivityViewController : UIViewController
- (instancetype)init NS_UNAVAILABLE;
- (instancetype)initWithNibName:(nullable NSString *)nibNameOrNil bundle:(nullable NSBundle *)nibBundleOrNil NS_UNAVAILABLE;
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_UNAVAILABLE;
/// A share sheet for items and the app's own activities.
- (instancetype)initWithActivityItems:(NSArray *)activityItems applicationActivities:(nullable NSArray<__kindof UIActivity *> *)applicationActivities NS_DESIGNATED_INITIALIZER;
/// A share sheet for the items a configuration gives.
- (instancetype)initWithActivityItemsConfiguration:(id)activityItemsConfiguration API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, tvos);
/// The old block told when the activity ends.
@property (nullable, nonatomic, copy) UIActivityViewControllerCompletionHandler completionHandler API_DEPRECATED_WITH_REPLACEMENT("completionWithItemsHandler", ios(6.0, 8.0)) API_UNAVAILABLE(visionos, watchos);
/// The block told when the activity ends.
@property (nullable, nonatomic, copy) UIActivityViewControllerCompletionWithItemsHandler completionWithItemsHandler API_AVAILABLE(ios(8.0));
/// Kinds of activity not to offer.
@property (nullable, nonatomic, copy) NSArray<UIActivityType> *excludedActivityTypes;
/// Whether one activity may be shown prominently; NO by default.
@property (nonatomic) BOOL allowsProminentActivity API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(watchos, tvos);
/// Sections not to show.
@property (nonatomic) UIActivitySectionTypes excludedActivitySectionTypes API_AVAILABLE(ios(18.0)) API_UNAVAILABLE(watchos, tvos);
@end

/// The name of a piece of metadata about shared items.
typedef NSString *UIActivityItemsConfigurationMetadataKey NS_TYPED_EXTENSIBLE_ENUM API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos) API_UNAVAILABLE(tvos);
/// What a preview of a shared item is for.
typedef NSString *UIActivityItemsConfigurationPreviewIntent NS_TYPED_EXTENSIBLE_ENUM API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos) API_UNAVAILABLE(tvos);
/// A way shared items can be used.
typedef NSString *UIActivityItemsConfigurationInteraction NS_TYPED_EXTENSIBLE_ENUM API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos) API_UNAVAILABLE(tvos);

/// Items to share, as objects or item providers, with blocks that give their metadata and previews.
API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos) API_UNAVAILABLE(tvos) NS_SWIFT_UI_ACTOR
@interface UIActivityItemsConfiguration : NSObject
/// A configuration of objects that can be written to item providers.
+ (instancetype)activityItemsConfigurationWithObjects:(NSArray *)objects;
/// A configuration of item providers.
+ (instancetype)activityItemsConfigurationWithItemProviders:(NSArray<NSItemProvider *> *)itemProviders;
/// A configuration of objects that can be written to item providers.
- (instancetype)initWithObjects:(NSArray *)objects;
/// A configuration of item providers.
- (instancetype)initWithItemProviders:(NSArray<NSItemProvider *> *)itemProviders;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
/// An object the app keeps with the configuration.
@property (nonatomic, strong, nullable) id localObject;
/// The ways the items can be used; sharing by default.
@property (nonatomic, copy) NSArray<UIActivityItemsConfigurationInteraction> *supportedInteractions;
/// The block that gives metadata about all the items.
@property (nonatomic, strong, nullable) id _Nullable (^metadataProvider)(UIActivityItemsConfigurationMetadataKey key);
/// The block that gives metadata about one item.
@property (nonatomic, strong, nullable) id _Nullable (^perItemMetadataProvider)(NSInteger index, UIActivityItemsConfigurationMetadataKey key);
/// The block that gives a preview of one item.
@property (nonatomic, strong, nullable) NSItemProvider * _Nullable (^previewProvider)(NSInteger index, UIActivityItemsConfigurationPreviewIntent intent, CGSize suggestedPreviewSize);
/// The block that gives the app's own activities.
@property (nonatomic, strong, nullable) NSArray<UIActivity *> *(^applicationActivitiesProvider)(void);
/// The item providers of the items.
@property (nonatomic, readonly, copy) NSArray<NSItemProvider *> *itemProvidersForActivityItemsConfiguration;
/// Whether the items support a way of use: one of the supported interactions.
- (BOOL)activityItemsConfigurationSupportsInteraction:(UIActivityItemsConfigurationInteraction)interaction NS_SWIFT_NAME(activityItemsConfigurationSupports(interaction:));
/// Metadata about all the items, from the metadata block.
- (nullable id)activityItemsConfigurationMetadataForKey:(UIActivityItemsConfigurationMetadataKey)key NS_SWIFT_NAME(activityItemsConfigurationMetadata(key:));
/// Metadata about one item, from the per-item block.
- (nullable id)activityItemsConfigurationMetadataForItemAtIndex:(NSInteger)index key:(UIActivityItemsConfigurationMetadataKey)key;
/// A preview of one item, from the preview block.
- (nullable NSItemProvider *)activityItemsConfigurationPreviewForItemAtIndex:(NSInteger)index intent:(UIActivityItemsConfigurationPreviewIntent)intent suggestedSize:(CGSize)suggestedSize;
/// The app's own activities, from their block.
@property (nonatomic, readonly, copy) NSArray<UIActivity *> *applicationActivitiesForActivityItemsConfiguration;
@end

/// A container that shows a search controller's bar and results as its content.
API_AVAILABLE(ios(9.1)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UISearchContainerViewController : UIViewController
/// The search controller shown.
@property (nonatomic, strong, readonly) UISearchController *searchController;
/// A container for a search controller.
- (instancetype)initWithSearchController:(UISearchController *)searchController;
@end

NS_ASSUME_NONNULL_END
