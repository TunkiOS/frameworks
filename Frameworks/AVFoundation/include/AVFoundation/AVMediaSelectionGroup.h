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

/// Things of which one is played at a time, such as languages.
API_AVAILABLE(macos(10.8), ios(5.0), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVMediaSelectionGroup : NSObject <NSCopying> {
@private
    AVMediaSelectionGroupInternal *_mediaSelectionGroup;
}
/// What there is to choose from.
@property (readonly, nonatomic) NSArray<AVMediaSelectionOption *> * _Nonnull options;
/// What is chosen if nobody asks for something else, or nil.
@property (readonly, nonatomic, nullable) AVMediaSelectionOption *defaultOption API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), watchos(1.0), visionos(1.0));
/// Whether one may choose nothing.
@property (readonly, nonatomic) BOOL allowsEmptySelection;
/// The option that a saved property list stands for, or nil.
- (nullable AVMediaSelectionOption *)mediaSelectionOptionWithPropertyList:(nonnull id)plist;
@end

/// Finding options.
@interface AVMediaSelectionGroup(AVMediaSelectionOptionFiltering)
/// Those that can be played.
+ (nonnull NSArray<AVMediaSelectionOption *> *)playableMediaSelectionOptionsFromArray:(nonnull NSArray<AVMediaSelectionOption *> *)mediaSelectionOptions;
/// Those in some languages, the best first.
+ (nonnull NSArray<AVMediaSelectionOption *> *)mediaSelectionOptionsFromArray:(nonnull NSArray<AVMediaSelectionOption *> *)mediaSelectionOptions filteredAndSortedAccordingToPreferredLanguages:(nonnull NSArray<NSString *> *)preferredLanguages API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Those in a language.
+ (nonnull NSArray<AVMediaSelectionOption *> *)mediaSelectionOptionsFromArray:(nonnull NSArray<AVMediaSelectionOption *> *)mediaSelectionOptions withLocale:(nonnull NSLocale *)locale;
/// Those with all of some characteristics.
+ (nonnull NSArray<AVMediaSelectionOption *> *)mediaSelectionOptionsFromArray:(nonnull NSArray<AVMediaSelectionOption *> *)mediaSelectionOptions withMediaCharacteristics:(nonnull NSArray<AVMediaCharacteristic> *)mediaCharacteristics;
/// Those with none of some characteristics.
+ (nonnull NSArray<AVMediaSelectionOption *> *)mediaSelectionOptionsFromArray:(nonnull NSArray<AVMediaSelectionOption *> *)mediaSelectionOptions withoutMediaCharacteristics:(nonnull NSArray<AVMediaCharacteristic> *)mediaCharacteristics;
@end

@class AVMediaSelectionOptionInternal;
@class AVMetadataItem;

/// One of the things to choose from.
API_AVAILABLE(macos(10.8), ios(5.0), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVMediaSelectionOption : NSObject <NSCopying> {
@private
    AVMediaSelectionOptionInternal *_mediaSelectionOption;
}
/// The type of its media.
@property (readonly, nonatomic) AVMediaType _Nonnull mediaType;
/// The formats of its media.
@property (readonly, nonatomic) NSArray<NSNumber *> * _Nonnull mediaSubTypes;
/// Whether it has a characteristic.
- (BOOL)hasMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic;
/// Whether it can be played.
@property (readonly, getter=isPlayable, nonatomic) BOOL playable;
/// Its language as a BCP 47 tag. Nil if none was set.
@property (readonly, nonatomic, nullable) NSString *extendedLanguageTag API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), watchos(1.0), visionos(1.0));
/// Its language, as a locale.
@property (readonly, nonatomic, nullable) NSLocale *locale;
/// The metadata that has a common key.
@property (readonly, nonatomic) NSArray<AVMetadataItem *> * _Nonnull commonMetadata;
/// The formats of metadata that there are.
@property (readonly, nonatomic) NSArray<NSString *> * _Nonnull availableMetadataFormats;
/// The metadata of one format.
- (nonnull NSArray<AVMetadataItem *> *)metadataForFormat:(nonnull NSString *)format;
/// The option of another group that belongs to it, or nil.
- (nullable AVMediaSelectionOption *)associatedMediaSelectionOptionInMediaSelectionGroup:(nonnull AVMediaSelectionGroup *)mediaSelectionGroup;
/// Something that can be saved and that finds it again.
- (nonnull id)propertyList;
/// Its name for people, in a language.
- (nonnull NSString *)displayNameWithLocale:(nonnull NSLocale *)locale API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Its name for people.
@property (readonly, nonatomic) NSString * _Nonnull displayName API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), watchos(1.0), visionos(1.0));
@end

/// Choices in more than one way.
@interface AVMediaSelectionGroup(AVMediaSelectionGroupCustomMediaSelectionScheme)
/// How else one can choose. Nil here.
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
