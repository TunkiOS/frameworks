#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class SCNScene;

#ifdef __cplusplus
extern "C" {
#endif

/// Who and what made the file, a dictionary for each.
__attribute__((visibility("default"))) extern NSString *const _Nonnull SCNSceneSourceAssetContributorsKey;
/// When it was made.
__attribute__((visibility("default"))) extern NSString *const _Nonnull SCNSceneSourceAssetCreatedDateKey;
/// When it was last changed.
__attribute__((visibility("default"))) extern NSString *const _Nonnull SCNSceneSourceAssetModifiedDateKey;
/// The way that is up in it.
__attribute__((visibility("default"))) extern NSString *const _Nonnull SCNSceneSourceAssetUpAxisKey;
/// The unit it is in.
__attribute__((visibility("default"))) extern NSString *const _Nonnull SCNSceneSourceAssetUnitKey;
/// The program that made it.
__attribute__((visibility("default"))) extern NSString *const _Nonnull SCNSceneSourceAssetAuthoringToolKey;
/// Who made it.
__attribute__((visibility("default"))) extern NSString *const _Nonnull SCNSceneSourceAssetAuthorKey;
/// The unit's name.
__attribute__((visibility("default"))) extern NSString *const _Nonnull SCNSceneSourceAssetUnitNameKey;
/// The unit's length in meters.
__attribute__((visibility("default"))) extern NSString *const _Nonnull SCNSceneSourceAssetUnitMeterKey;
/// How to read a file.
typedef NSString *SCNSceneSourceLoadingOption __attribute__((swift_wrapper(enum)));
/// Whether to work out normals where there are none.
__attribute__((visibility("default"))) extern const SCNSceneSourceLoadingOption _Nonnull SCNSceneSourceCreateNormalsIfAbsentKey;
/// Whether to look for mistakes in the file.
__attribute__((visibility("default"))) extern const SCNSceneSourceLoadingOption _Nonnull SCNSceneSourceCheckConsistencyKey;
/// Whether to put nodes together where nothing is lost.
__attribute__((visibility("default"))) extern const SCNSceneSourceLoadingOption _Nonnull SCNSceneSourceFlattenSceneKey;
/// Whether to read in a process of its own. There is none here.
__attribute__((visibility("default"))) extern const SCNSceneSourceLoadingOption _Nonnull SCNSceneSourceUseSafeModeKey API_DEPRECATED("No longer supported.", macos(10.8, 10.13), ios(8.0, 11.0), tvos(9.0, 11.0), watchos(3.0, 4.0));
/// Folders to look for the file's pictures in.
__attribute__((visibility("default"))) extern const SCNSceneSourceLoadingOption _Nonnull SCNSceneSourceAssetDirectoryURLsKey;
/// Whether those folders go before the file's own paths.
__attribute__((visibility("default"))) extern const SCNSceneSourceLoadingOption _Nonnull SCNSceneSourceOverrideAssetURLsKey;
/// Whether to keep to the letter of the format.
__attribute__((visibility("default"))) extern const SCNSceneSourceLoadingOption _Nonnull SCNSceneSourceStrictConformanceKey;
/// How many meters a unit is to be.
__attribute__((visibility("default"))) extern const SCNSceneSourceLoadingOption _Nonnull SCNSceneSourceConvertUnitsToMetersKey API_AVAILABLE(macos(10.10), ios(11.0), tvos(11.0), watchos(4.0));
/// Whether to turn the scene so that y is up.
__attribute__((visibility("default"))) extern const SCNSceneSourceLoadingOption _Nonnull SCNSceneSourceConvertToYUpKey API_AVAILABLE(macos(10.10), ios(11.0), tvos(11.0), watchos(4.0));
/// What to do with the animations.
__attribute__((visibility("default"))) extern const SCNSceneSourceLoadingOption SCNSceneSourceAnimationImportPolicyKey API_AVAILABLE(macos(10.10));
/// Whether to keep polygons as they are.
__attribute__((visibility("default"))) extern const SCNSceneSourceLoadingOption _Nonnull SCNSceneSourceLoadingOptionPreserveOriginalTopology API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0));
/// What to do with a file's animations.
typedef NSString *SCNSceneSourceAnimationImportPolicy __attribute__((swift_wrapper(enum)));
/// Play them once.
__attribute__((visibility("default"))) extern const SCNSceneSourceAnimationImportPolicy SCNSceneSourceAnimationImportPolicyPlay API_AVAILABLE(macos(10.10));
/// Play them again and again.
__attribute__((visibility("default"))) extern const SCNSceneSourceAnimationImportPolicy SCNSceneSourceAnimationImportPolicyPlayRepeatedly API_AVAILABLE(macos(10.10));
/// Add them without playing.
__attribute__((visibility("default"))) extern const SCNSceneSourceAnimationImportPolicy SCNSceneSourceAnimationImportPolicyDoNotPlay API_AVAILABLE(macos(10.10));
/// Play them by the scene's time.
__attribute__((visibility("default"))) extern const SCNSceneSourceAnimationImportPolicy SCNSceneSourceAnimationImportPolicyPlayUsingSceneTimeBase API_AVAILABLE(macos(10.10));
/// The mistakes found, in an error's user info.
__attribute__((visibility("default"))) extern NSString *const _Nonnull SCNDetailedErrorsKey;
/// The identifier of what is wrong.
__attribute__((visibility("default"))) extern NSString *const _Nonnull SCNConsistencyElementIDErrorKey;
/// The kind of what is wrong.
__attribute__((visibility("default"))) extern NSString *const _Nonnull SCNConsistencyElementTypeErrorKey;
/// The line of the file that is wrong.
__attribute__((visibility("default"))) extern NSString *const _Nonnull SCNConsistencyLineNumberErrorKey;

enum {
    /// A reference leads nowhere.
    SCNConsistencyInvalidURIError = 1000,
    /// A number of things isn't what it should be.
    SCNConsistencyInvalidCountError,
    /// A value isn't allowed.
    SCNConsistencyInvalidArgumentError,
    /// An element is missing.
    SCNConsistencyMissingElementError,
    /// An attribute is missing.
    SCNConsistencyMissingAttributeError,
    /// The file isn't as its schema says.
    SCNConsistencyXMLSchemaValidationError
};
enum __attribute__((enum_extensibility(open))) SCNSceneSourceStatus : NSInteger;
typedef enum SCNSceneSourceStatus SCNSceneSourceStatus;

/// How far the reading of a file is.
enum SCNSceneSourceStatus : NSInteger {
    /// It failed.
    SCNSceneSourceStatusError = -1,
    /// The file is being read.
    SCNSceneSourceStatusParsing = 4,
    /// The file is being checked.
    SCNSceneSourceStatusValidating = 8,
    /// The scene is being made.
    SCNSceneSourceStatusProcessing = 12,
    /// The scene is ready.
    SCNSceneSourceStatusComplete = 16
};
/// Told how far the reading is; it can stop the rest.
typedef void (^SCNSceneSourceStatusHandler)(float, SCNSceneSourceStatus, NSError * _Nullable __strong, BOOL * _Nonnull);

/// Reads scenes, and parts of them, from a file.
__attribute__((visibility("default")))
@interface SCNSceneSource : NSObject
/// Makes one for a file.
+ (nullable instancetype)sceneSourceWithURL:(nonnull NSURL *)url options:(nullable NSDictionary<SCNSceneSourceLoadingOption,id> *)options;
/// Makes one for a file's bytes.
+ (nullable instancetype)sceneSourceWithData:(nonnull NSData *)data options:(nullable NSDictionary<SCNSceneSourceLoadingOption,id> *)options;
/// Makes one for a file.
- (nullable instancetype)initWithURL:(nonnull NSURL *)url options:(nullable NSDictionary<SCNSceneSourceLoadingOption,id> *)options;
/// Makes one for a file's bytes.
- (nullable instancetype)initWithData:(nonnull NSData *)data options:(nullable NSDictionary<SCNSceneSourceLoadingOption,id> *)options;
/// The file.
@property (readonly, nullable) NSURL *url;
/// The file's bytes.
@property (readonly, nullable) NSData *data;
/// Reads the scene, telling a block how far it is.
- (nullable SCNScene *)sceneWithOptions:(nullable NSDictionary<SCNSceneSourceLoadingOption,id> *)options statusHandler:(nullable SCNSceneSourceStatusHandler)statusHandler;
/// Reads the scene.
- (nullable SCNScene *)sceneWithOptions:(nullable NSDictionary<SCNSceneSourceLoadingOption,id> *)options error:(NSError * _Nullable * _Nullable)error;
/// What the file says of itself under a key.
- (nullable id)propertyForKey:(nonnull NSString *)key;
/// The object of a class with an identifier.
- (nullable id)entryWithIdentifier:(nonnull NSString *)uid withClass:(nonnull Class)entryClass __attribute__((swift_private));
/// The identifiers of all objects of a class.
- (nonnull NSArray<NSString *> *)identifiersOfEntriesWithClass:(nonnull Class)entryClass;
/// The objects that a block picks.
- (nonnull NSArray<id> *)entriesPassingTest:(nonnull BOOL (^)(id _Nonnull __strong, NSString * _Nonnull __strong, BOOL * _Nonnull))predicate API_AVAILABLE(macos(10.9));
@end

// The names these had before.
#define SCNSceneSourceLoadingOptionCreateNormalsIfAbsent SCNSceneSourceCreateNormalsIfAbsentKey
#define SCNSceneSourceLoadingOptionCheckConsistency SCNSceneSourceCheckConsistencyKey
#define SCNSceneSourceLoadingOptionFlattenScene SCNSceneSourceFlattenSceneKey
#define SCNSceneSourceLoadingOptionUseSafeMode SCNSceneSourceUseSafeModeKey
#define SCNSceneSourceLoadingOptionAssetDirectoryURLs SCNSceneSourceAssetDirectoryURLsKey
#define SCNSceneSourceLoadingOptionOverrideAssetURLs SCNSceneSourceOverrideAssetURLsKey
#define SCNSceneSourceLoadingOptionStrictConformance SCNSceneSourceStrictConformanceKey
#define SCNSceneSourceLoadingOptionConvertUnitsToMeters SCNSceneSourceConvertUnitsToMetersKey
#define SCNSceneSourceLoadingOptionConvertToYUp SCNSceneSourceConvertToYUpKey
#define SCNSceneSourceLoadingOptionAnimationImportPolicy SCNSceneSourceAnimationImportPolicyKey

#ifdef __cplusplus
}
#endif
