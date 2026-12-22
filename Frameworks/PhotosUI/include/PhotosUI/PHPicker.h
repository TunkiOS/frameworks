#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <AppKit/AppKit.h>

@class PHPhotoLibrary;
typedef enum PHAssetPlaybackStyle PHAssetPlaybackStyle __attribute__((swift_private));

#ifdef __cplusplus
extern "C" {
#endif

enum PHAssetPlaybackStyle : NSInteger;
enum __attribute__((enum_extensibility(open))) PHPickerConfigurationAssetRepresentationMode : NSInteger;
typedef enum PHPickerConfigurationAssetRepresentationMode PHPickerConfigurationAssetRepresentationMode;

enum API_AVAILABLE(ios(14), macos(13)) API_UNAVAILABLE(watchos, tvos) PHPickerConfigurationAssetRepresentationMode : NSInteger {
    PHPickerConfigurationAssetRepresentationModeAutomatic = 0,
    PHPickerConfigurationAssetRepresentationModeCurrent = 1,
    PHPickerConfigurationAssetRepresentationModeCompatible = 2
};
enum __attribute__((enum_extensibility(open))) PHPickerConfigurationSelection : NSInteger;
typedef enum PHPickerConfigurationSelection PHPickerConfigurationSelection;

enum API_AVAILABLE(ios(15), macos(13)) API_UNAVAILABLE(watchos, tvos) PHPickerConfigurationSelection : NSInteger {
    PHPickerConfigurationSelectionDefault = 0,
    PHPickerConfigurationSelectionOrdered = 1,
    PHPickerConfigurationSelectionContinuous API_AVAILABLE(ios(17), macos(14)) API_UNAVAILABLE(watchos) = 2,
    PHPickerConfigurationSelectionContinuousAndOrdered API_AVAILABLE(ios(17), macos(14)) API_UNAVAILABLE(watchos) = 3
};
enum __attribute__((enum_extensibility(open))) PHPickerMode : NSInteger;
typedef enum PHPickerMode PHPickerMode;

enum __attribute__((swift_private)) API_AVAILABLE(ios(17), macos(14)) API_UNAVAILABLE(watchos, tvos) PHPickerMode : NSInteger {
    PHPickerModeDefault API_AVAILABLE(ios(17), macos(14)) API_UNAVAILABLE(watchos) = 0,
    PHPickerModeCompact API_AVAILABLE(ios(17), macos(14)) API_UNAVAILABLE(watchos) = 1
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) PHPickerCapabilities : NSUInteger;
typedef enum PHPickerCapabilities PHPickerCapabilities;

enum API_AVAILABLE(ios(17), macos(14)) API_UNAVAILABLE(watchos, tvos) PHPickerCapabilities : NSUInteger {
    PHPickerCapabilitiesNone = 0,
    PHPickerCapabilitiesSearch = 1 << 0,
    PHPickerCapabilitiesStagingArea = 1 << 1,
    PHPickerCapabilitiesCollectionNavigation = 1 << 2,
    PHPickerCapabilitiesSelectionActions = 1 << 3,
    PHPickerCapabilitiesSensitivityAnalysisIntervention = 1 << 4,
    PHPickerCapabilitiesAutomaticInteractiveDismissal API_AVAILABLE(ios(27.3), macos(27.3), visionos(27.3)) = 1 << 5,
    PHPickerCapabilitiesAutomaticPreferredContentSize API_AVAILABLE(ios(27.3), macos(27.3), visionos(27.3)) = 1 << 6,
    PHPickerCapabilitiesSidebar API_AVAILABLE(ios(27.3), macos(27.3), visionos(27.3)) = 1 << 7
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) PHPickerMetadataOptions : NSUInteger;
typedef enum PHPickerMetadataOptions PHPickerMetadataOptions;

enum API_AVAILABLE(ios(27), macos(27), visionos(27)) API_UNAVAILABLE(watchos, tvos) PHPickerMetadataOptions : NSUInteger {
    PHPickerMetadataOptionsNone = 0,
    PHPickerMetadataOptionsRemoveLocation = 1 << 0,
    PHPickerMetadataOptionsRemoveCaptions = 1 << 1,
    PHPickerMetadataOptionsRemoveAppleReferenceImage API_AVAILABLE(ios(27.3), macos(27.3), visionos(27.3)) = 1 << 2,
    PHPickerMetadataOptionsRemoveKeywords API_AVAILABLE(ios(27), macos(27), visionos(27)) = 1 << 3
};
enum __attribute__((enum_extensibility(open))) PHPickerThumbnailSize : NSInteger;
typedef enum PHPickerThumbnailSize PHPickerThumbnailSize;

enum API_AVAILABLE(ios(27.3), macos(27.3), visionos(27.3)) API_UNAVAILABLE(watchos, tvos) PHPickerThumbnailSize : NSInteger {
    PHPickerThumbnailSizeSmall = 1,
    PHPickerThumbnailSizeStandard = 2
};
enum __attribute__((enum_extensibility(open))) PHPickerPrimaryButtonType : NSInteger;
typedef enum PHPickerPrimaryButtonType PHPickerPrimaryButtonType;

enum API_AVAILABLE(ios(27.3), macos(27.3), visionos(27.3)) API_UNAVAILABLE(watchos, tvos) PHPickerPrimaryButtonType : NSInteger {
    PHPickerPrimaryButtonTypeAutomatic = 0,
    PHPickerPrimaryButtonTypeHidden = 1,
    PHPickerPrimaryButtonTypeAdd = 2,
    PHPickerPrimaryButtonTypeDone = 3,
    PHPickerPrimaryButtonTypeEdit = 4,
    PHPickerPrimaryButtonTypeSave = 5,
    PHPickerPrimaryButtonTypeNext = 6,
    PHPickerPrimaryButtonTypeChoose = 7,
    PHPickerPrimaryButtonTypeContinue = 8
};
enum __attribute__((enum_extensibility(open))) PHPickerSecondaryButtonType : NSInteger;
typedef enum PHPickerSecondaryButtonType PHPickerSecondaryButtonType;

enum API_AVAILABLE(ios(27.3), macos(27.3), visionos(27.3)) API_UNAVAILABLE(watchos, tvos) PHPickerSecondaryButtonType : NSInteger {
    PHPickerSecondaryButtonTypeAutomatic = 0,
    PHPickerSecondaryButtonTypeHidden = 1,
    PHPickerSecondaryButtonTypeCancel = 2,
    PHPickerSecondaryButtonTypeBack = 3,
    PHPickerSecondaryButtonTypeClose = 4,
    PHPickerSecondaryButtonTypeClear = 5
};

__attribute__((visibility("default"))) __attribute__((swift_private)) API_AVAILABLE(ios(27), macos(27), visionos(27)) API_UNAVAILABLE(watchos, tvos)
@interface PHPickerSearchText : NSObject <NSCopying>
@property (nonatomic) BOOL prefersAutomaticFocus API_AVAILABLE(ios(27.3), macos(27.3), visionos(27.3)) API_UNAVAILABLE(tvos, watchos);
- (nonnull instancetype)initWithString:(nonnull NSString *)string API_AVAILABLE(ios(27), macos(27), visionos(27)) API_UNAVAILABLE(tvos, watchos);
- (nonnull instancetype)init __attribute__((unavailable)) API_AVAILABLE(ios(14), macos(13)) API_UNAVAILABLE(tvos, watchos);
@end

__attribute__((visibility("default"))) __attribute__((swift_private)) API_AVAILABLE(ios(14), macos(13)) API_UNAVAILABLE(watchos, tvos)
@interface PHPickerFilter : NSObject <NSCopying>
@property (readonly, nonatomic, class) PHPickerFilter *imagesFilter API_AVAILABLE(ios(14.0), macos(13.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, nonatomic, class) PHPickerFilter * _Nonnull videosFilter;
@property (readonly, nonatomic, class) PHPickerFilter * _Nonnull livePhotosFilter;
@property (readonly, nonatomic, class) PHPickerFilter *depthEffectPhotosFilter API_AVAILABLE(ios(16.0), macos(13.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, nonatomic, class) PHPickerFilter *burstsFilter API_AVAILABLE(ios(16.0), macos(13.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, nonatomic, class) PHPickerFilter *panoramasFilter API_AVAILABLE(ios(15.0), macos(13.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, nonatomic, class) PHPickerFilter *screenshotsFilter API_AVAILABLE(ios(15.0), macos(13.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, nonatomic, class) PHPickerFilter *screenRecordingsFilter API_AVAILABLE(ios(15.0), macos(13.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, nonatomic, class) PHPickerFilter *cinematicVideosFilter API_AVAILABLE(ios(16.0), macos(13.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, nonatomic, class) PHPickerFilter *slomoVideosFilter API_AVAILABLE(ios(15.0), macos(13.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, nonatomic, class) PHPickerFilter *timelapseVideosFilter API_AVAILABLE(ios(15.0), macos(13.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, nonatomic, class) PHPickerFilter * _Nonnull spatialMediaFilter API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, nonatomic, class) PHPickerFilter * _Nonnull landscapeAspectRatioFilter API_AVAILABLE(ios(27.3), macos(27.3), visionos(27.3)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, nonatomic, class) PHPickerFilter * _Nonnull portraitAspectRatioFilter API_AVAILABLE(ios(27.3), macos(27.3), visionos(27.3)) API_UNAVAILABLE(tvos, watchos);
+ (nonnull PHPickerFilter *)playbackStyleFilter:(PHAssetPlaybackStyle)playbackStyle API_AVAILABLE(ios(15), macos(13)) API_UNAVAILABLE(tvos, watchos);
+ (nonnull PHPickerFilter *)anyFilterMatchingSubfilters:(nonnull NSArray<PHPickerFilter *> *)subfilters API_AVAILABLE(ios(14), macos(13)) API_UNAVAILABLE(tvos, watchos);
+ (nonnull PHPickerFilter *)allFilterMatchingSubfilters:(nonnull NSArray<PHPickerFilter *> *)subfilters API_AVAILABLE(ios(15), macos(13)) API_UNAVAILABLE(tvos, watchos);
+ (nonnull PHPickerFilter *)notFilterOfSubfilter:(nonnull PHPickerFilter *)subfilter API_AVAILABLE(ios(15), macos(13)) API_UNAVAILABLE(tvos, watchos);
- (nonnull instancetype)init __attribute__((unavailable)) API_AVAILABLE(ios(14), macos(13)) API_UNAVAILABLE(tvos, watchos);
@end

__attribute__((visibility("default"))) __attribute__((swift_private)) API_AVAILABLE(ios(27.3), macos(27.3), visionos(27.3)) API_UNAVAILABLE(tvos, watchos)
@interface PHPickerAspectRatio : NSObject <NSCopying>
@property (readonly, nonatomic, class) PHPickerAspectRatio * _Nonnull deviceAspectRatio API_AVAILABLE(ios(27.3), macos(27.3), visionos(27.3)) API_UNAVAILABLE(tvos, watchos);
- (nonnull instancetype)initWithAspectRatio:(CGFloat)aspectRatio __attribute__((objc_designated_initializer)) API_AVAILABLE(ios(27.3), macos(27.3), visionos(27.3)) API_UNAVAILABLE(tvos, watchos);
- (nonnull instancetype)init __attribute__((unavailable)) API_AVAILABLE(ios(14), macos(13)) API_UNAVAILABLE(tvos, watchos);
@end

__attribute__((visibility("default"))) __attribute__((swift_private)) API_AVAILABLE(ios(17), macos(14)) API_UNAVAILABLE(tvos, watchos)
@interface PHPickerUpdateConfiguration : NSObject <NSCopying>
@property (nonatomic) NSInteger selectionLimit API_AVAILABLE(ios(17.0), macos(14.0)) API_UNAVAILABLE(tvos, watchos);
@property (nonatomic) NSInteger minimumSelectionLimit API_AVAILABLE(ios(27.3), macos(27.3), visionos(27.3)) API_UNAVAILABLE(tvos, watchos);
@property (nonatomic) NSDirectionalRectEdge edgesWithoutContentMargins API_AVAILABLE(ios(17.0), macos(14.0)) API_UNAVAILABLE(tvos, watchos);
@property (copy, nonatomic, nullable) PHPickerSearchText *searchText API_AVAILABLE(ios(27.0), macos(27.0), visionos(27.0)) API_UNAVAILABLE(tvos, watchos);
@property (copy, nonatomic, nullable) NSString *title API_AVAILABLE(ios(27.3), macos(27.3), visionos(27.3)) API_UNAVAILABLE(tvos, watchos);
@property (copy, nonatomic, nullable) NSString *prompt API_AVAILABLE(ios(27.3), macos(27.3), visionos(27.3)) API_UNAVAILABLE(tvos, watchos);
@property (nonatomic) PHPickerPrimaryButtonType primaryButtonType API_AVAILABLE(ios(27.3), macos(27.3), visionos(27.3)) API_UNAVAILABLE(tvos, watchos);
@property (nonatomic) PHPickerSecondaryButtonType secondaryButtonType API_AVAILABLE(ios(27.3), macos(27.3), visionos(27.3)) API_UNAVAILABLE(tvos, watchos);
@property (copy, nonatomic, nullable) NSString *containerIdentifier API_AVAILABLE(ios(27.3), macos(27.3), visionos(27.3)) API_UNAVAILABLE(tvos, watchos);
@end

__attribute__((visibility("default"))) __attribute__((swift_private)) API_AVAILABLE(ios(14), macos(13)) API_UNAVAILABLE(watchos, tvos)
@interface PHPickerConfiguration : NSObject <NSCopying>
@property (nonatomic) PHPickerConfigurationAssetRepresentationMode preferredAssetRepresentationMode API_AVAILABLE(ios(14.0), macos(13.0)) API_UNAVAILABLE(tvos, watchos);
@property (nonatomic) PHPickerConfigurationSelection selection API_AVAILABLE(ios(15.0), macos(13.0)) API_UNAVAILABLE(tvos, watchos);
@property (nonatomic) NSInteger selectionLimit API_AVAILABLE(ios(14.0), macos(13.0)) API_UNAVAILABLE(tvos, watchos);
@property (nonatomic) NSInteger minimumSelectionLimit API_AVAILABLE(ios(27.3), macos(27.3), visionos(27.3)) API_UNAVAILABLE(tvos, watchos);
@property (copy, nonatomic, nullable) PHPickerFilter *filter API_AVAILABLE(ios(14.0), macos(13.0)) API_UNAVAILABLE(tvos, watchos);
@property (copy, nonatomic) NSArray<NSString *> *preselectedAssetIdentifiers API_AVAILABLE(ios(15.0), macos(13.0)) API_UNAVAILABLE(tvos, watchos);
@property (nonatomic) PHPickerMode mode API_AVAILABLE(ios(17.0), macos(14.0)) API_UNAVAILABLE(tvos, watchos);
@property (nonatomic) NSDirectionalRectEdge edgesWithoutContentMargins API_AVAILABLE(ios(17.0), macos(14.0)) API_UNAVAILABLE(tvos, watchos);
@property (nonatomic) PHPickerCapabilities disabledCapabilities API_AVAILABLE(ios(17.0), macos(14.0)) API_UNAVAILABLE(tvos, watchos);
@property (nonatomic) PHPickerMetadataOptions metadataOptions API_AVAILABLE(ios(27.0), macos(27.0), visionos(27.0)) API_UNAVAILABLE(tvos, watchos);
@property (copy, nonatomic, nullable) PHPickerSearchText *searchText API_AVAILABLE(ios(27.0), macos(27.0), visionos(27.0)) API_UNAVAILABLE(tvos, watchos);
@property (nonatomic) PHPickerPrimaryButtonType primaryButtonType API_AVAILABLE(ios(27.3), macos(27.3), visionos(27.3)) API_UNAVAILABLE(tvos, watchos);
@property (nonatomic) PHPickerSecondaryButtonType secondaryButtonType API_AVAILABLE(ios(27.3), macos(27.3), visionos(27.3)) API_UNAVAILABLE(tvos, watchos);
@property (copy, nonatomic, nullable) PHPickerAspectRatio *aspectRatio API_AVAILABLE(ios(27.3), macos(27.3), visionos(27.3)) API_UNAVAILABLE(tvos, watchos);
@property (copy, nonatomic, nullable) NSString *containerIdentifier API_AVAILABLE(ios(27.3), macos(27.3), visionos(27.3)) API_UNAVAILABLE(tvos, watchos);
@property (copy, nonatomic, nullable) NSString *title API_AVAILABLE(ios(27.3), macos(27.3), visionos(27.3)) API_UNAVAILABLE(tvos, watchos);
@property (copy, nonatomic, nullable) NSString *prompt API_AVAILABLE(ios(27.3), macos(27.3), visionos(27.3)) API_UNAVAILABLE(tvos, watchos);
- (nonnull instancetype)initWithPhotoLibrary:(nonnull PHPhotoLibrary *)photoLibrary API_AVAILABLE(ios(14), macos(13)) API_UNAVAILABLE(watchos, tvos);
- (nonnull instancetype)init API_AVAILABLE(ios(14), macos(13)) API_UNAVAILABLE(watchos, tvos);
@end

__attribute__((visibility("default"))) __attribute__((swift_private)) API_AVAILABLE(ios(14), macos(13)) API_UNAVAILABLE(watchos, tvos)
@interface PHPickerResult : NSObject
@property (readonly, nonatomic) NSItemProvider *itemProvider API_AVAILABLE(ios(14.0), macos(13.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, nonatomic, nullable) NSString *assetIdentifier API_AVAILABLE(ios(14.0), macos(13.0)) API_UNAVAILABLE(tvos, watchos);
- (void)requestThumbnailImageURLForPreferredSize:(PHPickerThumbnailSize)preferredSize resultHandler:(nonnull void (^)(NSURL * _Nullable __strong, NSError * _Nullable))resultHandler API_AVAILABLE(ios(27.3), macos(27.3), visionos(27.3)) API_UNAVAILABLE(tvos, watchos);
- (nonnull instancetype)init __attribute__((unavailable)) API_AVAILABLE(ios(14), macos(13)) API_UNAVAILABLE(tvos, watchos);
@end

@class PHPickerViewController;

__attribute__((visibility("default"))) API_AVAILABLE(ios(14.0), macos(13.0)) API_UNAVAILABLE(tvos, watchos)
@protocol PHPickerViewControllerDelegate <NSObject>
- (void)picker:(nonnull PHPickerViewController *)picker didFinishPicking:(nonnull NSArray<PHPickerResult *> *)results API_AVAILABLE(ios(14), macos(13)) API_UNAVAILABLE(watchos, tvos);
@optional
- (void)pickerDidPerformPrimaryAction:(nonnull PHPickerViewController *)picker API_AVAILABLE(ios(27.3), macos(27.3), visionos(27.3)) API_UNAVAILABLE(tvos, watchos);
- (void)pickerDidPerformSecondaryAction:(nonnull PHPickerViewController *)picker API_AVAILABLE(ios(27.3), macos(27.3), visionos(27.3)) API_UNAVAILABLE(tvos, watchos);
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(14), macos(13)) API_UNAVAILABLE(watchos, tvos)
@interface PHPickerViewController : NSViewController
@property (readonly, copy, nonatomic) PHPickerConfiguration *configuration __attribute__((swift_private)) API_AVAILABLE(ios(14.0), macos(13.0)) API_UNAVAILABLE(tvos, watchos);
@property (nonatomic, weak) id<PHPickerViewControllerDelegate> delegate __attribute__((swift_private)) API_AVAILABLE(ios(14.0), macos(13.0)) API_UNAVAILABLE(tvos, watchos);
- (nonnull instancetype)initWithConfiguration:(nonnull PHPickerConfiguration *)configuration __attribute__((objc_designated_initializer)) __attribute__((swift_private)) API_AVAILABLE(ios(14), macos(13)) API_UNAVAILABLE(watchos, tvos);
- (void)updatePickerUsingConfiguration:(nonnull PHPickerUpdateConfiguration *)configuration API_AVAILABLE(ios(17), macos(14)) __attribute__((swift_private)) API_UNAVAILABLE(tvos, watchos);
- (void)deselectAssetsWithIdentifiers:(nonnull NSArray<NSString *> *)identifiers API_AVAILABLE(ios(16), macos(13)) API_UNAVAILABLE(tvos, watchos);
- (void)moveAssetWithIdentifier:(nonnull NSString *)identifier afterAssetWithIdentifier:(nullable NSString *)afterIdentifier API_AVAILABLE(ios(16), macos(13)) API_UNAVAILABLE(tvos, watchos);
- (void)scrollToInitialPosition API_AVAILABLE(ios(17), macos(14)) API_UNAVAILABLE(tvos, watchos);
- (void)zoomIn API_AVAILABLE(ios(17), macos(14)) API_UNAVAILABLE(tvos, watchos);
- (void)zoomOut API_AVAILABLE(ios(17), macos(14)) API_UNAVAILABLE(tvos, watchos);
- (nonnull instancetype)init __attribute__((unavailable)) API_AVAILABLE(ios(14), macos(13)) API_UNAVAILABLE(tvos, watchos);
- (nonnull instancetype)initWithNibName:(nullable NSNibName)nibNameOrNil bundle:(nullable NSBundle *)nibBundleOrNil __attribute__((unavailable)) API_AVAILABLE(ios(14), macos(13)) API_UNAVAILABLE(tvos, watchos);
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder __attribute__((unavailable)) API_AVAILABLE(ios(14), macos(13)) API_UNAVAILABLE(tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
