#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <AVFoundation/AVMediaFormat.h>
#import <Foundation/Foundation.h>

@class AVMediaSelectionOption;
@class AVMediaSelectionGroupInternal;
@class AVCustomMediaSelectionScheme;
@class AVMediaPresentationSelector;
@class AVMediaPresentationSetting;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.8), ios(5.0), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVMediaSelectionGroup : NSObject <NSCopying> {
@private
    AVMediaSelectionGroupInternal *_mediaSelectionGroup;
}
@property (readonly, nonatomic) NSArray<AVMediaSelectionOption *> * _Nonnull options;
@property (readonly, nonatomic, nullable) AVMediaSelectionOption *defaultOption API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly, nonatomic) BOOL allowsEmptySelection;
- (nullable AVMediaSelectionOption *)mediaSelectionOptionWithPropertyList:(nonnull id)plist;
@end

@interface AVMediaSelectionGroup(AVMediaSelectionOptionFiltering)
+ (nonnull NSArray<AVMediaSelectionOption *> *)playableMediaSelectionOptionsFromArray:(nonnull NSArray<AVMediaSelectionOption *> *)mediaSelectionOptions;
+ (nonnull NSArray<AVMediaSelectionOption *> *)mediaSelectionOptionsFromArray:(nonnull NSArray<AVMediaSelectionOption *> *)mediaSelectionOptions filteredAndSortedAccordingToPreferredLanguages:(nonnull NSArray<NSString *> *)preferredLanguages API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(1.0), visionos(1.0));
+ (nonnull NSArray<AVMediaSelectionOption *> *)mediaSelectionOptionsFromArray:(nonnull NSArray<AVMediaSelectionOption *> *)mediaSelectionOptions withLocale:(nonnull NSLocale *)locale;
+ (nonnull NSArray<AVMediaSelectionOption *> *)mediaSelectionOptionsFromArray:(nonnull NSArray<AVMediaSelectionOption *> *)mediaSelectionOptions withMediaCharacteristics:(nonnull NSArray<AVMediaCharacteristic> *)mediaCharacteristics;
+ (nonnull NSArray<AVMediaSelectionOption *> *)mediaSelectionOptionsFromArray:(nonnull NSArray<AVMediaSelectionOption *> *)mediaSelectionOptions withoutMediaCharacteristics:(nonnull NSArray<AVMediaCharacteristic> *)mediaCharacteristics;
@end

@class AVMediaSelectionOptionInternal;
@class AVMetadataItem;

API_AVAILABLE(macos(10.8), ios(5.0), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVMediaSelectionOption : NSObject <NSCopying> {
@private
    AVMediaSelectionOptionInternal *_mediaSelectionOption;
}
@property (readonly, nonatomic) AVMediaType _Nonnull mediaType;
@property (readonly, nonatomic) NSArray<NSNumber *> * _Nonnull mediaSubTypes;
- (BOOL)hasMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic;
@property (readonly, getter=isPlayable, nonatomic) BOOL playable;
@property (readonly, nonatomic, nullable) NSString *extendedLanguageTag API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly, nonatomic, nullable) NSLocale *locale;
@property (readonly, nonatomic) NSArray<AVMetadataItem *> * _Nonnull commonMetadata;
@property (readonly, nonatomic) NSArray<NSString *> * _Nonnull availableMetadataFormats;
- (nonnull NSArray<AVMetadataItem *> *)metadataForFormat:(nonnull NSString *)format;
- (nullable AVMediaSelectionOption *)associatedMediaSelectionOptionInMediaSelectionGroup:(nonnull AVMediaSelectionGroup *)mediaSelectionGroup;
- (nonnull id)propertyList;
- (nonnull NSString *)displayNameWithLocale:(nonnull NSLocale *)locale API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly, nonatomic) NSString * _Nonnull displayName API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), watchos(1.0), visionos(1.0));
@end

@interface AVMediaSelectionGroup(AVMediaSelectionGroupCustomMediaSelectionScheme)
@property (readonly, nonatomic, nullable) AVCustomMediaSelectionScheme *customMediaSelectionScheme API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
@end

API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0))
@interface AVCustomMediaSelectionScheme : NSObject <NSCopying>
@property (readonly) BOOL shouldOfferLanguageSelection;
@property (readonly) NSArray<NSString *> * _Nonnull availableLanguages;
@property (readonly) NSArray<AVMediaPresentationSelector *> * _Nonnull selectors;
- (nonnull NSArray<AVMediaPresentationSetting *> *)mediaPresentationSettingsForSelector:(nonnull AVMediaPresentationSelector *)selector complementaryToLanguage:(nullable NSString *)language settings:(nonnull NSArray<AVMediaPresentationSetting *> *)settings;
@end

API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0))
@interface AVMediaPresentationSelector : NSObject <NSCopying>
@property (readonly) NSString * _Nonnull identifier;
- (nonnull NSString *)displayNameForLocaleIdentifier:(nonnull NSString *)localeIdentifier;
@property (readonly) NSArray<AVMediaPresentationSetting *> * _Nonnull settings;
@end

API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0))
@interface AVMediaPresentationSetting : NSObject <NSCopying>
@property (readonly) AVMediaCharacteristic _Nonnull mediaCharacteristic;
- (nonnull NSString *)displayNameForLocaleIdentifier:(nonnull NSString *)localeIdentifier;
@end

#ifdef __cplusplus
}
#endif
