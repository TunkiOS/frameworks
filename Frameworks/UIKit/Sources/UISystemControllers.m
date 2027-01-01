#import <UIKit/UIKit.h>

// Controllers whose content is the system's own interface. With no camera, photo library, video editor,
// dictionary or share sheet here, they keep what they are given and report each service unavailable. Written
// in Objective-C, where their many plain properties are stored by the compiler.

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
#pragma clang diagnostic ignored "-Wdeprecated-implementations"

@implementation UIImagePickerController {
    UIImagePickerControllerSourceType _source;
    BOOL _showsControls;
    NSArray<NSString *> *_mediaTypes;
    UIView *_cameraOverlayView;
    CGAffineTransform _cameraViewTransform;
    UIImagePickerControllerCameraCaptureMode _cameraCaptureMode;
    UIImagePickerControllerCameraDevice _cameraDevice;
    UIImagePickerControllerCameraFlashMode _cameraFlashMode;
}

// The navigation controller keeps the delegate.
@dynamic delegate;

@synthesize allowsEditing = _allowsEditing, imageExportPreset = _imageExportPreset,
    videoMaximumDuration = _videoMaximumDuration, videoQuality = _videoQuality, videoExportPreset = _videoExportPreset;

+ (BOOL)isSourceTypeAvailable:(UIImagePickerControllerSourceType)sourceType { return NO; }
+ (NSArray<NSString *> *)availableMediaTypesForSourceType:(UIImagePickerControllerSourceType)sourceType { return nil; }
+ (BOOL)isCameraDeviceAvailable:(UIImagePickerControllerCameraDevice)cameraDevice { return NO; }
+ (BOOL)isFlashAvailableForCameraDevice:(UIImagePickerControllerCameraDevice)cameraDevice { return NO; }
+ (NSArray<NSNumber *> *)availableCaptureModesForCameraDevice:(UIImagePickerControllerCameraDevice)cameraDevice { return nil; }

// QUIRK: a new picker offers images only and records at most 600 seconds at medium quality; observed on Mac
// Catalyst 27.0, pinned by testSystemControllers. It prefers to be 320 by 480 points; observed there, pinned by
// runSystemControllerDefaultTests. The camera's transform starts as the identity and its flash
// as automatic, as the documentation gives them.
- (instancetype)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil {
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) [self setUpPicker];
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    self = [super initWithCoder:coder];
    if (self) [self setUpPicker];
    return self;
}

- (void)setUpPicker {
    _source = UIImagePickerControllerSourceTypePhotoLibrary;
    _mediaTypes = @[@"public.image"];
    _videoMaximumDuration = 600;
    _videoQuality = UIImagePickerControllerQualityTypeMedium;
    _cameraViewTransform = CGAffineTransformIdentity;
    _cameraFlashMode = UIImagePickerControllerCameraFlashModeAuto;
    _showsControls = YES;
    self.preferredContentSize = CGSizeMake(320, 480);
}

- (NSArray<NSString *> *)mediaTypes { return _mediaTypes; }

// QUIRK: an empty list, or one of types the source has not got, raises NSInvalidArgumentException, and the list stays as
// it was; observed on Mac Catalyst 27.0, pinned by runSystemControllerDefaultTests. No source is available here to say
// what it has, so any type is taken.
- (void)setMediaTypes:(NSArray<NSString *> *)mediaTypes {
    if (mediaTypes.count == 0) [NSException raise:NSInvalidArgumentException format:@"No available types for source %ld", (long)_source];
    _mediaTypes = [mediaTypes copy];
}

- (UIImagePickerControllerSourceType)sourceType { return _source; }

// Choosing a source that is not available raises, as the documentation describes; none is available here.
- (void)setSourceType:(UIImagePickerControllerSourceType)sourceType {
    if (![UIImagePickerController isSourceTypeAvailable:sourceType]) {
        [NSException raise:NSInvalidArgumentException format:@"Source type %ld not available", (long)sourceType];
    }
    _source = sourceType;
}

- (BOOL)allowsImageEditing { return self.allowsEditing; }
- (void)setAllowsImageEditing:(BOOL)allowsImageEditing { self.allowsEditing = allowsImageEditing; }

// QUIRK: everything about the camera raises NSInvalidArgumentException, read, set or called, when the source is not the
// camera; observed on Mac Catalyst 27.0, pinned by testSystemControllers and runSystemControllerDefaultTests.
- (BOOL)showsCameraControls {
    [self requireCamera];
    return _showsControls;
}

- (void)setShowsCameraControls:(BOOL)showsCameraControls {
    [self requireCamera];
    _showsControls = showsCameraControls;
}

- (UIView *)cameraOverlayView {
    [self requireCamera];
    return _cameraOverlayView;
}

- (void)setCameraOverlayView:(UIView *)cameraOverlayView {
    [self requireCamera];
    _cameraOverlayView = cameraOverlayView;
}

- (CGAffineTransform)cameraViewTransform {
    [self requireCamera];
    return _cameraViewTransform;
}

- (void)setCameraViewTransform:(CGAffineTransform)cameraViewTransform {
    [self requireCamera];
    _cameraViewTransform = cameraViewTransform;
}

- (UIImagePickerControllerCameraCaptureMode)cameraCaptureMode {
    [self requireCamera];
    return _cameraCaptureMode;
}

- (void)setCameraCaptureMode:(UIImagePickerControllerCameraCaptureMode)cameraCaptureMode {
    [self requireCamera];
    _cameraCaptureMode = cameraCaptureMode;
}

- (UIImagePickerControllerCameraDevice)cameraDevice {
    [self requireCamera];
    return _cameraDevice;
}

- (void)setCameraDevice:(UIImagePickerControllerCameraDevice)cameraDevice {
    [self requireCamera];
    _cameraDevice = cameraDevice;
}

- (UIImagePickerControllerCameraFlashMode)cameraFlashMode {
    [self requireCamera];
    return _cameraFlashMode;
}

- (void)setCameraFlashMode:(UIImagePickerControllerCameraFlashMode)cameraFlashMode {
    [self requireCamera];
    _cameraFlashMode = cameraFlashMode;
}

- (void)requireCamera {
    if (_source != UIImagePickerControllerSourceTypeCamera) {
        [NSException raise:NSInvalidArgumentException format:@"Source type must be UIImagePickerControllerSourceTypeCamera"];
    }
}

- (void)takePicture { [self requireCamera]; }
- (BOOL)startVideoCapture { [self requireCamera]; return NO; }
- (void)stopVideoCapture { [self requireCamera]; }

@end

@implementation UIVideoEditorController

// The navigation controller keeps the delegate.
@dynamic delegate;

@synthesize videoPath = _videoPath, videoMaximumDuration = _videoMaximumDuration, videoQuality = _videoQuality;

+ (BOOL)canEditVideoAtPath:(NSString *)videoPath { return NO; }

- (instancetype)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil {
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) [self setUpEditor];
    return self;
}

// QUIRK: a new editor allows 600 seconds of medium-quality video; observed by creating one on Mac Catalyst
// 27.0, pinned by testSystemControllers.
- (void)setUpEditor {
    _videoMaximumDuration = 600;
    _videoQuality = UIImagePickerControllerQualityTypeMedium;
}

@end

@implementation UIReferenceLibraryViewController {
    NSString *_term;
}

+ (BOOL)dictionaryHasDefinitionForTerm:(NSString *)term { return NO; }

// QUIRK: a dictionary is shown for a term, so making its controller with nothing raises
// NSInvalidArgumentException, and from a nib NSGenericException; observed on Mac Catalyst 27.0, pinned by
// runClassCreationTests.
- (instancetype)init {
    [NSException raise:NSInvalidArgumentException format:@"%@ needs a term: make it with initWithTerm:.", self.class];
    return nil;
}

- (instancetype)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil {
    [NSException raise:NSGenericException format:@"%@ needs a term, and has no nib: make it with initWithTerm:.", self.class];
    return nil;
}

- (instancetype)initWithTerm:(NSString *)term {
    self = [super initWithNibName:nil bundle:nil];
    if (self) _term = [term copy];
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    self = [super initWithCoder:coder];
    if (self) _term = [[coder decodeObjectOfClass:[NSString class] forKey:@"UITerm"] copy];
    return self;
}

- (void)encodeWithCoder:(NSCoder *)coder {
    [super encodeWithCoder:coder];
    if (_term) [coder encodeObject:_term forKey:@"UITerm"];
}

@end

@implementation UISearchSuggestionItem

@synthesize localizedSuggestion = _localizedSuggestion, localizedAttributedSuggestion = _localizedAttributedSuggestion,
    localizedDescription = _localizedDescription, iconImage = _iconImage, representedObject = _representedObject;

+ (instancetype)suggestionWithLocalizedSuggestion:(NSString *)suggestion {
    return [[self alloc] initWithLocalizedSuggestion:suggestion localizedDescription:nil iconImage:nil];
}
+ (instancetype)suggestionWithLocalizedSuggestion:(NSString *)suggestion descriptionString:(NSString *)description {
    return [[self alloc] initWithLocalizedSuggestion:suggestion localizedDescription:description iconImage:nil];
}
+ (instancetype)suggestionWithLocalizedSuggestion:(NSString *)suggestion descriptionString:(NSString *)description iconImage:(UIImage *)iconImage {
    return [[self alloc] initWithLocalizedSuggestion:suggestion localizedDescription:description iconImage:iconImage];
}
+ (instancetype)suggestionWithLocalizedAttributedSuggestion:(NSAttributedString *)suggestion {
    return [[self alloc] initWithLocalizedAttributedSuggestion:suggestion localizedDescription:nil iconImage:nil];
}
+ (instancetype)suggestionWithLocalizedAttributedSuggestion:(NSAttributedString *)suggestion descriptionString:(NSString *)description {
    return [[self alloc] initWithLocalizedAttributedSuggestion:suggestion localizedDescription:description iconImage:nil];
}
+ (instancetype)suggestionWithLocalizedAttributedSuggestion:(NSAttributedString *)suggestion descriptionString:(NSString *)description iconImage:(UIImage *)iconImage {
    return [[self alloc] initWithLocalizedAttributedSuggestion:suggestion localizedDescription:description iconImage:iconImage];
}

- (instancetype)initWithLocalizedSuggestion:(NSString *)suggestion {
    return [self initWithLocalizedSuggestion:suggestion localizedDescription:nil iconImage:nil];
}
- (instancetype)initWithLocalizedSuggestion:(NSString *)suggestion localizedDescription:(NSString *)description {
    return [self initWithLocalizedSuggestion:suggestion localizedDescription:description iconImage:nil];
}

// QUIRK: a suggestion made from a plain string has no attributed string, and one made from an attributed string
// keeps that very object and has no plain string; observed on Mac Catalyst 27.0, pinned by testSystemControllers.
- (instancetype)initWithLocalizedSuggestion:(NSString *)suggestion localizedDescription:(NSString *)description iconImage:(UIImage *)iconImage {
    self = [super init];
    if (self) {
        _localizedSuggestion = [suggestion copy];
        _localizedDescription = [description copy];
        _iconImage = iconImage;
    }
    return self;
}

- (instancetype)initWithLocalizedAttributedSuggestion:(NSAttributedString *)suggestion {
    return [self initWithLocalizedAttributedSuggestion:suggestion localizedDescription:nil iconImage:nil];
}
- (instancetype)initWithLocalizedAttributedSuggestion:(NSAttributedString *)suggestion localizedDescription:(NSString *)description {
    return [self initWithLocalizedAttributedSuggestion:suggestion localizedDescription:description iconImage:nil];
}
- (instancetype)initWithLocalizedAttributedSuggestion:(NSAttributedString *)suggestion localizedDescription:(NSString *)description iconImage:(UIImage *)iconImage {
    self = [super init];
    if (self) {
        _localizedAttributedSuggestion = suggestion;
        _localizedDescription = [description copy];
        _iconImage = iconImage;
    }
    return self;
}

// Two suggestions are equal when they show the same strings and icon.
- (BOOL)isEqual:(id)object {
    if (self == object) return YES;
    if (![object isKindOfClass:[UISearchSuggestionItem class]]) return NO;
    UISearchSuggestionItem *other = object;
    return (_localizedSuggestion == other->_localizedSuggestion || [_localizedSuggestion isEqual:other->_localizedSuggestion])
        && (_localizedAttributedSuggestion == other->_localizedAttributedSuggestion
            || [_localizedAttributedSuggestion isEqual:other->_localizedAttributedSuggestion])
        && (_localizedDescription == other->_localizedDescription || [_localizedDescription isEqual:other->_localizedDescription])
        && (_iconImage == other->_iconImage || [_iconImage isEqual:other->_iconImage]);
}

- (NSUInteger)hash {
    return _localizedSuggestion.hash ^ _localizedAttributedSuggestion.hash ^ (_localizedDescription.hash << 1);
}

@end

@implementation UIActivity

+ (UIActivityCategory)activityCategory { return UIActivityCategoryAction; }
- (UIActivityType)activityType { return nil; }
- (NSString *)activityTitle { return nil; }
- (UIImage *)activityImage { return nil; }
- (BOOL)canPerformWithActivityItems:(NSArray *)activityItems { return NO; }
- (void)prepareWithActivityItems:(NSArray *)activityItems {}
- (UIViewController *)activityViewController { return nil; }
- (void)performActivity { [self activityDidFinish:NO]; }
- (void)activityDidFinish:(BOOL)completed {}

@end

@implementation UIActivityItemProvider {
    id _placeholder;
    id _worked;
    UIActivityType _type;
}

- (instancetype)initWithPlaceholderItem:(id)placeholderItem {
    self = [super init];
    if (self) _placeholder = placeholderItem;
    return self;
}

- (id)placeholderItem { return _placeholder; }
- (UIActivityType)activityType { return _type; }
- (id)item { return nil; }

// Running the operation works out the item.
- (void)main { _worked = self.item; }

- (id)activityViewControllerPlaceholderItem:(UIActivityViewController *)activityViewController {
    return _placeholder;
}

// The item for an activity: the operation is run, if it has not been, while the activity's kind is set.
- (id)activityViewController:(UIActivityViewController *)activityViewController itemForActivityType:(UIActivityType)activityType {
    _type = [activityType copy];
    if (!self.isFinished && !self.isExecuting) [self start];
    _type = nil;
    return _worked;
}

@end

@implementation UIActivityViewController {
    NSArray *_items;
    NSArray<UIActivity *> *_activities;
    id _configuration;
}

@synthesize completionHandler = _completionHandler, completionWithItemsHandler = _completionWithItemsHandler,
    excludedActivityTypes = _excludedActivityTypes, allowsProminentActivity = _allowsProminentActivity,
    excludedActivitySectionTypes = _excludedActivitySectionTypes;

// QUIRK: a share sheet is presented as a popover; observed on Mac Catalyst 27.0, pinned by testSystemControllers.
- (instancetype)initWithActivityItems:(NSArray *)activityItems applicationActivities:(NSArray<UIActivity *> *)applicationActivities {
    self = [super initWithNibName:nil bundle:nil];
    if (self) {
        _items = [activityItems copy];
        _activities = [applicationActivities copy];
        self.modalPresentationStyle = UIModalPresentationPopover;
    }
    return self;
}

- (instancetype)initWithActivityItemsConfiguration:(id<UIActivityItemsConfigurationReading>)activityItemsConfiguration {
    NSArray *providers = [activityItemsConfiguration respondsToSelector:@selector(itemProvidersForActivityItemsConfiguration)]
        ? [activityItemsConfiguration itemProvidersForActivityItemsConfiguration] : @[];
    NSArray *activities = [activityItemsConfiguration respondsToSelector:@selector(applicationActivitiesForActivityItemsConfiguration)]
        ? [activityItemsConfiguration applicationActivitiesForActivityItemsConfiguration] : nil;
    self = [self initWithActivityItems:providers applicationActivities:activities];
    if (self) _configuration = activityItemsConfiguration;
    return self;
}

@end

@implementation UIActivityItemsConfiguration {
    NSArray<NSItemProvider *> *_providers;
}

@synthesize localObject = _localObject, supportedInteractions = _supportedInteractions,
    metadataProvider = _metadataProvider, perItemMetadataProvider = _perItemMetadataProvider,
    previewProvider = _previewProvider, applicationActivitiesProvider = _applicationActivitiesProvider;

+ (instancetype)activityItemsConfigurationWithObjects:(NSArray<id<NSItemProviderWriting>> *)objects {
    return [[self alloc] initWithObjects:objects];
}

+ (instancetype)activityItemsConfigurationWithItemProviders:(NSArray<NSItemProvider *> *)itemProviders {
    return [[self alloc] initWithItemProviders:itemProviders];
}

// QUIRK: a configuration made with init has no items, not nil; observed on Mac Catalyst 27.0, pinned by
// runObjectDefaultTests.
- (instancetype)init {
    return [self initWithItemProviders:@[]];
}

// Each object that can write itself to an item provider gets one.
- (instancetype)initWithObjects:(NSArray<id<NSItemProviderWriting>> *)objects {
    NSMutableArray<NSItemProvider *> *providers = [NSMutableArray array];
    for (id object in objects) {
        if ([object conformsToProtocol:@protocol(NSItemProviderWriting)]) {
            [providers addObject:[[NSItemProvider alloc] initWithObject:object]];
        }
    }
    return [self initWithItemProviders:providers];
}

- (instancetype)initWithItemProviders:(NSArray<NSItemProvider *> *)itemProviders {
    self = [super init];
    if (self) {
        _providers = [itemProviders copy];
        // QUIRK: sharing, then copying; observed on Mac Catalyst 27.0, pinned by runObjectDefaultTests.
        _supportedInteractions = @[@"share", @"copy"];
    }
    return self;
}

- (NSArray<NSItemProvider *> *)itemProvidersForActivityItemsConfiguration { return _providers; }

- (BOOL)activityItemsConfigurationSupportsInteraction:(UIActivityItemsConfigurationInteraction)interaction {
    return [_supportedInteractions containsObject:interaction];
}

- (id)activityItemsConfigurationMetadataForKey:(UIActivityItemsConfigurationMetadataKey)key {
    return _metadataProvider ? _metadataProvider(key) : nil;
}

- (id)activityItemsConfigurationMetadataForItemAtIndex:(NSInteger)index key:(UIActivityItemsConfigurationMetadataKey)key {
    return _perItemMetadataProvider ? _perItemMetadataProvider(index, key) : nil;
}

- (NSItemProvider *)activityItemsConfigurationPreviewForItemAtIndex:(NSInteger)index intent:(UIActivityItemsConfigurationPreviewIntent)intent suggestedSize:(CGSize)suggestedSize {
    return _previewProvider ? _previewProvider(index, intent, suggestedSize) : nil;
}

- (NSArray<UIActivity *> *)applicationActivitiesForActivityItemsConfiguration {
    return _applicationActivitiesProvider ? _applicationActivitiesProvider() : nil;
}

@end

@implementation UISearchContainerViewController {
    UISearchController *_search;
}

- (instancetype)initWithSearchController:(UISearchController *)searchController {
    self = [super initWithNibName:nil bundle:nil];
    if (self) _search = searchController;
    return self;
}

- (UISearchController *)searchController { return _search; }

// The search bar fills the top of the view.
- (void)viewDidLoad {
    [super viewDidLoad];
    UIView *bar = (UIView *)_search.searchBar;
    if (!bar) return;
    [bar sizeToFit];
    CGRect frame = bar.frame;
    frame.size.width = self.view.bounds.size.width;
    bar.frame = frame;
    bar.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    [self.view addSubview:bar];
}

@end

#pragma clang diagnostic pop
