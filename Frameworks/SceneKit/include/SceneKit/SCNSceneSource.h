#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class SCNScene;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern NSString *const _Nonnull SCNSceneSourceAssetContributorsKey;
__attribute__((visibility("default"))) extern NSString *const _Nonnull SCNSceneSourceAssetCreatedDateKey;
__attribute__((visibility("default"))) extern NSString *const _Nonnull SCNSceneSourceAssetModifiedDateKey;
__attribute__((visibility("default"))) extern NSString *const _Nonnull SCNSceneSourceAssetUpAxisKey;
__attribute__((visibility("default"))) extern NSString *const _Nonnull SCNSceneSourceAssetUnitKey;
__attribute__((visibility("default"))) extern NSString *const _Nonnull SCNSceneSourceAssetAuthoringToolKey;
__attribute__((visibility("default"))) extern NSString *const _Nonnull SCNSceneSourceAssetAuthorKey;
__attribute__((visibility("default"))) extern NSString *const _Nonnull SCNSceneSourceAssetUnitNameKey;
__attribute__((visibility("default"))) extern NSString *const _Nonnull SCNSceneSourceAssetUnitMeterKey;
typedef NSString *SCNSceneSourceLoadingOption __attribute__((swift_wrapper(enum)));
__attribute__((visibility("default"))) extern const SCNSceneSourceLoadingOption _Nonnull SCNSceneSourceCreateNormalsIfAbsentKey;
__attribute__((visibility("default"))) extern const SCNSceneSourceLoadingOption _Nonnull SCNSceneSourceCheckConsistencyKey;
__attribute__((visibility("default"))) extern const SCNSceneSourceLoadingOption _Nonnull SCNSceneSourceFlattenSceneKey;
__attribute__((visibility("default"))) extern const SCNSceneSourceLoadingOption _Nonnull SCNSceneSourceUseSafeModeKey API_DEPRECATED("No longer supported.", macos(10.8, 10.13), ios(8.0, 11.0), tvos(9.0, 11.0), watchos(3.0, 4.0));
__attribute__((visibility("default"))) extern const SCNSceneSourceLoadingOption _Nonnull SCNSceneSourceAssetDirectoryURLsKey;
__attribute__((visibility("default"))) extern const SCNSceneSourceLoadingOption _Nonnull SCNSceneSourceOverrideAssetURLsKey;
__attribute__((visibility("default"))) extern const SCNSceneSourceLoadingOption _Nonnull SCNSceneSourceStrictConformanceKey;
__attribute__((visibility("default"))) extern const SCNSceneSourceLoadingOption _Nonnull SCNSceneSourceConvertUnitsToMetersKey API_AVAILABLE(macos(10.10), ios(11.0), tvos(11.0), watchos(4.0));
__attribute__((visibility("default"))) extern const SCNSceneSourceLoadingOption _Nonnull SCNSceneSourceConvertToYUpKey API_AVAILABLE(macos(10.10), ios(11.0), tvos(11.0), watchos(4.0));
__attribute__((visibility("default"))) extern const SCNSceneSourceLoadingOption SCNSceneSourceAnimationImportPolicyKey API_AVAILABLE(macos(10.10));
__attribute__((visibility("default"))) extern const SCNSceneSourceLoadingOption _Nonnull SCNSceneSourceLoadingOptionPreserveOriginalTopology API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0));
typedef NSString *SCNSceneSourceAnimationImportPolicy __attribute__((swift_wrapper(enum)));
__attribute__((visibility("default"))) extern const SCNSceneSourceAnimationImportPolicy SCNSceneSourceAnimationImportPolicyPlay API_AVAILABLE(macos(10.10));
__attribute__((visibility("default"))) extern const SCNSceneSourceAnimationImportPolicy SCNSceneSourceAnimationImportPolicyPlayRepeatedly API_AVAILABLE(macos(10.10));
__attribute__((visibility("default"))) extern const SCNSceneSourceAnimationImportPolicy SCNSceneSourceAnimationImportPolicyDoNotPlay API_AVAILABLE(macos(10.10));
__attribute__((visibility("default"))) extern const SCNSceneSourceAnimationImportPolicy SCNSceneSourceAnimationImportPolicyPlayUsingSceneTimeBase API_AVAILABLE(macos(10.10));
__attribute__((visibility("default"))) extern NSString *const _Nonnull SCNDetailedErrorsKey;
__attribute__((visibility("default"))) extern NSString *const _Nonnull SCNConsistencyElementIDErrorKey;
__attribute__((visibility("default"))) extern NSString *const _Nonnull SCNConsistencyElementTypeErrorKey;
__attribute__((visibility("default"))) extern NSString *const _Nonnull SCNConsistencyLineNumberErrorKey;

enum {
    SCNConsistencyInvalidURIError = 1000,
    SCNConsistencyInvalidCountError,
    SCNConsistencyInvalidArgumentError,
    SCNConsistencyMissingElementError,
    SCNConsistencyMissingAttributeError,
    SCNConsistencyXMLSchemaValidationError
};
enum __attribute__((enum_extensibility(open))) SCNSceneSourceStatus : NSInteger;
typedef enum SCNSceneSourceStatus SCNSceneSourceStatus;

enum SCNSceneSourceStatus : NSInteger {
    SCNSceneSourceStatusError = -1,
    SCNSceneSourceStatusParsing = 4,
    SCNSceneSourceStatusValidating = 8,
    SCNSceneSourceStatusProcessing = 12,
    SCNSceneSourceStatusComplete = 16
};
typedef void (^SCNSceneSourceStatusHandler)(float, SCNSceneSourceStatus, NSError * _Nullable __strong, BOOL * _Nonnull);

__attribute__((visibility("default")))
@interface SCNSceneSource : NSObject
+ (nullable instancetype)sceneSourceWithURL:(nonnull NSURL *)url options:(nullable NSDictionary<SCNSceneSourceLoadingOption,id> *)options;
+ (nullable instancetype)sceneSourceWithData:(nonnull NSData *)data options:(nullable NSDictionary<SCNSceneSourceLoadingOption,id> *)options;
- (nullable instancetype)initWithURL:(nonnull NSURL *)url options:(nullable NSDictionary<SCNSceneSourceLoadingOption,id> *)options;
- (nullable instancetype)initWithData:(nonnull NSData *)data options:(nullable NSDictionary<SCNSceneSourceLoadingOption,id> *)options;
@property (readonly, nullable) NSURL *url;
@property (readonly, nullable) NSData *data;
- (nullable SCNScene *)sceneWithOptions:(nullable NSDictionary<SCNSceneSourceLoadingOption,id> *)options statusHandler:(nullable SCNSceneSourceStatusHandler)statusHandler;
- (nullable SCNScene *)sceneWithOptions:(nullable NSDictionary<SCNSceneSourceLoadingOption,id> *)options error:(NSError * _Nullable * _Nullable)error;
- (nullable id)propertyForKey:(nonnull NSString *)key;
- (nullable id)entryWithIdentifier:(nonnull NSString *)uid withClass:(nonnull Class)entryClass __attribute__((swift_private));
- (nonnull NSArray<NSString *> *)identifiersOfEntriesWithClass:(nonnull Class)entryClass;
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
