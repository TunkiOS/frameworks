// Placeholder bodies for what PhotosUI declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <PhotosUI/PhotosUI.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"MapKit\"");
__asm__(".linker_option \"-framework\", \"Photos\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "PhotosUI: %s is not implemented\n", name);
    abort();
}


@implementation PHLivePhotoView
- (id<PHLivePhotoViewDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<PHLivePhotoViewDelegate>)value { Stop(__func__); }
- (PHLivePhoto *)livePhoto { Stop(__func__); }
- (void)setLivePhoto:(PHLivePhoto *)value { Stop(__func__); }
- (PHLivePhotoViewContentMode)contentMode { Stop(__func__); }
- (void)setContentMode:(PHLivePhotoViewContentMode)value { Stop(__func__); }
- (CGRect)contentsRect { Stop(__func__); }
- (void)setContentsRect:(CGRect)value { Stop(__func__); }
- (float)audioVolume { Stop(__func__); }
- (void)setAudioVolume:(float)value { Stop(__func__); }
- (BOOL)isMuted { Stop(__func__); }
- (void)setMuted:(BOOL)value { Stop(__func__); }
- (void)startPlaybackWithStyle:(PHLivePhotoViewPlaybackStyle)playbackStyle { Stop(__func__); }
- (void)stopPlayback { Stop(__func__); }
- (void)stopPlaybackAnimated:(BOOL)animated { Stop(__func__); }
- (NSView *)livePhotoBadgeView { Stop(__func__); }
@end

@implementation PHPickerAspectRatio
+ (PHPickerAspectRatio *)deviceAspectRatio { Stop(__func__); }
- (nonnull instancetype)initWithAspectRatio:(CGFloat)aspectRatio { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation PHPickerConfiguration
- (PHPickerConfigurationAssetRepresentationMode)preferredAssetRepresentationMode { Stop(__func__); }
- (void)setPreferredAssetRepresentationMode:(PHPickerConfigurationAssetRepresentationMode)value { Stop(__func__); }
- (PHPickerConfigurationSelection)selection { Stop(__func__); }
- (void)setSelection:(PHPickerConfigurationSelection)value { Stop(__func__); }
- (NSInteger)selectionLimit { Stop(__func__); }
- (void)setSelectionLimit:(NSInteger)value { Stop(__func__); }
- (NSInteger)minimumSelectionLimit { Stop(__func__); }
- (void)setMinimumSelectionLimit:(NSInteger)value { Stop(__func__); }
- (PHPickerFilter *)filter { Stop(__func__); }
- (void)setFilter:(PHPickerFilter *)value { Stop(__func__); }
- (NSArray<NSString *> *)preselectedAssetIdentifiers { Stop(__func__); }
- (void)setPreselectedAssetIdentifiers:(NSArray<NSString *> *)value { Stop(__func__); }
- (PHPickerMode)mode { Stop(__func__); }
- (void)setMode:(PHPickerMode)value { Stop(__func__); }
- (NSDirectionalRectEdge)edgesWithoutContentMargins { Stop(__func__); }
- (void)setEdgesWithoutContentMargins:(NSDirectionalRectEdge)value { Stop(__func__); }
- (PHPickerCapabilities)disabledCapabilities { Stop(__func__); }
- (void)setDisabledCapabilities:(PHPickerCapabilities)value { Stop(__func__); }
- (PHPickerMetadataOptions)metadataOptions { Stop(__func__); }
- (void)setMetadataOptions:(PHPickerMetadataOptions)value { Stop(__func__); }
- (PHPickerSearchText *)searchText { Stop(__func__); }
- (void)setSearchText:(PHPickerSearchText *)value { Stop(__func__); }
- (PHPickerPrimaryButtonType)primaryButtonType { Stop(__func__); }
- (void)setPrimaryButtonType:(PHPickerPrimaryButtonType)value { Stop(__func__); }
- (PHPickerSecondaryButtonType)secondaryButtonType { Stop(__func__); }
- (void)setSecondaryButtonType:(PHPickerSecondaryButtonType)value { Stop(__func__); }
- (PHPickerAspectRatio *)aspectRatio { Stop(__func__); }
- (void)setAspectRatio:(PHPickerAspectRatio *)value { Stop(__func__); }
- (NSString *)containerIdentifier { Stop(__func__); }
- (void)setContainerIdentifier:(NSString *)value { Stop(__func__); }
- (NSString *)title { Stop(__func__); }
- (void)setTitle:(NSString *)value { Stop(__func__); }
- (NSString *)prompt { Stop(__func__); }
- (void)setPrompt:(NSString *)value { Stop(__func__); }
- (nonnull instancetype)initWithPhotoLibrary:(nonnull PHPhotoLibrary *)photoLibrary { Stop(__func__); }
- (nonnull instancetype)init { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation PHPickerFilter
+ (PHPickerFilter *)imagesFilter { Stop(__func__); }
+ (PHPickerFilter *)videosFilter { Stop(__func__); }
+ (PHPickerFilter *)livePhotosFilter { Stop(__func__); }
+ (PHPickerFilter *)depthEffectPhotosFilter { Stop(__func__); }
+ (PHPickerFilter *)burstsFilter { Stop(__func__); }
+ (PHPickerFilter *)panoramasFilter { Stop(__func__); }
+ (PHPickerFilter *)screenshotsFilter { Stop(__func__); }
+ (PHPickerFilter *)screenRecordingsFilter { Stop(__func__); }
+ (PHPickerFilter *)cinematicVideosFilter { Stop(__func__); }
+ (PHPickerFilter *)slomoVideosFilter { Stop(__func__); }
+ (PHPickerFilter *)timelapseVideosFilter { Stop(__func__); }
+ (PHPickerFilter *)spatialMediaFilter { Stop(__func__); }
+ (PHPickerFilter *)landscapeAspectRatioFilter { Stop(__func__); }
+ (PHPickerFilter *)portraitAspectRatioFilter { Stop(__func__); }
+ (nonnull PHPickerFilter *)playbackStyleFilter:(PHAssetPlaybackStyle)playbackStyle { Stop(__func__); }
+ (nonnull PHPickerFilter *)anyFilterMatchingSubfilters:(nonnull NSArray<PHPickerFilter *> *)subfilters { Stop(__func__); }
+ (nonnull PHPickerFilter *)allFilterMatchingSubfilters:(nonnull NSArray<PHPickerFilter *> *)subfilters { Stop(__func__); }
+ (nonnull PHPickerFilter *)notFilterOfSubfilter:(nonnull PHPickerFilter *)subfilter { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation PHPickerResult
- (NSItemProvider *)itemProvider { Stop(__func__); }
- (NSString *)assetIdentifier { Stop(__func__); }
- (void)requestThumbnailImageURLForPreferredSize:(PHPickerThumbnailSize)preferredSize resultHandler:(nonnull void (^)(NSURL * _Nullable __strong, NSError * _Nullable))resultHandler { Stop(__func__); }
@end

@implementation PHPickerSearchText
- (BOOL)prefersAutomaticFocus { Stop(__func__); }
- (void)setPrefersAutomaticFocus:(BOOL)value { Stop(__func__); }
- (nonnull instancetype)initWithString:(nonnull NSString *)string { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation PHPickerUpdateConfiguration
- (NSInteger)selectionLimit { Stop(__func__); }
- (void)setSelectionLimit:(NSInteger)value { Stop(__func__); }
- (NSInteger)minimumSelectionLimit { Stop(__func__); }
- (void)setMinimumSelectionLimit:(NSInteger)value { Stop(__func__); }
- (NSDirectionalRectEdge)edgesWithoutContentMargins { Stop(__func__); }
- (void)setEdgesWithoutContentMargins:(NSDirectionalRectEdge)value { Stop(__func__); }
- (PHPickerSearchText *)searchText { Stop(__func__); }
- (void)setSearchText:(PHPickerSearchText *)value { Stop(__func__); }
- (NSString *)title { Stop(__func__); }
- (void)setTitle:(NSString *)value { Stop(__func__); }
- (NSString *)prompt { Stop(__func__); }
- (void)setPrompt:(NSString *)value { Stop(__func__); }
- (PHPickerPrimaryButtonType)primaryButtonType { Stop(__func__); }
- (void)setPrimaryButtonType:(PHPickerPrimaryButtonType)value { Stop(__func__); }
- (PHPickerSecondaryButtonType)secondaryButtonType { Stop(__func__); }
- (void)setSecondaryButtonType:(PHPickerSecondaryButtonType)value { Stop(__func__); }
- (NSString *)containerIdentifier { Stop(__func__); }
- (void)setContainerIdentifier:(NSString *)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation PHPickerViewController
- (PHPickerConfiguration *)configuration { Stop(__func__); }
- (id<PHPickerViewControllerDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<PHPickerViewControllerDelegate>)value { Stop(__func__); }
- (nonnull instancetype)initWithConfiguration:(nonnull PHPickerConfiguration *)configuration { Stop(__func__); }
- (void)updatePickerUsingConfiguration:(nonnull PHPickerUpdateConfiguration *)configuration { Stop(__func__); }
- (void)deselectAssetsWithIdentifiers:(nonnull NSArray<NSString *> *)identifiers { Stop(__func__); }
- (void)moveAssetWithIdentifier:(nonnull NSString *)identifier afterAssetWithIdentifier:(nullable NSString *)afterIdentifier { Stop(__func__); }
- (void)scrollToInitialPosition { Stop(__func__); }
- (void)zoomIn { Stop(__func__); }
- (void)zoomOut { Stop(__func__); }
@end

@implementation PHProjectAssetElement
- (PHCloudIdentifier *)cloudAssetIdentifier { Stop(__func__); }
- (NSString *)annotation { Stop(__func__); }
- (CGRect)cropRect { Stop(__func__); }
- (NSArray<PHProjectRegionOfInterest *> *)regionsOfInterest { Stop(__func__); }
- (BOOL)horizontallyFlipped { Stop(__func__); }
- (BOOL)verticallyFlipped { Stop(__func__); }
@end

@implementation PHProjectElement
- (double)weight { Stop(__func__); }
- (CGRect)placement { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation PHProjectExtensionContext
- (PHPhotoLibrary *)photoLibrary { Stop(__func__); }
- (PHProject *)project { Stop(__func__); }
- (void)showEditorForAsset:(nonnull PHAsset *)asset { Stop(__func__); }
- (nonnull NSProgress *)updatedProjectInfoFromProjectInfo:(nullable PHProjectInfo *)existingProjectInfo completion:(nonnull void (^)(PHProjectInfo * _Nullable))completion { Stop(__func__); }
@end

@implementation PHProjectInfo
- (PHProjectCreationSource)creationSource { Stop(__func__); }
- (PHProjectType)projectType { Stop(__func__); }
- (NSArray<PHProjectSection *> *)sections { Stop(__func__); }
- (BOOL)brandingEnabled { Stop(__func__); }
- (BOOL)pageNumbersEnabled { Stop(__func__); }
- (NSString *)productIdentifier { Stop(__func__); }
- (NSString *)themeIdentifier { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation PHProjectJournalEntryElement
- (NSDate *)date { Stop(__func__); }
- (PHProjectAssetElement *)assetElement { Stop(__func__); }
- (PHProjectTextElement *)textElement { Stop(__func__); }
@end

@implementation PHProjectMapElement
- (MKMapType)mapType { Stop(__func__); }
- (CLLocationCoordinate2D)centerCoordinate { Stop(__func__); }
- (CLLocationDirection)heading { Stop(__func__); }
- (CGFloat)pitch { Stop(__func__); }
- (CLLocationDistance)altitude { Stop(__func__); }
- (NSArray<id<MKAnnotation>> *)annotations { Stop(__func__); }
@end

@implementation PHProjectRegionOfInterest
- (CGRect)rect { Stop(__func__); }
- (double)weight { Stop(__func__); }
- (double)quality { Stop(__func__); }
- (PHProjectRegionOfInterestIdentifier)identifier { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation PHProjectSection
- (NSArray<PHProjectSectionContent *> *)sectionContents { Stop(__func__); }
- (PHProjectSectionType)sectionType { Stop(__func__); }
- (NSString *)title { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation PHProjectSectionContent
- (NSArray<__kindof PHProjectElement *> *)elements { Stop(__func__); }
- (NSInteger)numberOfColumns { Stop(__func__); }
- (double)aspectRatio { Stop(__func__); }
- (NSArray<PHCloudIdentifier *> *)cloudAssetIdentifiers { Stop(__func__); }
- (NSColor *)backgroundColor { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation PHProjectTextElement
- (NSString *)text { Stop(__func__); }
- (NSAttributedString *)attributedText { Stop(__func__); }
- (PHProjectTextElementType)textElementType { Stop(__func__); }
@end

@implementation PHProjectTypeDescription
- (PHProjectType)projectType { Stop(__func__); }
- (NSString *)localizedTitle { Stop(__func__); }
- (NSString *)localizedDescription { Stop(__func__); }
- (NSAttributedString *)localizedAttributedDescription { Stop(__func__); }
- (NSImage *)image { Stop(__func__); }
- (NSArray<PHProjectTypeDescription *> *)subtypeDescriptions { Stop(__func__); }
- (BOOL)canProvideSubtypes { Stop(__func__); }
- (nonnull instancetype)initWithProjectType:(nonnull PHProjectType)projectType title:(nonnull NSString *)localizedTitle description:(nullable NSString *)localizedDescription image:(nullable NSImage *)image subtypeDescriptions:(nonnull NSArray<PHProjectTypeDescription *> *)subtypeDescriptions { Stop(__func__); }
- (nonnull instancetype)initWithProjectType:(nonnull PHProjectType)projectType title:(nonnull NSString *)localizedTitle attributedDescription:(nullable NSAttributedString *)localizedAttributedDescription image:(nullable NSImage *)image subtypeDescriptions:(nonnull NSArray<PHProjectTypeDescription *> *)subtypeDescriptions { Stop(__func__); }
- (nonnull instancetype)initWithProjectType:(nonnull PHProjectType)projectType title:(nonnull NSString *)localizedTitle description:(nullable NSString *)localizedDescription image:(nullable NSImage *)image { Stop(__func__); }
- (nonnull instancetype)initWithProjectType:(nonnull PHProjectType)projectType title:(nonnull NSString *)localizedTitle description:(nullable NSString *)localizedDescription image:(nullable NSImage *)image canProvideSubtypes:(BOOL)canProvideSubtypes { Stop(__func__); }
- (nonnull instancetype)initWithProjectType:(nonnull PHProjectType)projectType title:(nonnull NSString *)localizedTitle attributedDescription:(nullable NSAttributedString *)localizedAttributedDescription image:(nullable NSImage *)image canProvideSubtypes:(BOOL)canProvideSubtypes { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation PHSharedAlbumCreationConfiguration
- (nonnull instancetype)initWithPhotoLibrary:(nonnull PHPhotoLibrary *)photoLibrary { Stop(__func__); }
- (PHPhotoLibrary *)photoLibrary { Stop(__func__); }
- (NSString *)defaultTitle { Stop(__func__); }
- (void)setDefaultTitle:(NSString *)value { Stop(__func__); }
- (PHSharedAlbumCreationSharingPolicy)defaultPolicy { Stop(__func__); }
- (void)setDefaultPolicy:(PHSharedAlbumCreationSharingPolicy)value { Stop(__func__); }
@end

@implementation PHSharedAlbumCreationResult
- (NSString *)albumIdentifier { Stop(__func__); }
- (NSURL *)albumURL { Stop(__func__); }
@end

@implementation PHSharedAlbumCreationViewController
- (nonnull instancetype)initWithConfiguration:(nonnull PHSharedAlbumCreationConfiguration *)configuration { Stop(__func__); }
- (id<PHSharedAlbumCreationViewControllerDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<PHSharedAlbumCreationViewControllerDelegate>)value { Stop(__func__); }
- (PHSharedAlbumCreationResult *)creationResult { Stop(__func__); }
@end

@implementation PHSharedAlbumCustomizationViewController
- (nonnull instancetype)initWithAlbumIdentifier:(nonnull NSString *)albumIdentifier photoLibrary:(nonnull PHPhotoLibrary *)photoLibrary { Stop(__func__); }
- (id<PHSharedAlbumCustomizationViewControllerDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<PHSharedAlbumCustomizationViewControllerDelegate>)value { Stop(__func__); }
- (NSString *)albumIdentifier { Stop(__func__); }
@end

@implementation PHSharedAlbumPostingViewController
- (nonnull instancetype)initWithItems:(nonnull NSArray<PHPickerResult *> *)items defaultAlbumIdentifier:(nullable NSString *)defaultAlbumIdentifier photoLibrary:(nonnull PHPhotoLibrary *)photoLibrary { Stop(__func__); }
- (id<PHSharedAlbumPostingViewControllerDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<PHSharedAlbumPostingViewControllerDelegate>)value { Stop(__func__); }
- (NSString *)albumIdentifier { Stop(__func__); }
@end
